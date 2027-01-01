# homelab/k8s 운영 문서

`homelab/k3s/` (Day 0: 클러스터 구성) 위에 플랫폼과 앱을 올리는 Day 1-2 레이어. ArgoCD · sealed-secrets · Postgres · Cloudflare Tunnel 로 구성되며, 초기 ArgoCD 설치 1회 외엔 **모든 변경은 git push 로 반영**된다.

## 빠른 참조

| 상황 | 문서 |
|---|---|
| 큰 그림부터 보고 싶다 | [01-architecture.md](01-architecture.md) |
| 빈 k3s 에서 처음 셋업 | [02-initial-setup.md](02-initial-setup.md) |
| SealedSecret 만들기·관리 | [03-secrets.md](03-secrets.md) |
| Postgres 초기 세팅·접속·DB 생성 | [04-postgres.md](04-postgres.md) |
| 공개 도메인으로 외부 노출 | [05-cloudflare-tunnel.md](05-cloudflare-tunnel.md) |
| 새 앱 플랫폼에 추가 | [06-adding-an-app.md](06-adding-an-app.md) |
| 앱 CI·배포·롤백 흐름 | [07-ci-and-deployment.md](07-ci-and-deployment.md) |
| 일상 운영 명령·chart 업그레이드 | [08-operations.md](08-operations.md) |
| 파드가 안 뜬다·Sync 가 안 된다 | [09-troubleshooting.md](09-troubleshooting.md) |
| PV 엔진 선택 (OpenEBS vs Longhorn vs Ceph) | [10-persistent-volume.md](10-persistent-volume.md) |
| 나중에 Postgres HA 로 이관할 계획 | [11-postgres-ha.md](11-postgres-ha.md) |

## 문서 목록

1. [01-architecture.md](01-architecture.md) — 아키텍처 원칙. app-of-apps · multi-source · 패턴 A · 환경 분기 · 앱 슬러그 규칙.
2. [02-initial-setup.md](02-initial-setup.md) — 빈 클러스터에 처음 셋업. kubeconfig 획득 · ArgoCD 수동 helm install · bootstrap.sh · 초기 상태 해석.
3. [03-secrets.md](03-secrets.md) — kubeseal · SealedSecret 생성 패턴 · 키 rotation 오해 풀기 · 프라이빗 키 백업·복구 · 원문 회전.
4. [04-postgres.md](04-postgres.md) — 공유 인스턴스·DB 분리 · postgres-auth · prod DB 수동 생성 · db-credentials 6키 구조 · be vs worker 환경변수 계약 · alembic migration hook.
5. [05-cloudflare-tunnel.md](05-cloudflare-tunnel.md) — Tunnel 생성 · 토큰 SealedSecret · Public Hostname 매핑.
6. [06-adding-an-app.md](06-adding-an-app.md) — 새 앱 추가 전 과정 (chart · Application · values · SealedSecret · CI · 외부 노출).
7. [07-ci-and-deployment.md](07-ci-and-deployment.md) — release 브랜치 승격 모델 · workflow 계약 · values bump 스키마 · prod 승격 · 롤백.
8. [08-operations.md](08-operations.md) — 플랫폼 chart 업그레이드 · 수동 refresh/sync · 자주 쓰는 진단 명령.
9. [09-troubleshooting.md](09-troubleshooting.md) — 증상별(ImagePullBackOff · CreateContainerConfigError · CrashLoopBackOff · Sync 멈춤) 진단 flow.
10. [10-persistent-volume.md](10-persistent-volume.md) — PV 엔진(OpenEBS LocalPV · Longhorn · Rook/Ceph · nfs-subdir) 비교와 Pi 홈랩 선택 기준. 현재 결정 + 미래 전환 비용.
11. [11-postgres-ha.md](11-postgres-ha.md) — 미래 이관 플랜. SSD 노드 확장 → bitnami replication → (선택) read/write 분리 → cloudnative-pg 전환. 단계별 데이터 영향·롤백·수동 failover 절차.

## 레퍼런스 파일

문서 안에서 자주 참조되는 infra 레포 경로:

- **뿌리 Application**: `bootstrap/app-of-apps.yaml`
- **플랫폼 Application**: `platform/{argocd,sealed-secrets,postgres,cloudflared}/application.yaml` + `values.yaml`
- **플랫폼 chart (vendored)**: `charts/{argo-cd,sealed-secrets,postgresql}/`
- **앱 chart**: `charts/<slug>/`
- **앱 Application + values**: `apps/<slug>/{application-stg,application-prod}.yaml` + `{stg,prod}/values.yaml`
- **앱 SealedSecret**: `apps/<slug>/{ghcr-pull-secret,db-credentials}.yaml`
- **레퍼런스 앱 workflow**: `Ryu0n/deep.learner/.github/workflows/deploy.yml`

## 결정 기록

운영 결정의 "왜" 는 ADR 로 남김. 현재 active:

- `docs/specs/2027-01-01-cicd-platform-v2.md` — 패턴 A · 공유 Postgres · release 승격 · 서비스별 tag 중첩 스키마 (`2026-12-31-cicd-platform.md` 를 supersede)

본문 변경이 필요한 결정 번복은 새 ADR 로 supersession. 승인된 ADR 의 본문은 수정하지 않는다.

## 보수 원칙

- 이 문서는 **코드와 같은 리포** 에 있으므로 변경 시 PR 로 같이 간다.
- 새 앱·플랫폼 컴포넌트가 추가되면 `06-adding-an-app.md` 또는 `08-operations.md` 에 절차 추가.
- 새 troubleshooting 케이스는 `09-troubleshooting.md` 에 증상·조치 쌍으로 기록.
