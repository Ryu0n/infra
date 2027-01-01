# 09. Troubleshooting

증상별 진단·조치 순서.

## Application `OutOfSync` / `Degraded` 가 계속

1. **어떤 자식이 문제인지 식별**:
   ```bash
   kubectl get application -n argocd
   ```
   app-of-apps 가 Degraded 면 자식 중 Degraded 가 있다는 뜻 — 자식을 봄.

2. **refresh 빼먹지 않았나 확인**. 특히 새 파일(SealedSecret 등) 을 커밋했는데 반영 안 되면 **뿌리(`app-of-apps`)** 부터 refresh:
   ```bash
   kubectl annotate application -n argocd app-of-apps argoproj.io/refresh=hard --overwrite
   ```

3. **리소스 수준 진단**:
   ```bash
   kubectl get application <name> -n argocd -o yaml | grep -A5 "status:"
   kubectl describe application <name> -n argocd
   ```

## 파드 `ImagePullBackOff` / `ErrImagePull`

증상: `kubectl get pod` 에 위 상태. `kubectl describe pod` 의 Events 에 `Failed to pull image ... 401 Unauthorized` 또는 `manifest unknown`.

| 원인 | 조치 |
|---|---|
| `ghcr-pull-secret` Secret 없음 | [03-secrets.md](03-secrets.md) 로 생성·커밋. 그리고 **기존 실패 파드 삭제** — Kubernetes 는 파드 생성 시점의 spec 만 참조하므로 나중에 Secret 생겨도 자동 재시도 안 함. `kubectl delete pod -n <ns> <pod>` 또는 Job 인 경우 `kubectl delete job -n <ns> <job>` |
| 이미지 태그 오타 | GHCR 실제 존재 여부 확인 (brown GHCR UI). `<owner>` 대소문자 주의 — 이미지 이름은 **소문자만** 허용 |
| PAT scope 부족 | `read:packages` scope 확인. 조직 리소스면 조직 settings 에서 해당 PAT 승인 필요 |
| PAT 만료 | GitHub 에서 재발급 → SealedSecret 교체 |

### migration Job 은 수동 재시도 필요

Helm hook Job 이 실패하면 ArgoCD Sync 자체가 Degraded 로 멈춰 다음 sync 에 hook 재실행이 안 될 수 있음. **실패 Job 을 수동 삭제 후 Application sync 재촉**:

```bash
kubectl delete job -n <ns> -l app.kubernetes.io/component=be-migration
kubectl patch application -n argocd <name> --type merge \
  -p '{"operation":{"sync":{"revision":"HEAD","prune":true}}}'
```

## 파드 `CreateContainerConfigError`

증상: `kubectl describe pod` Events 에 `Error: couldn't find key <key> in Secret <ns>/<name>`.

**원인**: 파드 spec 이 참조하는 **Secret 에 해당 키가 없음**. 보통 chart 가 참조하는 키와 SealedSecret 이 실제 담고 있는 키가 불일치.

조치:
1. Secret 의 키 확인:
   ```bash
   kubectl get secret -n <ns> <name> -o jsonpath='{.data}' \
     | python3 -c "import json,sys;print(list(json.load(sys.stdin).keys()))"
   ```
2. 파드가 참조하는 키 확인:
   ```bash
   kubectl get deployment -n <ns> <name> -o jsonpath='{.spec.template.spec.containers[0].env}' | python3 -m json.tool
   ```
3. 불일치하는 키를 **SealedSecret 쪽에서 재생성** (db-credentials 6키 구조 참고 → [04-postgres.md](04-postgres.md))

## 파드 `CrashLoopBackOff`

`kubectl logs` 또는 `kubectl logs --previous` 로 원인 파악.

자주 보는 원인:
- **환경변수 KeyError** (예: worker 의 `DB_HOST` 없음) — [04-postgres.md](04-postgres.md) "환경변수 계약"
- **DB 접속 실패** — Postgres 파드 상태, Service DNS (`postgres.postgres.svc.cluster.local`), DB 이름 철자
- **코드 에러** — 앱 자체 문제. 앱 저장소 로그 확인

## Postgres 파드가 뜨지 않음

`kubectl describe pod -n postgres postgres-0` 로 확인. 자주 보는 원인:

| 원인 | 조치 |
|---|---|
| `postgres-auth` SealedSecret 없음 → Secret 없음 → `existingSecret` 참조 실패 | [04-postgres.md](04-postgres.md) "초기 세팅 1" |
| PVC pending | `kubectl get pvc -n postgres` → StorageClass 문제. k3s 기본 `local-path` 사용 확인 |
| `CreateContainerConfigError` | 위 해당 항목 |

## cloudflared 파드 `CreateContainerConfigError`

거의 항상 **tunnel-token SealedSecret 없음**. → [05-cloudflare-tunnel.md](05-cloudflare-tunnel.md) "2. tunnel-token SealedSecret".

Cloudflare 대시보드에서 토큰이 유효한지도 별도 확인 (Tunnel status: Healthy).

## 브라우저: "The site can't provide a secure connection" (TLS handshake failure)

`openssl s_client -connect <host>:443` 해보면 `sslv3 alert handshake failure` (alert 40).

대개 **Cloudflare 엣지가 해당 hostname 에 매칭되는 인증서를 못 찾음**.

| 원인 | 조치 |
|---|---|
| 서브도메인이 **2-level deep** (`stg.deep-learner.<domain>`) | Universal SSL wildcard (`*.<domain>`) 는 **1-level 만** 커버. `stg-deep-learner.<domain>` 처럼 `.` → `-` 로 치환 → [05-cloudflare-tunnel.md](05-cloudflare-tunnel.md) 네이밍 규약 참고 |
| 새 hostname 방금 추가 | Universal SSL 발급 **몇 분~24시간** 소요. 잠시 뒤 재시도 |
| SSL/TLS encryption mode 가 "Off" | 대시보드 SSL/TLS → Overview → **Flexible** 또는 **Full** 로 |
| DNS CNAME 레코드 없음 | DNS 탭에서 해당 서브도메인 CNAME 이 **Proxied (주황 구름)** 인지 확인 |

## ArgoCD Application `Revision: unknown` 또는 `missing` 로 멈춤

multi-source Application 에서 자주 보임. 원인: `ref:values` source 를 자체 refresh 로만 건드려서는 새 commit 을 target 으로 안 잡음.

조치: **explicit sync operation** 으로 HEAD 를 target 지정:
```bash
kubectl patch application -n argocd <name> --type merge \
  -p '{"metadata":{"annotations":{"argocd.argoproj.io/refresh":"hard"}},
       "operation":{"sync":{"revision":"HEAD","prune":true}}}'
```

## Deployment 에 새 chart 변경이 반영 안 됨

증상: git 에는 새 커밋 있고 Application 은 Synced 인데 Deployment spec 이 여전히 구버전.

보통 **ArgoCD 가 새 revision 을 target 으로 잡지 않음**. 위 항목과 같은 조치.

## kubeseal 이 새 Secret 을 암호화 못 함

증상: `kubeseal` 실행 시 `cannot fetch certificate: ...`

원인: sealed-secrets 컨트롤러 파드가 아직 안 뜸 또는 이름·네임스페이스 불일치.

```bash
# 컨트롤러 파드 확인
kubectl -n kube-system get pod -l app.kubernetes.io/name=sealed-secrets

# 실제 컨트롤러 이름·네임스페이스와 kubeseal 인자 일치?
#   --controller-name sealed-secrets-controller
#   --controller-namespace kube-system
```

## ArgoCD UI 접근 안 됨

```bash
# 포트포워드 프로세스 있는지
lsof -i :8080

# 새로 띄우기
kubectl port-forward -n argocd svc/argocd-server 8080:443
```

초기 admin 비밀번호는 → [02-initial-setup.md](02-initial-setup.md) "5. ArgoCD UI 접근".

## SealedSecret 복호화 실패 (키 손실)

증상: SealedSecret 리소스는 있는데 Secret 이 생기지 않음. sealed-secrets 컨트롤러 로그에 `no key could decrypt secret` 계열.

원인: 프라이빗 키 번들 손실 또는 다른 클러스터에서 만든 SealedSecret 를 가져옴.

조치: 프라이빗 키 백업 있으면 복원 → [03-secrets.md](03-secrets.md) "프라이빗 키 복구". 없으면 모든 SealedSecret 을 원문에서 재작성.

## 진단용 임시 파드

디버그용 임시 파드로 네트워크·DNS·DB 접속 테스트:

```bash
kubectl run -n deep-learner-stg debug --rm -it --image=alpine:latest -- sh
# 안에서
apk add --no-cache curl postgresql-client
nslookup postgres.postgres.svc.cluster.local
curl http://deep-learner-stg-be:80/health
psql -h postgres.postgres.svc.cluster.local -U deep_learner -d deep_learner_stg
```
