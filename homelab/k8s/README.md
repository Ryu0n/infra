# homelab/k8s — Day 1-2 CI/CD 플랫폼

`homelab/k3s/` ansible/bash 가 완료한 클러스터 위에 플랫폼과 앱을 올린다.
ArgoCD → sealed-secrets → Cloudflare Tunnel 순으로 구성되며, 이후 모든 변경은 git push 로 반영된다.

| 디렉터리 | 역할 |
| --- | --- |
| `bootstrap/` | 뿌리 Application(app-of-apps) 과 초기 bootstrap 스크립트 |
| `platform/argocd/` | ArgoCD 자체 Application (Helm) |
| `platform/sealed-secrets/` | sealed-secrets 컨트롤러 Application |
| `platform/cloudflared/` | Cloudflare Tunnel 클라이언트 Application |
| `platform/ghcr-pull-secret.example.yaml` | GHCR pull 자격 SealedSecret 예시 |
| `charts/<앱이름>/` | 앱별 Helm chart (앱 저장소에는 비즈니스 로직만 둔다) |
| `apps/<앱이름>/` | 앱 ArgoCD Application(stg/prod) + values override + SealedSecret |
| `scripts/bump-image-tag.sh` | CI 가 stg values 에 image.tag 를 bump 하는 스크립트 |
| `templates/app-template/` | 새 앱 추가 시 복사할 템플릿 (chart + infra Application + 앱 저장소 workflow) |

Helm chart 는 앱 저장소가 아닌 **이 infra 저장소** 에 둔다. 앱 저장소는 비즈니스 코드와 Dockerfile 만 둔다.
ArgoCD Application 은 multi-source 로 같은 infra 레포를 두 번 참조한다 — 하나는 chart, 하나는 values 공급원(`ref: values`).

## 1단계: ArgoCD 설치

bootstrap 전에 ArgoCD 를 클러스터에 직접 설치한다. 이후 ArgoCD 자체도 app-of-apps 가 관리한다.

```bash
# ArgoCD 네임스페이스 및 설치
kubectl create namespace argocd
kubectl apply -n argocd -f https://raw.githubusercontent.com/argoproj/argo-helm/main/charts/argo-cd/crds/application-crd.yaml
helm install argocd argo-cd \
  --repo https://argoproj.github.io/argo-helm \
  --namespace argocd \
  --version 7.8.26 \
  --set server.service.type=ClusterIP \
  --set server.insecure=true \
  --set dex.enabled=false
```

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
| `stg.deep-learner.<루트도메인>` | `http://deep-learner-stg.svc.cluster.local:80` |
| `deep-learner.<루트도메인>` | `http://deep-learner-prod.svc.cluster.local:80` |
| `argocd.<루트도메인>` | `http://argocd-server.argocd.svc.cluster.local:80` |

서비스 형식: `http://<서비스명>.<네임스페이스>.svc.cluster.local:<포트>`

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
(workflow 의 `permissions: packages: write` 가 필요하다 — 템플릿에 포함)

### infra 저장소 push (stg 태그 bump)

앱 저장소에서 infra 저장소로 커밋하려면 PAT 가 필요하다.

1. GitHub → Settings → Developer settings → Personal access tokens (classic)
2. Generate new token (classic)
3. 권한: `repo` (private 저장소라면) 또는 `public_repo` (public 이라면)
4. 앱 저장소 → Settings → Secrets and variables → Actions → New repository secret
5. 이름: `INFRA_DEPLOY_TOKEN`, 값: 발급한 PAT

## 새 앱 추가 절차

새 앱을 플랫폼에 추가할 때 복사할 절차다. 앱 슬러그는 kebab-case, DNS-1123 형식이어야 한다 (예: `my-new-app`).

### infra 저장소 측 (이 저장소) — chart + Application + values

```bash
APP_SLUG="my-new-app"
GITHUB_ORG="ryu0n"
INFRA_REPO_URL="https://github.com/Ryu0n/infra.git"
APP_DESCRIPTION="my-new-app 앱 chart"

# 1. chart 디렉터리 생성 + 템플릿 복사
mkdir -p homelab/k8s/charts/${APP_SLUG}/templates
cp homelab/k8s/templates/app-template/chart/Chart.yaml \
   homelab/k8s/charts/${APP_SLUG}/Chart.yaml
cp homelab/k8s/templates/app-template/chart/values.yaml \
   homelab/k8s/charts/${APP_SLUG}/values.yaml
cp homelab/k8s/templates/app-template/chart/templates/_helpers.tpl \
   homelab/k8s/charts/${APP_SLUG}/templates/_helpers.tpl
cp homelab/k8s/templates/app-template/chart/templates/deployment.yaml \
   homelab/k8s/charts/${APP_SLUG}/templates/deployment.yaml
cp homelab/k8s/templates/app-template/chart/templates/service.yaml \
   homelab/k8s/charts/${APP_SLUG}/templates/service.yaml

# 2. chart 안의 placeholder 치환
find homelab/k8s/charts/${APP_SLUG} -type f -exec \
  sed -i "s|<APP_SLUG>|${APP_SLUG}|g" {} \;
sed -i "s|<GITHUB_ORG>|${GITHUB_ORG}|g" \
  homelab/k8s/charts/${APP_SLUG}/values.yaml
sed -i "s|<APP_DESCRIPTION>|${APP_DESCRIPTION}|g" \
  homelab/k8s/charts/${APP_SLUG}/Chart.yaml

# 3. Application + stg/prod values 디렉터리 생성
mkdir -p homelab/k8s/apps/${APP_SLUG}/{stg,prod}
cp homelab/k8s/templates/app-template/infra/application-stg.yaml \
   homelab/k8s/apps/${APP_SLUG}/application-stg.yaml
cp homelab/k8s/templates/app-template/infra/application-prod.yaml \
   homelab/k8s/apps/${APP_SLUG}/application-prod.yaml
cp homelab/k8s/templates/app-template/infra/stg-values.yaml \
   homelab/k8s/apps/${APP_SLUG}/stg/values.yaml
cp homelab/k8s/templates/app-template/infra/prod-values.yaml \
   homelab/k8s/apps/${APP_SLUG}/prod/values.yaml
cp homelab/k8s/templates/app-template/infra/ghcr-pull-secret.yaml \
   homelab/k8s/apps/${APP_SLUG}/ghcr-pull-secret.example.yaml

# 4. Application + ghcr-pull-secret placeholder 치환
sed -i "s|<APP_SLUG>|${APP_SLUG}|g" homelab/k8s/apps/${APP_SLUG}/application-stg.yaml
sed -i "s|<APP_SLUG>|${APP_SLUG}|g" homelab/k8s/apps/${APP_SLUG}/application-prod.yaml
sed -i "s|<INFRA_REPO_URL>|${INFRA_REPO_URL}|g" homelab/k8s/apps/${APP_SLUG}/application-stg.yaml
sed -i "s|<INFRA_REPO_URL>|${INFRA_REPO_URL}|g" homelab/k8s/apps/${APP_SLUG}/application-prod.yaml
sed -i "s|<APP_SLUG>|${APP_SLUG}|g" homelab/k8s/apps/${APP_SLUG}/ghcr-pull-secret.example.yaml

# 5. GHCR pull SealedSecret 생성 (위 "GHCR pull 자격 SealedSecret 생성" 참고)
# kubeseal 명령을 stg, prod 네임스페이스 각각 실행해 실제 SealedSecret 을 만든 뒤
# homelab/k8s/apps/${APP_SLUG}/ghcr-pull-secret.yaml (.example 제거) 로 저장한다.

# 6. git push → ArgoCD 가 자동으로 Application 을 감지해 배포
git add homelab/k8s/charts/${APP_SLUG} homelab/k8s/apps/${APP_SLUG}
git commit -m "feat(${APP_SLUG}): chart + ArgoCD Application 추가"
git push
```

### 앱 저장소 측 — workflow 만

앱 저장소에는 비즈니스 코드와 Dockerfile 외에 **CI workflow 하나**만 둔다. chart 는 넣지 않는다.

```bash
# 1. workflow 템플릿 복사
mkdir -p .github/workflows
cp <infra-repo>/homelab/k8s/templates/app-template/app-repo/.github/workflows/build-and-deploy.yml \
   .github/workflows/build-and-deploy.yml

# 2. 치환 (<APP_SLUG>, <GITHUB_ORG>, <INFRA_REPO>)

# 3. INFRA_DEPLOY_TOKEN secret 설정 (위 "앱 저장소 CI 자격 설정" 참고)

# 4. main 에 push → workflow 가 이미지를 빌드·GHCR push 하고
#    infra 저장소의 stg/values.yaml 을 bump 해 stg 배포까지 완료
```

### Cloudflare 대시보드에서 Public Hostname 추가

Tunnel → Public Hostname → Add a public hostname:
- 서브도메인: `stg.<앱이름>` (stg)
- 서브도메인: `<앱이름>` (prod)
- 서비스: `http://<앱이름>-stg.<앱이름>-stg.svc.cluster.local:80` 등

## 앱 슬러그 규칙

- kebab-case (소문자·숫자·하이픈)
- DNS-1123 label 준수: 소문자 또는 숫자로 시작·끝, 하이픈 연속 불가
- 최대 63자
- 올바른 예: `deep-learner`, `my-app-v2`
- 잘못된 예: `MyApp`, `my_app`, `-my-app`, `my-app-`
