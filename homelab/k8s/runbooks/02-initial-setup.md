# 02. 초기 세팅

새 클러스터에 플랫폼을 처음 올릴 때 **딱 한 번** 돌리는 절차. 이후 모든 변경은 git push 로 반영된다.

## 선행 조건

- `homelab/k3s/` ansible/bash 로 k3s 클러스터 구성 완료 (control-plane + workers Ready)
- 로컬에 `kubectl`, `helm` 설치 (`brew install kubectl helm`)

## 1. kubeconfig 가져오기

k3s 서버 노드는 `/etc/rancher/k3s/k3s.yaml` 에 kubeconfig 를 둔다 (root 소유). 서버 노드 호스트명과 같은 유저로 SSH 해서 sudo 로 읽어 로컬에 저장:

```bash
# 기존 ~/.kube/config 있으면 백업
cp ~/.kube/config ~/.kube/config.bak.$(date +%Y%m%d-%H%M%S) 2>/dev/null

# 서버 노드(예: berry-0, 유저도 berry-0)에서 kubeconfig 획득
ssh berry-0@berry-0 "sudo cat /etc/rancher/k3s/k3s.yaml" > ~/.kube/config.new

# server 주소를 로컬호스트 → 서버 IP 로 치환
sed -i '' 's|server: https://127\.0\.0\.1:6443|server: https://<SERVER-IP>:6443|' ~/.kube/config.new

# context/cluster/user 이름을 알아보기 쉽게 리네임 (선택)
sed -i '' 's|name: default|name: berry-k3s|g; s|cluster: default|cluster: berry-k3s|g; s|user: default|user: berry-k3s|g; s|current-context: default|current-context: berry-k3s|' ~/.kube/config.new

mv ~/.kube/config.new ~/.kube/config
chmod 600 ~/.kube/config

# 접속 확인
kubectl cluster-info
kubectl get nodes -o wide
```

## 2. ArgoCD 수동 설치 (chicken-and-egg)

ArgoCD Application CR 을 해석할 **ArgoCD 컨트롤러 자체가 없는 빈 클러스터**에서는 `argocd` Application 을 apply 해도 처리할 주체가 없다. 그래서 초기 1회만 helm 으로 직접 설치. 이후로는 self-managed.

chart 는 infra 레포에 vendored 되어 있고(`charts/argo-cd/`) values override 는 `platform/argocd/values.yaml` 에 있다. 로컬 파일로 직접 설치:

```bash
# infra 저장소 루트에서
kubectl create namespace argocd
helm install argocd ./homelab/k8s/charts/argo-cd \
  --namespace argocd \
  -f ./homelab/k8s/platform/argocd/values.yaml \
  --wait --timeout 10m

# 파드 뜨는지 확인
kubectl -n argocd get pod
```

ARM64 노드라면 이미지 pull 에 몇 분 걸릴 수 있다.

## 3. app-of-apps bootstrap

ArgoCD 파드 전부 Running 되면 뿌리 Application 심기:

```bash
cd homelab/k8s/bootstrap
./bootstrap.sh
```

스크립트가 하는 일:
1. kubectl 연결·argocd 네임스페이스 존재 확인
2. `app-of-apps.yaml` apply → ArgoCD 가 `homelab/k8s/` 재귀 스캔 시작 → platform/·apps/ 아래 Application 들을 자동 생성

## 4. 초기 상태 예상

bootstrap 직후 ArgoCD UI 상태:

| Application | 예상 | 이유 |
|---|---|---|
| `sealed-secrets` | Synced·Healthy | 의존성 없음, 가장 먼저 뜸 |
| `argocd` | Synced·Healthy (또는 잠깐 OutOfSync) | 수동 설치한 것과 self-managed diff |
| `postgres` | OutOfSync·Degraded | `postgres-auth` SealedSecret 없음 → [04-postgres.md](04-postgres.md) |
| `cloudflared` | OutOfSync·Degraded | tunnel-token SealedSecret 없음 → [05-cloudflare-tunnel.md](05-cloudflare-tunnel.md) |
| `deep-learner-stg/prod` | OutOfSync·Missing | `ghcr-pull-secret` + `db-credentials` 없음 → [06-adding-an-app.md](06-adding-an-app.md) |

이게 정상이다. 각 SealedSecret 을 만들어 커밋하면 sealed-secrets 컨트롤러가 복호화해서 Secret 을 만들고 파드가 뜸.

## 5. ArgoCD UI 접근

```bash
kubectl port-forward -n argocd svc/argocd-server 8080:443
# https://localhost:8080
```

초기 admin 비밀번호:

```bash
kubectl get secret -n argocd argocd-initial-admin-secret \
  -o jsonpath='{.data.password}' | base64 -d
```

외부 공개 노출은 cloudflared 를 통해서만 → [05-cloudflare-tunnel.md](05-cloudflare-tunnel.md).

## 다음 단계

순서:

1. [10-persistent-volume.md](10-persistent-volume.md) → NFS 셋업 · OpenEBS LocalPV · nfs-subdir provisioner · 3 StorageClass 준비
2. [03-secrets.md](03-secrets.md) → 각 SealedSecret 생성 (postgres-auth · db-credentials · ghcr-pull-secret · cloudflared-tunnel-token)
3. [04-postgres.md](04-postgres.md) → prod DB 수동 생성 + db-credentials 마무리
4. [05-cloudflare-tunnel.md](05-cloudflare-tunnel.md) → 외부 노출 (도메인 준비되면)

각 단계가 끝나면 해당 Application 이 **Synced·Healthy** 로 바뀌는 것이 확인 지표.
