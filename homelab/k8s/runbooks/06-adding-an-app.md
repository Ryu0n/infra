# 06. 새 앱 추가

앱 슬러그는 kebab-case, DNS-1123 형식([01-architecture.md](01-architecture.md) "앱 슬러그 규칙" 참고).

이 프로세스엔 **복사용 템플릿 디렉터리를 두지 않는다**. 앱마다 구조가 달라서 통일된 placeholder 가 의미를 못 가짐. 대신 `charts/deep-learner/` 와 `apps/deep-learner/` 를 레퍼런스로 복사·수정.

## 전체 흐름

1. **infra 저장소 쪽**: chart + Application + values + SealedSecret
2. **앱 저장소 쪽**: CI workflow + Dockerfile (+ 비즈니스 코드)
3. **Cloudflare 쪽**: Public Hostname 등록 (외부 노출 필요 시)

## 1. infra 저장소: chart

`charts/deep-learner/` 를 `charts/<slug>/` 로 복사 후 비즈니스에 맞게 조정:

- `Chart.yaml` 의 `name`, `description` 변경
- `values.yaml` 조정:
  - `image.repository` (GHCR 경로)
  - 컴포넌트별 포트·리소스·replicaCount
  - 필요한 컴포넌트만 남김 (예: worker 없으면 `workers/` 아래 template 삭제 + values 의 `workers` 블록 제거)
- `templates/` 아래의 `include "deep-learner.xxx"` 를 `include "<slug>.xxx"` 로 전부 교체
- 앱 구조가 be+fe+worker 조합이 아니면 서브디렉터리를 자유롭게 재구성

## 2. infra 저장소: Application + values

`apps/deep-learner/` 를 `apps/<slug>/` 로 복사 후:

- `application-stg.yaml`, `application-prod.yaml`:
  - `metadata.name`: `<slug>-stg`, `<slug>-prod`
  - `spec.sources[0].path`: `homelab/k8s/charts/<slug>`
  - `spec.sources[0].helm.valueFiles`: `$values/homelab/k8s/apps/<slug>/stg/values.yaml` (prod 는 prod)
  - `spec.destination.namespace`: `<slug>-stg`, `<slug>-prod`
- `stg/values.yaml`, `prod/values.yaml`: 앱 chart values 에 맞게 override (환경별로 다른 값)
- `db-credentials.example.yaml`, `ghcr-pull-secret.example.yaml`: 네임스페이스만 치환 (실제 암호문은 3단계에서 생성)

## 3. infra 저장소: SealedSecret

[03-secrets.md](03-secrets.md) 의 공통 패턴을 따름. 앱에 따라 필요한 것:

### GHCR pull 자격 (private 이미지 받기 위해)

```bash
PAT='<read:packages scope PAT>'
USER='<GitHub 사용자명>'
(
  for NS in <slug>-stg <slug>-prod; do
    kubectl create secret docker-registry ghcr-pull-secret \
      --namespace "$NS" \
      --docker-server=ghcr.io \
      --docker-username="$USER" \
      --docker-password="$PAT" \
      --dry-run=client -o yaml \
    | kubeseal --controller-name sealed-secrets-controller --controller-namespace kube-system --format yaml
  done
) > homelab/k8s/apps/<slug>/ghcr-pull-secret.yaml
```

### DB 자격 (DB 쓰는 앱만) → [04-postgres.md](04-postgres.md) "db-credentials" 참고

Postgres 쪽에서도 prod DB 수동 생성 필요 (같은 인스턴스에서 DB 만 분리).

## 4. infra 저장소: git push

```bash
git add homelab/k8s/charts/<slug> homelab/k8s/apps/<slug>
git commit -m "feat(<slug>): chart + ArgoCD Application + SealedSecret"
git push
```

app-of-apps 가 3분 이내(또는 수동 refresh 시 즉시) 새 파일들을 감지해 자식 Application 생성 · SealedSecret apply · 파드 배포 시작.

## 5. 앱 저장소: CI workflow

→ [07-ci-and-deployment.md](07-ci-and-deployment.md) 에 자세히. 요약:

- `.github/workflows/deploy.yml` (이름은 자유) 에 **release 브랜치 push 트리거** 작성
- 변경된 컴포넌트만 빌드 → `ghcr.io/<owner>/<image>` push
- infra 저장소 `apps/<slug>/stg/values.yaml` 의 **중첩 키** (`<component>.image.tag`) bump 커밋
- 레퍼런스 구현: `Ryu0n/deep.learner/.github/workflows/deploy.yml`

앱 저장소에 **`INFRA_DEPLOY_TOKEN`** Secret 등록 필수 (infra 레포 push 권한 PAT).

## 6. Cloudflare Public Hostname (외부 노출 시)

외부 노출이 필요한 컴포넌트가 있으면 → [05-cloudflare-tunnel.md](05-cloudflare-tunnel.md) "3. Public Hostname 등록".

## 확인

- ArgoCD UI 에서 `<slug>-stg`, `<slug>-prod` Application 이 **Synced·Healthy** 인지
- stg 반영 테스트: 앱 저장소 release 브랜치에 코드 push → 자동 배포 완료까지 확인
- prod 반영 테스트: stg 검증 후 infra 레포 prod values PR 머지 → 반영
- 외부 노출 시 브라우저 확인

## 앱 제거

역순으로:

1. Cloudflare Public Hostname 삭제
2. 앱 저장소 아카이브 또는 workflow 비활성
3. infra 레포에서 `apps/<slug>/` + `charts/<slug>/` 디렉터리 삭제 → PR 머지 → ArgoCD prune → 리소스 삭제
4. Postgres DB 정리 (필요 시 `DROP DATABASE`, 수동)
5. SealedSecret 이 참조하던 PAT·비밀번호 리볼브
