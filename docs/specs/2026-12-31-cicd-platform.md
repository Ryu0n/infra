---
status: superseded
slug: cicd-platform
created: 2026-12-31
superseded_by: 2027-01-01-cicd-platform-v2
related: [2027-01-01-cicd-platform-v2]
---

# GitHub Actions → GHCR → ArgoCD → Cloudflare CI/CD 플랫폼 도입

## For the reviewer

**What this does.** 홈랩 k3s 위에 "앱 저장소 main 에 push 하면 공개 도메인에서 새 버전이 뜬다" 를 끝까지 잇는 플랫폼을 깐다. 이미지는 GHCR(private) 에, 배포 상태는 이 infra 저장소 git 히스토리에, 외부 노출은 Cloudflare Tunnel 로 간다. 첫 입주자는 `deep.learner`, 두 번째 앱부터는 파일 몇 개 추가로 끝난다.

**Now and after.**

| 상황 | Now | After |
|---|---|---|
| 앱 저장소 main 에 커밋 | 아무것도 자동으로 안 뜸. 운영자가 수기로 이미지 빌드·배포. | Actions 가 `linux/arm64` 이미지 빌드→GHCR push→infra 저장소의 **stg values** 에 태그 커밋. ArgoCD 가 감지해 k3s stg 네임스페이스에 배포. |
| prod 배포 | 수기 | infra 저장소에서 사람이 PR 로 prod values 의 이미지 태그를 올리고 머지하면 ArgoCD 가 prod 네임스페이스에 배포. |
| "지금 홈랩에 뭐가 떠 있지?" | SSH 로 들어가 `kubectl get` | ArgoCD UI 에서 앱·환경별 현재 이미지 태그·sync 상태·drift 확인. |
| 외부 노출 | 홈랩 공인 IP 없음·NAT 뒤. 노출 불가. | `deep-learner.<루트도메인>` 식 앱당 서브도메인 → Cloudflare Tunnel → 클러스터 내부 서비스. |
| 비밀값 (DB 비번, API key) | 수기로 `kubectl create secret`. git 에 없음·재현 불가. | sealed-secrets 로 암호화해 git 에 커밋. 클러스터가 복호화. |
| 새 앱 추가 | 처음부터 설계 | infra 저장소 `homelab/k8s/` 아래에 `ArgoCD Application` + stg/prod values 추가, 앱 저장소에 Actions workflow + Helm chart 추가. 둘 다 템플릿에서 복사. |
| 저장소 계층 | `homelab/k3s/` 가 Day 0 클러스터 구성(ansible) 담당. | `homelab/k3s/` 는 그대로 두고, Day 1-2 운영(ArgoCD · 플랫폼 컴포넌트 · 앱 Application · values) 은 `homelab/k8s/` 아래에 자리한다. |

**Why.** 변경이 작아도 사람이 손으로 돌리면 "지금 뭐가 떠 있는지" 를 git 바깥 지식으로 들고 있어야 한다. 이 플랫폼은 "배포된 상태 = infra 저장소 HEAD" 를 강제해, 사고 시 git revert 로 되돌아갈 수 있게 한다.

**Questions.**

**Q1. 환경(네임스페이스·values 분기)은 몇 개로 시작하나?** — (b) stg + prod. 앱 저장소 `main` push → stg 자동 반영, prod 는 infra 저장소 PR 머지로 수동 승인. 사용자 결정 2026-12-31.

**Q2. ARM64 단일 노드인가, 멀티아키 이미지가 필요한가?** — (a) ARM64 만. 앱 Actions 는 `linux/arm64` 만 빌드. 사용자 결정 2026-12-31.

**Q3. ArgoCD 와 그 소유 리소스(sealed-secrets, cloudflared 등)는 어떻게 부트스트랩하나?** — (a) app-of-apps. 추가로 플랫폼 레벨 매니페스트와 앱 ArgoCD Application·values 파일 모두 `homelab/k8s/` 아래에 둔다 (루트에 `cluster/` 신설하지 않음; 기존 `homelab/k3s/` 와 나란히 Day 1-2 레이어로 배치). 하위 구조는 /impl 의 몫. 사용자 결정 2026-12-31.

**Q4. 도메인 패턴은 어떻게 잡나?** — (a) 앱당 서브도메인. `deep-learner.<루트도메인>` 식. 사용자 결정 2026-12-31.

## Non-goals

- **ArgoCD Image Updater 도입.** CI 가 직접 커밋하는 방식 유지 (git 히스토리 유지가 사용자 결정).
- **Vault / External Secrets.** 비밀값은 sealed-secrets 로 시작. 규모가 커지면 그때 별도 스펙.
- **멀티 클러스터.** 홈랩 단일 k3s.
- **Helm chart 의 세부 설계.** chart 는 각 앱 저장소 소유 (패턴 B). infra 저장소는 Application + values override 만 둔다.
- **앱 저장소(deep.learner 등)의 workflow/chart 파일.** 이 스펙은 템플릿·예시만 제공. 실제 추가는 앱 저장소에서.
- **`homelab/k3s/` 변경.** Day 0 클러스터 부트스트랩(ansible) 은 그대로 둔다. 새 레이어는 `homelab/k8s/` 로 들어간다.
- **`homelab/k8s/` 하위 세부 구조 결정.** 최상위 경로는 `homelab/k8s/` 로 고정되지만, 그 아래 `platform/` vs `apps/` 분리·환경 분기 폴더링 등은 /impl 의 설계 몫.
- **CI 러너 self-hosted 화.** GitHub-hosted runner 로 시작.
- **멀티아키 이미지.** ARM64 단일 노드 전제. AMD64 노드 추가 시 별도 스펙에서 재검토.
- **dev 환경.** stg + prod 2단계로 시작. dev 가 필요해지면 그때 추가.

## Acceptance criteria

- **AC-1.** `homelab/k3s/` ansible 이 완료된 클러스터에서 한 번의 명시된 bootstrap 명령으로 `homelab/k8s/` 아래 app-of-apps 뿌리 Application 이 설치되고, 이후 ArgoCD · sealed-secrets · cloudflared 를 포함한 모든 변경은 git push 만으로 반영된다.
- **AC-2.** `deep.learner` 저장소 `main` 에 커밋 push 하면 관찰 가능한 결과로: (1) GHCR 에 `linux/arm64` 이미지와 새 태그 존재, (2) infra 저장소의 해당 앱 **stg values** 에 image tag bump 커밋 존재, (3) ArgoCD UI 에서 stg Application 이 새 revision 으로 Synced·Healthy, (4) `deep-learner.<루트도메인>` (stg 서브도메인 규칙은 /impl 이 정함) 에 새 버전 응답.
- **AC-3.** prod 배포는 infra 저장소의 해당 앱 **prod values** 파일의 이미지 태그를 올리는 PR 이 머지돼야 반영된다. CI 가 prod values 를 직접 수정하지 않는다.
- **AC-4.** infra 저장소 `homelab/k8s/` 아래에 새 앱용 ArgoCD Application + stg/prod values 를 추가하고 앱 저장소에 workflow + Helm chart 를 추가하면 — 둘 다 문서화된 템플릿 복사·치환 — 추가 작업 없이 AC-2, AC-3 흐름이 돈다.
- **AC-5.** 비밀값은 평문으로 git 에 들어가지 않는다. `SealedSecret` 매니페스트만 커밋되고, 클러스터가 `Secret` 으로 복호화해 파드에 주입한다.
- **AC-6.** 외부 접근은 Cloudflare Tunnel 을 통해서만 가능하다. 각 앱은 자체 서브도메인(`<앱이름>.<루트도메인>`) 으로 노출된다. k3s 노드의 공인 포트는 열지 않고, 터널이 끊기면 외부에서 503/연결 실패가 나지만 클러스터 내부 상태는 영향 없다.
- **AC-7.** ArgoCD UI 에서 각 Application(stg/prod 각각) 의 현재 이미지 태그·git revision·drift 여부를 볼 수 있다.
- **AC-8.** CI 가 infra 저장소에 커밋할 때 쓰는 자격과 GHCR 에 push 할 때 쓰는 자격은 각 앱 저장소 secret 으로 설정하는 방법이 문서화되어 있고, 플랫폼 레벨 자격(ArgoCD 가 GHCR 에서 pull 할 자격)은 sealed-secrets 로 커밋된다.
- **AC-9.** 플랫폼 컴포넌트와 유저 앱 매니페스트는 모두 `homelab/k8s/` 아래에만 존재한다. 루트에 `cluster/` 같은 새 디렉터리는 생성하지 않는다. `homelab/k3s/` 는 Day 0 ansible 만 담고 그대로 둔다.

## Edge cases

| Case | Expected behavior |
|---|---|
| CI 가 infra 저장소 stg values 에 push 실패 (권한·conflict) | Actions 가 실패하고, GHCR 에는 이미지가 올라간 상태. 재실행하면 복구. 배포는 안 됨. |
| ArgoCD 가 image tag 를 봤지만 GHCR pull 실패 (token 만료) | Application 이 `Degraded`. ArgoCD UI 에 pull 에러 노출. 사용자가 sealed-secret 갱신. |
| Cloudflare Tunnel 토큰 만료·회전 | sealed-secret 갱신 후 ArgoCD sync 하면 cloudflared 재기동. 외부 접근 복구 몇 분 지연. |
| 이미지는 ARM64 만 빌드되는데 추후 AMD64 노드가 클러스터에 추가됨 | 해당 앱은 ARM64 노드에만 스케줄. nodeSelector/affinity 로 배제. 멀티아키 전환은 별도 스펙. (default) |
| 같은 commit SHA 에 workflow 재실행 | 같은 태그로 이미지 overwrite 안 함 — 태그에 SHA 포함, 이미 존재하면 push skip·stg values 커밋 skip. |
| sealed-secrets 컨트롤러 private key 분실 | 모든 SealedSecret 해독 불가. 복구 절차(새 키 생성 → 모든 secret 재암호화 → 커밋) 문서화. (default) |
| prod PR 이 머지됐지만 같은 태그가 stg 에 반영된 적이 없음 | ArgoCD 가 prod 에 반영. 자동 차단은 하지 않음 — 리뷰어가 PR 에서 "stg 에 떠 있는 태그인가" 를 확인. (default) |
| stg 가 Degraded 인데 prod PR 을 올림 | 플랫폼은 막지 않음. 리뷰어 책임. (default) |
| 앱 이름이 DNS 라벨로 못 쓰는 문자 포함 | ArgoCD Application 생성 시 거부. 앱 slug 규칙(kebab-case, DNS-1123) 문서화. (default) |

## Alternatives considered

| Alternative | Rejected because |
|---|---|
| ArgoCD Image Updater | 사용자 결정 — git 히스토리로 배포 이력을 남기려는 목적에 어긋남. |
| Flux CD | ArgoCD 가 UI·사용자 결정상 이미 선택됨. 비교 재검토 범위 밖. |
| Helm chart 를 infra 저장소에 집중 (패턴 A) | 사용자 결정 — 앱 저장소 소유(패턴 B)가 "앱 소유자가 배포 모양 결정" 원칙과 맞음. |
| 공인 IP + port-forward / Tailscale funnel | 사용자 결정 — Cloudflare Tunnel 로 확정. |
| Vault / External Secrets Operator | 초기 복잡도 과잉. sealed-secrets 로 시작하고 필요 시 교체. |
| self-hosted Actions runner | 초기 필요 없음. GHCR·Actions 무료 할당 안에서 충분. |
| prod 하나만 운영 | 공개 도메인 노출 하에서 사고 격리 필요. (Q1) |
| dev + stg + prod 3단계 | 초기에 과잉. stg 하나로 시작. (Q1) |
| 멀티아키(amd64+arm64) 이미지 | 홈랩이 ARM64 단일. 빌드 시간·GHCR 공간 두 배. (Q2) |
| ansible role 로 플랫폼 레벨 설치 | 플랫폼 변경이 git 두 곳(ansible + manifest) 으로 흩어짐. (Q3) |
| 루트에 `cluster/` 신설 | `homelab/` 가 이미 홈랩 레이어 묶음. `homelab/k3s/` 와 나란히 `homelab/k8s/` 가 계층상 자연스러움. (Q3) |
| 경로 기반 라우팅 (`<루트도메인>/<앱>`) | 앱이 base path 를 알아야 함. Helm chart 공유성 저하. (Q4) |

## Risks

- **Cloudflare 의존.** Cloudflare 장애 시 외부 접근 불가. 완화: 내부 접근 경로(클러스터 내 Service) 는 유지 → SSH + kubectl port-forward 로 긴급 접근.
- **GHCR private + 홈랩 노드 pull.** 네트워크 또는 token 문제로 pull 실패 시 신규 파드 올라오지 않음. 완화: ArgoCD 알림, 이미지 pull policy 와 재시도 기본값 유지.
- **values 자동 커밋 루프.** CI 가 infra 저장소에 커밋 → ArgoCD sync 는 자동 커밋을 다시 CI 로 돌리지 않도록, infra 저장소의 Actions 는 `[skip ci]` 또는 bot 커밋 필터링.
- **첫 bootstrap 명령의 수동성.** 한 번의 `kubectl apply` 로 뿌리 Application 을 심는 단계가 수동 — 문서화하고 스크립트 한 줄로 축약.
- **롤백.** 앱 단위는 infra 저장소에서 stg 또는 prod values 커밋을 revert. 플랫폼 단위는 `homelab/k8s/` 아래 해당 매니페스트를 이전 커밋으로 되돌리고 ArgoCD sync.
- **stg↔prod 태그 드리프트.** 리뷰어가 수동으로 체크. 자동 가드가 필요해지면 별도 스펙.
