---
status: active
slug: cicd-platform-v2
created: 2027-01-01
supersedes: 2026-12-31-cicd-platform
related: [2026-12-31-cicd-platform]
---

# CI/CD 플랫폼 — 패턴 A · 공유 Postgres · release 승격 · 서비스별 tag

## For the reviewer

**What this does.** `2026-12-31-cicd-platform` 의 흐름(앱 저장소 push → GHCR → infra 저장소 stg values bump → ArgoCD sync → Cloudflare 노출) 은 그대로 두고, 운영 중 번복·추가된 네 가지 결정을 공식화한다. 흐름의 뼈대·AC-1·AC-5·AC-6·AC-7·AC-8·AC-9 는 기존 스펙을 그대로 따른다.

**Now and after.** 기존 스펙 기준 → 현재 코드 기준.

| 지점 | 기존 스펙 | 현재 (이 스펙) |
|---|---|---|
| Helm chart 소유권 | 앱 저장소 (패턴 B) | **infra 저장소 `homelab/k8s/charts/<slug>/`** (패턴 A). 앱 저장소는 비즈니스 코드 + Dockerfile + CI workflow 만. |
| 공유 상태 저장소 | 범위 밖 | **공유 Postgres** 를 platform 레이어에 포함 (`platform/postgres/`, bitnami/postgresql). stg/prod 가 같은 인스턴스 안에서 DB 분리로 공유. |
| 트리거 브랜치 | 앱 저장소 `main` | 앱 저장소 **`release` 브랜치**. `main → release` 머지 PR 이 승격 게이트. |
| stg values 스키마 | 단일 `image.tag` | **서비스별 중첩 키**. 예: `be.image.tag`, `fe.image.tag`, `workers.<name>.image.tag`. monorepo(변경 경로별 빌드) 를 전제. |

**Why.**
- 패턴 A: deep-learner 가 be + fe + worker 3 컴포넌트 umbrella 라 "앱 소유자가 배포 모양 결정" 보다 "chart 재설계·레퍼런스 가치" 가 더 큼. 앱 저장소를 비즈니스 로직으로 좁힘.
- Postgres: be + worker 가 공유 DB 가 필요한데, 네임스페이스마다 Postgres 를 띄우면 리소스 낭비. 홈랩 단일 인스턴스 + DB 분리가 적정.
- release 브랜치: main 자동 반영은 "stg 로 올리기 전에 한 번 더 검토" 를 강제하기 어려움. `release` 로 승격 PR 을 만들면 리뷰어가 stg 반영 직전에 묶음으로 확인 가능.
- 중첩 스키마: monorepo 변경 경로별 빌드 결과를 서비스마다 독립적으로 반영하려면 단일 `image.tag` 로는 부족.

**Questions.** None. (네 결정 모두 운영 중 사용자가 이미 확정)

## Non-goals

- 기존 스펙의 흐름·AC 를 다시 쓰지 않는다. **이 스펙은 번복·추가된 결정만 다룬다.**
- Postgres 외의 플랫폼 레이어 데이터 저장소 (Redis, S3-호환 등). 필요해지면 별도 스펙.
- 네임스페이스별 Postgres 인스턴스 분리. 트래픽/장애 격리 필요 시 재검토.
- deep-learner 외 다른 앱의 chart 구조 결정. 앱마다 자유롭게 (deep-learner 를 레퍼런스로 참고).

## Acceptance criteria

기존 스펙의 AC-1, AC-5, AC-6, AC-7, AC-8, AC-9 는 그대로 유효. 아래는 교체·추가분.

- **AC-2 (교체).** `deep.learner` 저장소 **`release` 브랜치** 에 push 하면 관찰 가능한 결과로: (1) GHCR 에 변경된 컴포넌트별 `linux/arm64` 이미지와 `sha-<short>` 태그 존재, (2) infra 저장소 `homelab/k8s/apps/deep-learner/stg/values.yaml` 의 **해당 컴포넌트 중첩 키** (`be.image.tag`·`fe.image.tag`·`workers.<name>.image.tag`) 에 bump 커밋 존재, (3) ArgoCD UI 에서 `deep-learner-stg` 가 새 revision 으로 Synced·Healthy, (4) `stg.deep-learner.<루트도메인>` 에 새 fe 가 응답.
- **AC-4 (교체).** 새 앱 추가는 (a) `homelab/k8s/charts/<slug>/` 에 chart 직접 작성 (deep-learner 레퍼런스), (b) `homelab/k8s/apps/<slug>/` 에 Application + stg/prod values + SealedSecret, (c) 앱 저장소에 CI workflow 복사 (deep-learner `.github/workflows/deploy.yml` 레퍼런스) 세 단계로 끝난다. 복사-치환 스크립트·템플릿 디렉터리는 두지 않는다.
- **AC-10 (신규).** be/worker 는 `db-credentials` SealedSecret 의 `url` 키에서 DATABASE_URL 을 읽어 공유 Postgres 에 접속한다. stg/prod 는 같은 Postgres 인스턴스의 서로 다른 DB (`deep_learner_stg`, `deep_learner_prod`) 를 쓴다.
- **AC-11 (신규).** alembic migration 은 chart 의 Helm pre-install/pre-upgrade hook Job (`charts/<slug>/templates/be/migration-job.yaml`) 으로 실행된다. CI 는 migration 을 돌리지 않는다.

## Edge cases

기존 스펙의 edge case 테이블은 그대로 유효. 추가분:

| Case | Expected behavior |
|---|---|
| 같은 커밋에서 be 는 빌드 성공, fe 는 실패 | `bump-stg-tags` 잡이 `always()` + 개별 `result == 'success'` 조건으로 성공한 쪽만 bump. be 는 stg 에 반영, fe 는 다음 재실행에서. |
| 앱 저장소 `main` 에만 push 하고 `release` 로 머지하지 않음 | CI 미실행. 배포 안 됨. (의도된 동작 — 승격 게이트) |
| migration Job 실패 | Helm hook 실패로 ArgoCD sync 가 Degraded. be 파드는 이전 버전 유지 (hook 이 PreSync 라 be Deployment 교체 전에 돌림). |
| prod DB 가 Postgres chart install 직후 없음 | bitnami chart 는 `auth.database` 로 지정한 DB (`deep_learner_stg`) 하나만 생성. prod DB 는 운영자가 1회 `CREATE DATABASE deep_learner_prod OWNER deep_learner` 수동 실행. |
| Postgres PVC 손실 | 공유 Postgres 라 stg/prod 모두 영향. 홈랩 백업 정책 필요 (별도 스펙). |

## Alternatives considered

| Alternative | Rejected because |
|---|---|
| 패턴 B 유지 (앱 저장소 chart) | deep-learner 가 umbrella 라 "앱 소유자가 배포 모양 결정" 보다 플랫폼 소유가 자연스러움. 앱 저장소를 비즈니스 로직으로 좁혀 역할 경계 명확화. |
| 네임스페이스별 Postgres 인스턴스 | 홈랩 리소스 낭비. 트래픽·장애 격리가 필요해지면 재검토. |
| main 자동 반영 유지 | stg 반영 직전 리뷰 창이 없음. `release` 승격 PR 이 자연스러운 묶음 리뷰 지점. |
| 단일 `image.tag` + 모든 컴포넌트 같은 태그 공유 | monorepo 에서 변경된 컴포넌트만 빌드하는데 다른 컴포넌트 태그까지 올려버리면 실제로 변하지 않은 Deployment 도 ArgoCD 가 롤아웃 시도. |
| ArgoCD Image Updater | 기존 스펙 결정 유지 (git 히스토리 보존). |

## Risks

- **공유 Postgres 장애 폭발 반경.** stg/prod 가 같은 인스턴스를 공유해 한쪽 세션이 DB 를 압박하면 반대편에 영향. 완화: 리소스 limit 설정, 필요해지면 prod 분리 (별도 스펙).
- **release 브랜치 승격 과부하.** 개발이 느리면 release 가 밀려 "실제 운영" 과 main 괴리 증가. 완화: 짧은 주기로 release 승격, 핫픽스는 release 직접 브랜치.
- **중첩 스키마 bump 충돌.** 두 PR 이 같은 시점에 다른 컴포넌트 tag 를 bump 하면 머지 충돌 가능. 완화: workflow `concurrency.group` 으로 ref 단위 직렬화 (deep.learner workflow 에 이미 적용).
- **스펙·구현 추가 괴리.** 다음 번복/추가 결정이 생기면 이 스펙도 또 superseded 됨. 완화: 작은 결정은 edge case/AC 로 흡수, 큰 결정만 새 ADR.
