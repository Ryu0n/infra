# 08. 일상 운영

수시로 쓰는 명령·업그레이드 절차·운영 원칙.

## 플랫폼 chart 업그레이드 (vendored)

argo-cd · sealed-secrets · postgresql chart 는 infra 레포에 **vendored** (`charts/<name>/`). 업그레이드 = tarball 새로 받아서 기존 디렉터리 덮어쓰기 + git 커밋.

```bash
# 예: argo-cd 를 10.20.0 으로 올리기
helm repo add argo https://argoproj.github.io/argo-helm 2>/dev/null
helm repo update argo

# 기존 디렉터리 제거 후 새 tarball 풀기
rm -rf homelab/k8s/charts/argo-cd
helm pull argo/argo-cd --version 10.20.0 --untar --destination homelab/k8s/charts/

# (선택) platform/argocd/values.yaml 조정
# helm lint 로 확인
helm lint homelab/k8s/charts/argo-cd -f homelab/k8s/platform/argocd/values.yaml

git add homelab/k8s/charts/argo-cd
git commit -m "chore(argocd): bump chart to 10.20.0"
git push
```

push 후 ArgoCD 가 self-sync 로 업그레이드 진행. **argo-cd 자체 업그레이드만 예외**적으로 ArgoCD 컨트롤러 재시작이 포함되니 짧은 중단 가능.

### Repo 별 URL 정리

| chart | repo URL | 비고 |
|---|---|---|
| argo/argo-cd | https://argoproj.github.io/argo-helm | subchart: redis-ha |
| sealed-secrets/sealed-secrets | https://bitnami.github.io/sealed-secrets | bitnami-**labs** 아님 주의 |
| bitnami/postgresql | https://charts.bitnami.com/bitnami | subchart: common |

## ArgoCD 수동 refresh / sync

`syncPolicy.automated` 가 있어도 git poll 은 기본 3분 주기. 새 커밋을 즉시 반영하려면:

```bash
# refresh (git 에서 새 revision fetch + diff 계산)
kubectl annotate application -n argocd <name> argoproj.io/refresh=hard --overwrite

# explicit sync operation (refresh + apply)
kubectl patch application -n argocd <name> --type merge \
  -p '{"operation":{"sync":{"revision":"HEAD","prune":true}}}'
```

**자주 하는 실수**: 자식 Application 만 refresh 하고 뿌리(`app-of-apps`)는 잊음. 새 파일(예: 새 SealedSecret) 이 반영 안 되면 `app-of-apps` 부터 refresh.

## 리소스 확인 · 진단 명령

```bash
# Application 전체 상태
kubectl get application -n argocd

# 특정 Application 의 리소스들
kubectl get application <name> -n argocd -o json \
  | python3 -c "import json,sys;d=json.load(sys.stdin);\
    [print(r['kind']+'/'+r.get('namespace','')+':'+r['name']+' → '+r.get('status','?')) \
     for r in d['status'].get('resources',[])]"

# 전체 네임스페이스에서 비정상 파드
kubectl get pod -A --field-selector=status.phase!=Running

# 특정 파드 상세
kubectl describe pod -n <ns> <pod>

# 컨테이너 로그 (현재/이전)
kubectl logs -n <ns> <pod>
kubectl logs -n <ns> <pod> --previous

# 네임스페이스 events (시간순)
kubectl get events -n <ns> --sort-by='.lastTimestamp'

# Deployment 재시작 (같은 spec, pod 만 교체)
kubectl rollout restart deployment -n <ns> <name>
```

## SealedSecret 작업

[03-secrets.md](03-secrets.md) 참조. 자주 쓰는 snippet:

```bash
# 현재 네임스페이스의 SealedSecret 과 그에 대응하는 Secret 보기
kubectl get sealedsecret,secret -n <ns>

# 특정 Secret 의 키 목록 (값은 표시 안 됨)
kubectl get secret -n <ns> <name> -o jsonpath='{.data}' \
  | python3 -c "import json,sys;print(list(json.load(sys.stdin).keys()))"

# SealedSecret unseal 실패 진단 (로그)
kubectl logs -n kube-system -l app.kubernetes.io/name=sealed-secrets --tail 200
```

## 네임스페이스 리소스 사용량

```bash
# 파드별 CPU/메모리
kubectl top pod -A --sort-by=memory

# 네임스페이스별
kubectl top pod -A --no-headers | awk '{ns[$1]+=1} END {for (n in ns) print n, ns[n]}' | sort -k2 -nr
```

## Postgres 접속

[04-postgres.md](04-postgres.md) "Postgres 접속" 참고.

## 앱 완전 재설치 (긴급)

드물지만 Application 자체를 새로 만들고 싶을 때:

```bash
# ArgoCD 쪽 Application 만 삭제 (리소스는 그대로)
kubectl delete application -n argocd <name> --cascade=orphan

# 모든 리소스까지 삭제
kubectl delete application -n argocd <name>

# app-of-apps 가 다음 sync 에 Application 재생성
kubectl annotate application -n argocd app-of-apps argoproj.io/refresh=hard --overwrite
```

## 플랫폼 원칙 (반복)

- **git 에 없으면 존재하지 않는다**: 수동 kubectl 수정은 임시 진단용. 반영은 PR 로.
- **ArgoCD UI Sync 버튼은 진단용**: 루틴 배포는 git push 에 맡김.
- **chart 변경 후 helm lint 돌려라**: push 전에 1분이면 됨.
