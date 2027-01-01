# 03. SealedSecret 생성·관리

비밀값은 `kubeseal` 로 암호화해 git 에 커밋한다. 평문은 어떤 형태로도 커밋 금지.

## kubeseal 설치

```bash
brew install kubeseal
```

## 공통 생성 패턴

1. `kubectl create secret ... --dry-run=client -o yaml` 로 평문 Secret yaml 생성 (클러스터에 apply 하지 않음)
2. 파이프로 `kubeseal` 에 넘겨 **클러스터 공개키로 암호화**
3. 결과 SealedSecret yaml 을 git 에 커밋

```bash
kubectl create secret generic <name> \
  --namespace <ns> \
  --from-literal=<key>=<value> \
  --dry-run=client -o yaml \
| kubeseal \
    --controller-name sealed-secrets-controller \
    --controller-namespace kube-system \
    --format yaml \
> homelab/k8s/<path>/<name>.yaml
```

`--controller-name sealed-secrets-controller` 는 우리 배포에서 `fullnameOverride` 로 고정한 이름. `--controller-namespace kube-system` 도 배포 네임스페이스와 일치.

한 파일에 여러 네임스페이스 SealedSecret (stg/prod 등) 을 두려면 `(...)` 으로 묶어 `---` 로 이어붙인다:

```bash
(
  kubectl create secret ... --namespace foo-stg ... --dry-run=client -o yaml | kubeseal ...
  echo "---"
  kubectl create secret ... --namespace foo-prod ... --dry-run=client -o yaml | kubeseal ...
) > homelab/k8s/apps/foo/<secret-name>.yaml
```

## 파일명 컨벤션

- 플레이스홀더: `<name>.example.yaml` — 커밋 가능, app-of-apps 가 exclude 로 skip
- 실제 암호문: `<name>.yaml` — 커밋하면 ArgoCD 가 apply 시작
- 즉 **사용자가 kubeseal 로 실제 암호문을 채운 뒤 `.example` 접미사를 떼서 커밋**

## 암호화 키 rotation 오해 풀기

sealed-secrets 컨트롤러는 **30일마다 새 active 키를 추가 생성**한다. 자주 혼동되는 포인트:

| | 실제 동작 |
|---|---|
| 새 SealedSecret 을 만들 때 | 최신 **active 키** 로 암호화 |
| 기존 SealedSecret 복호화 | **과거 키도 컨트롤러에 계속 보관**됨 → 오래된 SealedSecret 도 영원히 복호화 가능 |
| rotation 시 기존 SealedSecret 재작성 | **불필요** |
| rotation 시 파드 재시작 | **불필요** |

즉 **rotation 으로 사용자가 해야 할 일은 없다**. 내용이 바뀌는 건 SealedSecret 데이터(원문)가 실제로 바뀔 때뿐 (DB 비번 회전·PAT 재발급 등). 그 경우만 해당 SealedSecret 재생성 + `kubectl rollout restart deployment` 로 파드 리로드.

## 프라이빗 키 백업 — 언제·어떻게

암호화 공개키는 컨트롤러가 들고 있고, 짝이 되는 **프라이빗 키**는 `kube-system` 네임스페이스의 Secret(라벨 `sealedsecrets.bitnami.com/sealed-secrets-key`)로 저장된다. 이게 날아가면 **git 에 있는 SealedSecret yaml 들은 모두 복호화 불가**.

백업 대상: **프라이빗 키 번들** (SealedSecret yaml 이 아님 — 그건 이미 git 에 있음).

```bash
# 현재 모든 키(active + 과거 rotation 들) 뽑기
kubectl get secret -n kube-system \
  -l sealedsecrets.bitnami.com/sealed-secrets-key \
  -o yaml > sealed-secrets-key-backup-$(date +%Y%m%d).yaml

# 1Password / 외장 USB / 오프라인 보관 — git 에는 절대 커밋 금지
```

언제 백업·재백업 하나:
- **처음 한 번**: bootstrap 후 SealedSecret 들을 만들기 전에
- **SealedSecret 새로 만들 때마다** (새 active 키가 있었다면 그게 같이 뽑힘)
- **또는 매월**: rotation 주기에 맞춰 증분 백업

## 프라이빗 키 복구 (재해 시)

클러스터를 재생성·이관하거나 `kube-system` 네임스페이스가 실수로 날아갔을 때:

```bash
# 1. sealed-secrets 컨트롤러 설치 (app-of-apps bootstrap 이 해줌)
# 2. 백업한 프라이빗 키 번들 복원
kubectl apply -f sealed-secrets-key-backup.yaml

# 3. 컨트롤러 재기동 — 시작 시 키 Secret 을 로드
kubectl rollout restart deployment -n kube-system sealed-secrets-controller

# 4. 기존 SealedSecret 들이 자동으로 다시 unseal 되어 Secret 생성됨
```

백업이 없는 경우: 모든 SealedSecret 을 **원문에서부터 재작성** 해야 함. 원문을 잃으면 그 비밀값은 영구 손실.

## 비밀값 실제 회전 (원문 변경)

예: Postgres 비밀번호를 실제로 새로 만들고 싶다:

```bash
# 1. 새 비번 생성
NEW_PW="$(openssl rand -base64 32 | tr -d '\n=/+' | cut -c1-32)"

# 2. Postgres 에서 실제 변경 (DB 쪽)
kubectl exec -n postgres postgres-0 -- env PGPASSWORD="$OLD_PW" \
  psql -U postgres -c "ALTER USER postgres WITH PASSWORD '$NEW_PW'; ALTER USER deep_learner WITH PASSWORD '$NEW_PW';"

# 3. 새 SealedSecret 들 생성 (postgres-auth + db-credentials × stg/prod)
# → 04-postgres.md 의 생성 절차 반복

# 4. git commit → push → app-of-apps 가 새 SealedSecret 반영 → 새 Secret

# 5. 참조하는 파드들 재시작 (새 Secret 읽도록)
kubectl rollout restart statefulset -n postgres postgres
kubectl rollout restart deployment -n deep-learner-stg -l app.kubernetes.io/instance=deep-learner-stg
kubectl rollout restart deployment -n deep-learner-prod -l app.kubernetes.io/instance=deep-learner-prod
```
