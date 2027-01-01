# 01. 아키텍처

`homelab/k3s/` (Day 0: ansible·bash 로 k3s 클러스터 구성) 위에 플랫폼과 앱을 올린다. 초기 수동 단계는 ArgoCD 수동 설치 1회뿐이고, 이후 **모든 변경은 git push 로 반영**된다 (앱 배포 포함).

## 디렉터리

| 경로 | 역할 |
|---|---|
| `bootstrap/` | 뿌리 Application (`app-of-apps`) + 초기 bootstrap 스크립트 |
| `charts/` | Vendored Helm chart. 플랫폼 chart(argo-cd·sealed-secrets·postgresql) + 앱별 chart(deep-learner 등) |
| `platform/<name>/` | 플랫폼 Application + values override (argocd·sealed-secrets·postgres·cloudflared) + 해당 SealedSecret 예시 |
| `apps/<slug>/` | 앱 Application (stg/prod) + values override + SealedSecret (ghcr-pull-secret·db-credentials 등) |
| `runbooks/` | 이 문서들 |

## app-of-apps 패턴

뿌리 Application 하나(`bootstrap/app-of-apps.yaml`)를 클러스터에 수동 apply 하면, ArgoCD 가 **`homelab/k8s/` 아래 모든 Application CR 과 리소스를 재귀 스캔해 자동으로 생성**. 새 앱을 추가하면 뿌리가 그걸 감지해서 자식 Application 을 만들고, 그 자식이 또 자기 chart/리소스를 끌어온다. 2계층 구조.

예외되는 파일은 `app-of-apps.yaml` 의 `exclude` 로 걸러둠: `bootstrap/**` (뿌리 자기 자신), `charts/**` (chart 파일은 helm 으로 렌더링해야지 그 자체로 apply 되면 안 됨), `**/values.yaml` (values 파일은 Application 이 `$values` 로 참조), `**/*.example.yaml` (사용자가 값 채우기 전 placeholder).

## Chart 소유권: 패턴 A

Helm chart 는 **infra 저장소가 소유**한다 (`charts/<slug>/`). 앱 저장소는 비즈니스 코드 + Dockerfile + CI workflow 만. 플랫폼 담당과 앱 개발자의 책임 경계를 파일 수준에서 명확히 나눈다.

## ArgoCD multi-source + `$values` 패턴

각 Application 은 같은 레포를 두 번 참조한다:

```yaml
sources:
  - repoURL: https://github.com/Ryu0n/infra.git
    path: homelab/k8s/charts/<slug>           # chart
    helm:
      valueFiles:
        - $values/homelab/k8s/apps/<slug>/stg/values.yaml
  - repoURL: https://github.com/Ryu0n/infra.git
    ref: values                                # values 공급원
```

`ref: values` 로 두 번째 source 를 **values 공급원으로만 마운트**. 첫 번째 source 의 chart 가 `$values/...` 로 그 값을 읽는다. 플랫폼 chart(`platform/<name>/application.yaml`)도 같은 패턴.

## Umbrella chart 패턴

`deep-learner` 같이 여러 컴포넌트가 있는 앱은 **umbrella chart** 로 구성:

```
charts/deep-learner/
├── Chart.yaml
├── values.yaml                       # 컴포넌트별 기본값
└── templates/
    ├── _helpers.tpl
    ├── be/  (deployment·service·migration-job)
    ├── fe/  (deployment·service)
    └── workers/ (deployment — values.workers 맵 range)
```

각 컴포넌트는 독립 Deployment 로 뜸. `values.workers` 는 맵이라 워커를 키로 추가. `<component>.enabled=false` 로 해당 컴포넌트 비활성 가능.

## Helm hook → ArgoCD PreSync

chart 템플릿의 `helm.sh/hook: pre-install,pre-upgrade` annotation 은 ArgoCD 가 **PreSync hook** 으로 해석한다. 예: be migration Job 이 be 파드가 뜨기 전에 `alembic upgrade head` 를 실행하고 완료돼야 Sync 진행.

## 환경 분기: stg / prod

한 앱당 두 Application (`<slug>-stg`, `<slug>-prod`). 네임스페이스도 분리 (`<slug>-stg`, `<slug>-prod`). 둘 다 ArgoCD `syncPolicy.automated` 켜져 있으나 **승인 게이트는 PR 리뷰**(infra 레포 prod values 수정 PR)로 건다. CI 는 stg values 만 수정.

## 앱 슬러그 규칙

- **kebab-case** (소문자·숫자·하이픈)
- **DNS-1123 label** 준수: 소문자/숫자로 시작·끝, 하이픈 연속 불가
- 최대 63자
- 올바른 예: `deep-learner`, `my-app-v2`
- 잘못된 예: `MyApp`, `my_app`, `-my-app`

## 플랫폼 원칙 한 줄 요약

- **git 에 없으면 존재하지 않는다**: 수동 kubectl 수정 금지, 모든 변경은 PR·커밋·push
- **비밀값은 SealedSecret 으로만**: 평문은 어떤 형태로도 커밋 금지 → [03-secrets.md](03-secrets.md)
- **Chart 는 infra 레포, 앱은 비즈니스 로직만**: 패턴 A
- **release 브랜치 = 승격 게이트**: 앱 저장소 main push 는 아무것도 배포하지 않음 → [07-ci-and-deployment.md](07-ci-and-deployment.md)
