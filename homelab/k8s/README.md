# homelab/k8s — Day 1-2 CI/CD 플랫폼

`homelab/k3s/` ansible/bash 가 완료한 클러스터 위에 플랫폼과 앱을 올린다.
ArgoCD → sealed-secrets → Cloudflare Tunnel 순으로 구성되며, 이후 모든 변경은 git push 로 반영된다.

| 디렉터리 | 역할 |
| --- | --- |
| `bootstrap/` | 뿌리 Application(app-of-apps) 과 초기 bootstrap 스크립트 |
| `platform/argocd/` | ArgoCD 자체 Application (Helm) |
| `platform/sealed-secrets/` | sealed-secrets 컨트롤러 Application |
| `platform/cloudflared/` | Cloudflare Tunnel 클라이언트 Application |
| `platform/postgres/` | 공유 Postgres (bitnami/postgresql Helm) + 인증 SealedSecret |
| `platform/ghcr-pull-secret.example.yaml` | GHCR pull 자격 SealedSecret 예시 |
| `charts/<앱이름>/` | 앱별 Helm chart (앱 저장소에는 비즈니스 로직만 둔다) |
| `apps/<앱이름>/` | 앱 ArgoCD Application(stg/prod) + values override + SealedSecret |

Helm chart 는 앱 저장소가 아닌 **이 infra 저장소** 에 둔다. 앱 저장소는 비즈니스 코드와 Dockerfile 만 둔다.
ArgoCD Application 은 multi-source 로 같은 infra 레포를 두 번 참조한다 — 하나는 chart, 하나는 values 공급원(`ref: values`).

새 앱 추가 시엔 복사용 템플릿 디렉터리를 별도로 두지 않는다. `charts/deep-learner/` 와
`apps/deep-learner/` 가 레퍼런스 샘플 역할을 하므로, 그 둘을 복사·rename 해서 시작하면 된다 (아래 "새 앱 추가 절차" 참고).

## 1단계: ArgoCD 설치

bootstrap 전에 ArgoCD 를 클러스터에 직접 설치한다. chart 는 이 infra 저장소에 vendored 되어 있고(`charts/argo-cd/`), values override 는 `platform/argocd/values.yaml` 에 있다. 이후 ArgoCD 자체도 app-of-apps 가 그 두 파일을 그대로 참조해 관리한다.

```bash
# ArgoCD 네임스페이스 및 설치 (infra 저장소 루트에서 실행)
kubectl create namespace argocd
helm install argocd ./homelab/k8s/charts/argo-cd \
  --namespace argocd \
  -f ./homelab/k8s/platform/argocd/values.yaml
```

### 플랫폼 chart 업그레이드

argo-cd / sealed-secrets / postgresql 은 vendored chart. 업그레이드는:

```bash
# 예: argo-cd 를 10.20.0 으로 올리기
rm -rf homelab/k8s/charts/argo-cd
helm pull argo/argo-cd --version 10.20.0 --untar --destination homelab/k8s/charts/
git add homelab/k8s/charts/argo-cd
git commit -m "chore(argocd): bump chart to 10.20.0"
git push
```

git push 뒤 ArgoCD 가 self-sync 로 업그레이드를 진행한다 (argo-cd 만 예외적으로 PreSync 중 자기 자신 재배포라 짧은 중단 가능).

## 2단계: app-of-apps bootstrap

ArgoCD 가 준비되면 뿌리 Application 하나를 apply 한다. 이후 모든 플랫폼·앱 변경은 git push 로 자동 반영된다.

```bash
# KUBECONFIG 가 클러스터를 가리키고 있는지 확인
kubectl cluster-info

# bootstrap 실행 (단 한 번)
cd homelab/k8s/bootstrap
./bootstrap.sh
```

ArgoCD UI 접근:

```bash
kubectl port-forward -n argocd svc/argocd-server 8080:443
# → https://localhost:8080
```

초기 admin 비밀번호:

```bash
kubectl get secret -n argocd argocd-initial-admin-secret \
  -o jsonpath='{.data.password}' | base64 -d
```

## 비밀값 관리

비밀값은 `kubeseal` 로 암호화해 git 에 커밋한다. 평문은 절대 커밋하지 않는다.

### kubeseal 설치

```bash
# macOS
brew install kubeseal
```

### SealedSecret 생성 예시

```bash
# 1. kubectl 로 Secret 초안을 만들되 클러스터에 적용하지 않는다 (--dry-run=client)
kubectl create secret generic my-secret \
  --namespace my-app-stg \
  --from-literal=api-key=<실제값> \
  --dry-run=client -o yaml \

# 2. kubeseal 로 암호화
| kubeseal \
    --controller-name sealed-secrets-controller \
    --controller-namespace kube-system \
    --format yaml \
> homelab/k8s/apps/my-app/my-secret.yaml

# 3. git 에 커밋
git add homelab/k8s/apps/my-app/my-secret.yaml
git commit -m "chore(my-app): my-secret SealedSecret 추가"
```

### sealed-secrets 복구 절차

컨트롤러 private key 를 분실하면 모든 SealedSecret 복호화가 불가능해진다.

```bash
# 현재 키 백업 (별도 안전한 곳에 보관)
kubectl get secret -n kube-system \
  -l sealedsecrets.bitnami.com/sealed-secrets-key \
  -o yaml > sealed-secrets-key-backup.yaml

# 복구 시: 새 클러스터에 키 복원 후 재적용
kubectl apply -f sealed-secrets-key-backup.yaml
kubectl rollout restart deployment -n kube-system sealed-secrets-controller
```

## Cloudflare Tunnel 설정

### 1. Cloudflare 대시보드에서 Tunnel 생성

1. [Cloudflare Zero Trust](https://one.dash.cloudflare.com) → Network → Tunnels → Create a tunnel
2. 터널 이름 지정 (예: `homelab-k3s`)
3. `cloudflared` → Docker 탭에서 토큰 복사

### 2. 터널 토큰 SealedSecret 생성

```bash
kubectl create secret generic cloudflared-tunnel-token \
  --namespace cloudflared \
  --from-literal=token=<Cloudflare_Tunnel_토큰> \
  --dry-run=client -o yaml \
| kubeseal \
    --controller-name sealed-secrets-controller \
    --controller-namespace kube-system \
    --format yaml \
> homelab/k8s/platform/cloudflared/tunnel-token.example.yaml
```

### 3. Public Hostname 설정

Cloudflare 대시보드 → 해당 Tunnel → Public Hostname:

| 서브도메인 | 서비스 |
| --- | --- |
| `stg.deep-learner.<루트도메인>` | `http://deep-learner-stg-fe.deep-learner-stg.svc.cluster.local:80` |
| `deep-learner.<루트도메인>` | `http://deep-learner-prod-fe.deep-learner-prod.svc.cluster.local:80` |
| `argocd.<루트도메인>` | `http://argocd-server.argocd.svc.cluster.local:80` |

서비스 형식: `http://<서비스명>.<네임스페이스>.svc.cluster.local:<포트>`

be(FastAPI) 는 외부에 노출하지 않는다. fe(Next.js) 가 클러스터 내부에서
`http://<release>-be` 로 호출한다 (chart 의 `fe.apiBaseUrl` 로 override 가능).

## Postgres 초기 세팅

bitnami/postgresql chart 가 `deep_learner` 유저와 `deep_learner_stg` DB 하나를
chart install 시 자동 생성한다. prod DB 는 수동으로 추가한다.

### 1. postgres-auth SealedSecret 생성

```bash
PASSWORD='<강한 비밀번호 생성>'
kubectl create secret generic postgres-auth \
  --namespace postgres \
  --from-literal=postgres-password="$PASSWORD" \
  --dry-run=client -o yaml \
| kubeseal \
    --controller-name sealed-secrets-controller \
    --controller-namespace kube-system \
    --format yaml \
> homelab/k8s/platform/postgres/auth.yaml
```

커밋·푸시하면 ArgoCD 가 Postgres Application 을 sync 한다.

### 2. prod DB 수동 생성

```bash
kubectl exec -n postgres -it postgres-0 -- \
  psql -U postgres -c "CREATE DATABASE deep_learner_prod OWNER deep_learner;"
```

### 3. deep-learner db-credentials SealedSecret 생성

stg/prod 각각에 대해 DATABASE_URL 을 담은 Secret 을 만들고
`homelab/k8s/apps/deep-learner/db-credentials.yaml` 에 이어 붙인다.
상세 절차는 `apps/deep-learner/db-credentials.example.yaml` 주석 참고.

DATABASE_URL 형식:

```
postgresql+asyncpg://deep_learner:<PASSWORD>@postgres.postgres.svc.cluster.local:5432/deep_learner_stg
postgresql+asyncpg://deep_learner:<PASSWORD>@postgres.postgres.svc.cluster.local:5432/deep_learner_prod
```

## GHCR pull 자격 SealedSecret 생성

ArgoCD 가 배포하는 파드가 private GHCR 이미지를 pull 하려면 각 앱 네임스페이스에 `ghcr-pull-secret` 이 있어야 한다.

### GitHub PAT 발급

1. GitHub → Settings → Developer settings → Personal access tokens (classic)
2. Generate new token (classic)
3. 권한: `read:packages` 만 체크
4. 발급된 토큰을 안전하게 보관

### SealedSecret 생성

```bash
# <NAMESPACE> 를 앱 네임스페이스로 교체한다 (예: deep-learner-stg)
kubectl create secret docker-registry ghcr-pull-secret \
  --namespace <NAMESPACE> \
  --docker-server=ghcr.io \
  --docker-username=<GitHub_사용자명> \
  --docker-password=<GitHub_PAT> \
  --dry-run=client -o yaml \
| kubeseal \
    --controller-name sealed-secrets-controller \
    --controller-namespace kube-system \
    --format yaml \
>> homelab/k8s/apps/<앱이름>/ghcr-pull-secret.yaml
```

stg 와 prod 네임스페이스 각각에 대해 실행하고, `---` 구분자로 한 파일에 이어 붙인다.
파일명은 `.example.yaml` 가 아닌 `.yaml` 로 둬야 ArgoCD 가 scan 한다 (`app-of-apps.yaml` 의 `exclude` 참고).

## 앱 저장소 CI 자격 설정

앱 저장소의 GitHub Actions 가 infra 저장소에 커밋하고 GHCR 에 push 하려면 아래 Secret 이 필요하다.

### GHCR push

`GITHUB_TOKEN` 으로 처리된다. 추가 설정 불필요.
(workflow 에 `permissions: packages: write` 가 필요하다 — deep.learner 레퍼런스 workflow 에 포함)

### infra 저장소 push (stg 태그 bump)

앱 저장소에서 infra 저장소로 커밋하려면 PAT 가 필요하다.

1. GitHub → Settings → Developer settings → Personal access tokens (classic)
2. Generate new token (classic)
3. 권한: `repo` (private 저장소라면) 또는 `public_repo` (public 이라면)
4. 앱 저장소 → Settings → Secrets and variables → Actions → New repository secret
5. 이름: `INFRA_DEPLOY_TOKEN`, 값: 발급한 PAT

## 새 앱 추가 절차

앱 슬러그는 kebab-case, DNS-1123 형식이어야 한다 (예: `my-new-app`).
`charts/deep-learner/` 와 `apps/deep-learner/` 를 **레퍼런스로 삼아** 복사·수정하는 방식.
자동화된 템플릿 치환 스크립트는 두지 않는다 — chart 구조가 앱마다 다르기 때문.

### 1. infra 저장소 측 — chart + Application + values

1. `charts/deep-learner/` 를 `charts/<app-slug>/` 로 복사하고 비즈니스에 맞게 수정
   - `Chart.yaml` 의 `name`, `description` 변경
   - `values.yaml` 의 `image.repository`, 서비스별 포트·리소스 등 조정
   - templates/ 하위 파일들의 `include "deep-learner.xxx"` 를 `include "<app-slug>.xxx"` 로 교체
   - 앱 구조가 be+fe+worker 조합이 아니면 서브디렉터리를 자유롭게 재구성
2. `apps/deep-learner/` 를 `apps/<app-slug>/` 로 복사
   - `application-{stg,prod}.yaml` 의 `name`, `namespace`, `path` 안에 들어있는 `deep-learner` 를 새 slug 로 치환
   - `stg/values.yaml`, `prod/values.yaml` 의 서비스 구조를 새 chart 에 맞게 조정
   - `db-credentials.example.yaml`, `ghcr-pull-secret.example.yaml` 의 네임스페이스 치환
3. SealedSecret 생성 (위 섹션 참고)
   - `ghcr-pull-secret.yaml` — stg/prod 네임스페이스에 GHCR pull 자격
   - `db-credentials.yaml` (DB 쓰는 앱만) — DATABASE_URL
   - prod DB 수동 생성 (`CREATE DATABASE <slug>_prod OWNER …`)
4. git push — app-of-apps 가 자동 감지해 배포

### 2. 앱 저장소 측 — CI workflow

앱 저장소에는 비즈니스 코드와 Dockerfile 만 둔다. chart 는 넣지 않는다.
CI workflow 는 다음을 수행한다:

1. 앱 저장소의 **`release` 브랜치 push** 를 트리거로 받음 (main 아님 — main → release 머지 PR 을 승격 게이트로 삼는다)
2. 변경된 컴포넌트만 `linux/arm64` 로 빌드해 GHCR 로 push
   - 이미지 이름은 chart 의 `image.repository` 와 일치해야 함
   - 태그는 `sha-<short-sha>` 로 고정 — 같은 커밋 재실행 시 중복 push 방지
3. 빌드 성공한 컴포넌트의 tag 를 infra 저장소 `apps/<slug>/stg/values.yaml` 에 bump 커밋 (`[skip ci]` 로 CI 루프 방지)

bump 대상 키는 각 chart 가 정한 중첩 스키마에 맞춰야 한다. deep-learner 의 경우:

```yaml
# apps/deep-learner/stg/values.yaml
be: { image: { tag: "sha-..." } }
fe: { image: { tag: "sha-..." } }
workers:
  <name>: { image: { tag: "sha-..." } }   # 폴더 worker-<name> → 키 <name>
```

**레퍼런스 구현:** `Ryu0n/deep.learner` 의 `.github/workflows/deploy.yml` (monorepo 변경 경로 감지 → 컴포넌트별 빌드 → yq 로 중첩 키 bump).
새 앱에 복사해 쓸 때는 트리거 브랜치·필터 경로·컴포넌트 이름·GHCR 리포 이름만 교체하면 된다.

### 3. Cloudflare Public Hostname 추가

외부 노출이 필요한 서비스만. Tunnel → Public Hostname → Add:
- 서브도메인: `stg.<앱이름>` (stg), `<앱이름>` (prod)
- 서비스: `http://<release>-<component>.<네임스페이스>.svc.cluster.local:<port>`
  - 예: `http://my-new-app-stg-fe.my-new-app-stg.svc.cluster.local:80`

## 앱 슬러그 규칙

- kebab-case (소문자·숫자·하이픈)
- DNS-1123 label 준수: 소문자 또는 숫자로 시작·끝, 하이픈 연속 불가
- 최대 63자
- 올바른 예: `deep-learner`, `my-app-v2`
- 잘못된 예: `MyApp`, `my_app`, `-my-app`, `my-app-`
