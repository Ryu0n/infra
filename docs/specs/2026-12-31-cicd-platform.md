---
status: draft
slug: cicd-platform
created: 2026-12-31
related: []
---

# GitHub Actions → GHCR → ArgoCD → Cloudflare CI/CD 플랫폼 도입

## For the reviewer

**What this does.** 홈랩 k3s 위에 "앱 저장소 main 에 push 하면 공개 도메인에서 새 버전이 뜬다" 를 끝까지 잇는 플랫폼을 깐다. 이미지는 GHCR(private) 에, 배포 상태는 이 infra 저장소 git 히스토리에, 외부 노출은 Cloudflare Tunnel 로 간다. 첫 입주자는 `deep.learner`, 두 번째 앱부터는 파일 몇 개 추가로 끝난다.

**Now and after.**

| 상황 | Now | After |
|---|---|---|
| 앱 저장소 main 에 커밋 | 아무것도 자동으로 안 뜸. 운영자가 수기로 이미지 빌드·배포. | Actions 가 이미지 빌드→GHCR push→infra 저장소 values 에 태그 커밋. ArgoCD 가 감지해 k3s 에 배포. |
| "지금 홈랩에 뭐가 떠 있지?" | SSH 로 들어가 `kubectl get` | ArgoCD UI 에서 앱별 현재 이미지 태그·sync 상태·drift 확인. |
| 외부 노출 | 홈랩 공인 IP 없음·NAT 뒤. 노출 불가. | 공개 도메인 (Cloudflare 구매) → Cloudflare Tunnel → 클러스터 내부 서비스. |
| 비밀값 (DB 비번, API key) | 수기로 `kubectl create secret`. git 에 없음·재현 불가. | sealed-secrets 로 암호화해 git 에 커밋. 클러스터가 복호화. |
| 새 앱 추가 | 처음부터 설계 | infra 저장소에 `ArgoCD Application` + 환경별 `values.yaml` 추가, 앱 저장소에 Actions workflow + Helm chart 추가. 둘 다 템플릿에서 복사. |

**Why.** 변경이 작아도 사람이 손으로 돌리면 "지금 뭐가 떠 있는지" 를 git 바깥 지식으로 들고 있어야 한다. 이 플랫폼은 "배포된 상태 = infra 저장소 HEAD" 를 강제해, 사고 시 git revert 로 되돌아갈 수 있게 한다.

**Questions.**

**Q1. 환경(네임스페이스·values 분기)은 몇 개로 시작하나?**

- (a) prod 하나만 — 모든 push 가 바로 prod. 홈랩 규모·사용자 수에서 가장 단순. 환경 분기 없음.
- (b) stg + prod — 앱 저장소 `main` push → stg 자동, prod 는 수동 승인 (infra 저장소 PR 머지). 사고 시 격리 확보.
- (c) dev + stg + prod — 브랜치별 환경. 실험적 변경까지 분리.
- Recommended: (b), 왜냐면 홈랩이지만 공개 도메인에 노출되고, prod 를 수동 게이트로 두는 비용이 작다.

**Q2. ARM64 단일 노드인가, 멀티아키(AMD64+ARM64) 이미지가 필요한가?**

- (a) ARM64 만 — 앱 저장소 Actions 가 `linux/arm64` 만 빌드. 빌드 시간·캐시 최소. 추후 AMD64 노드 추가 시 다시 결정.
- (b) 멀티아키 (amd64+arm64) — buildx 로 양쪽 빌드. 워크스테이션에서 같은 이미지로 로컬 실행 가능, 빌드 시간·GHCR 저장 공간 두 배.
- Recommended: (a), 왜냐면 홈랩 노드가 라즈베리파이 ARM64 기반이라 하셨고, 로컬 개발은 docker desktop 이 ARM64 에뮬레이션으로 충분.

**Q3. ArgoCD 와 그 소유 리소스(sealed-secrets, cloudflared, cert-manager 등 플랫폼 레벨)는 어떻게 부트스트랩하나?**

- (a) "app-of-apps" — infra 저장소에 루트 ArgoCD Application 하나를 수동으로 `kubectl apply`, 그 Application 이 나머지 플랫폼 컴포넌트와 유저 앱을 모두 거느린다. 초기 커맨드 한 번 후 모두 GitOps.
- (b) ansible role 로 플랫폼 레벨은 설치 — `homelab/k3s/ansible/` 에 argocd·sealed-secrets·cloudflared role 추가. 유저 앱만 ArgoCD 가 관리. 부트스트랩이 선언적이지만 플랫폼 변경이 git 두 곳(ansible + ArgoCD manifest)에 흩어짐.
- Recommended: (a), 왜냐면 Day 1-2 운영(ArgoCD 버전 올리기 등)이 다른 앱과 같은 방식으로 돌아가는 게 일관되다.

**Q4. 도메인 패턴은 어떻게 잡나?**

- (a) 앱당 서브도메인 — `deep-learner.<루트도메인>`. 앱별 Cloudflare Tunnel ingress 룰 하나. 추가 시 DNS 레코드 하나 더.
- (b) 경로 기반 — `<루트도메인>/deep-learner`. DNS 하나, 터널 룰 하나로 끝나지만 앱별 base path 처리 필요 (앱이 해당 가정에 맞춰야 함).
- Recommended: (a), 왜냐면 앱이 base path 를 모르고도 동작해 Helm chart 가 단순해지고, Cloudflare Access 같은 앱별 정책 걸기도 쉽다.

## Non-goals

- **ArgoCD Image Updater 도입.** CI 가 직접 커밋하는 방식 유지 (git 히스토리 유지가 사용자 결정).
- **Vault / External Secrets.** 비밀값은 sealed-secrets 로 시작. 규모가 커지면 그때 별도 스펙.
- **멀티 클러스터.** 홈랩 단일 k3s.
- **Helm chart 의 세부 설계.** chart 는 각 앱 저장소 소유 (패턴 B). infra 저장소는 Application + values override 만 둔다.
- **앱 저장소(deep.learner 등)의 workflow/chart 파일.** 이 스펙은 템플릿·예시만 제공. 실제 추가는 앱 저장소에서.
- **`homelab/k3s/` 변경.** 이 스펙은 `cluster/` 를 신설하고, k3s 부트스트랩은 그대로 둔다.
- **CI 러너 self-hosted 화.** GitHub-hosted runner 로 시작.

## Acceptance criteria

- **AC-1.** `homelab/k3s/` ansible 이 완료된 클러스터에서 한 번의 명시된 bootstrap 명령으로 ArgoCD, sealed-secrets, cloudflared 가 설치되고, 이후 변경은 git push 만으로 반영된다.
- **AC-2.** `deep.learner` 저장소 `main` 에 커밋 push 하면, 관찰 가능한 결과로: (1) GHCR 에 새 이미지 태그 존재, (2) infra 저장소에 image tag bump 커밋 존재, (3) ArgoCD UI 에서 해당 Application 이 새 revision 으로 Synced·Healthy, (4) 공개 도메인에 새 버전 응답. <!-- Q1 -->
- **AC-3.** infra 저장소에 새 앱 디렉터리 하나를 추가(ArgoCD Application + values)하고 앱 저장소에 workflow+chart 를 추가하면 — 둘 다 문서화된 템플릿 복사·치환 — 추가 작업 없이 AC-2 와 같은 흐름이 돈다.
- **AC-4.** 비밀값은 평문으로 git 에 들어가지 않는다. `SealedSecret` 매니페스트만 커밋되고, 클러스터가 `Secret` 으로 복호화해 파드에 주입한다.
- **AC-5.** 외부 접근은 Cloudflare Tunnel 을 통해서만 가능하다. k3s 노드의 공인 포트는 열지 않는다. 터널이 끊기면 외부에서 503/연결 실패가 나지만 클러스터 내부 상태는 영향 없다.
- **AC-6.** ArgoCD UI 에서 각 Application 의 현재 이미지 태그·git revision·drift 여부를 볼 수 있다.
- **AC-7.** CI 가 infra 저장소에 커밋할 때 쓰는 자격(토큰)과 GHCR 에 push 할 때 쓰는 자격은 각 앱 저장소 secret 으로 설정하는 방법이 문서화되어 있고, 플랫폼 레벨 자격(ArgoCD 가 GHCR 에서 pull 할 자격)은 sealed-secrets 로 커밋된다.
- **AC-8.** prod 환경 배포는 infra 저장소에 PR 머지가 있어야 반영된다. stg 는 CI 가 직접 커밋해 자동 반영. <!-- Q1 -->

## Edge cases

| Case | Expected behavior |
|---|---|
| CI 가 infra 저장소에 push 실패 (권한·conflict) | Actions 가 실패하고, GHCR 에는 이미지가 올라간 상태. 재실행하면 복구. 배포는 안 됨. |
| ArgoCD 가 image tag 를 봤지만 GHCR pull 실패 (token 만료) | Application 이 `Degraded`. ArgoCD UI 에 pull 에러 노출. 사용자가 sealed-secret 갱신. |
| Cloudflare Tunnel 토큰 만료·회전 | sealed-secret 갱신 후 ArgoCD sync 하면 cloudflared 재기동. 외부 접근 복구 몇 분 지연. |
| 이미지 빌드는 ARM64 만 됐는데 노드에 AMD64 추가 | 해당 앱은 ARM64 노드에만 스케줄. taint/affinity 로 배제. <!-- Q2 default --> |
| 같은 commit SHA 에 workflow 재실행 | 같은 태그로 이미지 overwrite 안 함 — 태그에 SHA 포함, 이미 존재하면 push skip·values 커밋 skip. |
| sealed-secrets 컨트롤러 private key 분실 | 모든 SealedSecret 해독 불가. 복구 절차(새 키 생성 → 모든 secret 재암호화 → 커밋) 문서화. <!-- default --> |
| prod 로 가는 PR 이 머지됐는데 stg 에 없는 변경 | ArgoCD 가 prod 에 반영. 운영자 책임. 자동 차단은 하지 않음. <!-- Q1 default --> |

## Alternatives considered

| Alternative | Rejected because |
|---|---|
| ArgoCD Image Updater | 사용자 결정 — git 히스토리로 배포 이력을 남기려는 목적에 어긋남. |
| Flux CD | ArgoCD 가 UI·사용자 결정상 이미 선택됨. 비교 재검토 범위 밖. |
| Helm chart 를 infra 저장소에 집중 (패턴 A) | 사용자 결정 — 앱 저장소 소유(패턴 B)가 "앱 소유자가 배포 모양 결정" 원칙과 맞음. |
| 공인 IP + port-forward / Tailscale funnel | 사용자 결정 — Cloudflare Tunnel 로 확정. |
| Vault / External Secrets Operator | 초기 복잡도 과잉. sealed-secrets 로 시작하고 필요 시 교체. |
| self-hosted Actions runner | 초기 필요 없음. GHCR·Actions 무료 할당 안에서 충분. |

## Risks

- **Cloudflare 의존.** Cloudflare 장애 시 외부 접근 불가. 완화: 내부 접근 경로(클러스터 내 Service) 는 유지 → SSH + kubectl port-forward 로 긴급 접근.
- **GHCR private + 홈랩 노드 pull.** 네트워크 또는 token 문제로 pull 실패 시 신규 파드 올라오지 않음. 완화: ArgoCD 알림, 이미지 pull policy 와 재시도 기본값 유지.
- **values 자동 커밋 루프.** CI 가 infra 저장소에 커밋 → ArgoCD sync 는 자동 커밋을 다시 CI 로 돌리지 않도록, infra 저장소의 Actions 는 `[skip ci]` 또는 bot 커밋 필터링.
- **첫 bootstrap 명령의 수동성.** 한 번의 `kubectl apply` 로 뿌리 Application 을 심는 단계가 수동 — 문서화하고 스크립트 한 줄로 축약.
- **롤백.** 앱 단위는 infra 저장소에서 values 커밋 revert. 플랫폼 단위는 `cluster/` 디렉터리 전체를 이전 커밋으로 되돌리고 ArgoCD sync.
