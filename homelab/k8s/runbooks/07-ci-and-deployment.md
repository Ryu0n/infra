# 07. CI 와 배포 흐름

"앱 저장소 release 브랜치에 코드가 들어오면 stg 에 뜨고, infra 저장소 prod values PR 이 머지되면 prod 에 뜬다" 를 끝까지 잇는 계약.

## 브랜치 승격 모델

| 브랜치·이벤트 | 결과 |
|---|---|
| 앱 저장소 `main` push | 아무 일도 일어나지 않음 (개발용 브랜치) |
| 앱 저장소 `main → release` 머지 PR | 머지 게이트. 리뷰어가 stg 반영 직전에 **묶음으로** 검토 |
| 앱 저장소 `release` push | CI 돌아서 이미지 빌드 + GHCR push + infra 레포 **stg values 자동 bump** → ArgoCD stg 자동 배포 |
| infra 저장소 `apps/<slug>/prod/values.yaml` image tag PR 머지 | ArgoCD prod 자동 sync |

CI 는 **prod values 를 건드리지 않는다**. prod 반영은 infra 레포 PR 로만.

## 앱 저장소 CI workflow 계약

레퍼런스: `Ryu0n/deep.learner/.github/workflows/deploy.yml`. 새 앱 workflow 는 이걸 복사해 앱에 맞게 조정.

### 핵심 요구사항

1. **트리거**: `on.push.branches: [release]` (+ 필요 시 `workflow_dispatch` 수동 실행)
2. **Concurrency 그룹**: infra 저장소 push 가 뒤섞이지 않도록 `deploy-${{ github.ref }}` 로 ref 단위 직렬화 (`cancel-in-progress: false`)
3. **변경 경로 감지**: `dorny/paths-filter@v3` 로 monorepo 에서 변경된 컴포넌트만 빌드
4. **이미지 태그**: `sha-<short-sha>` 고정 — 같은 커밋 재실행 시 중복 push 방지
5. **이미지 빌드**: `linux/arm64` 단일 (홈랩 ARM64 전제), `docker/build-push-action@v5` + gha 캐시
6. **이미지 이름**: `ghcr.io/<owner>/<image>:<tag>` — chart `values.yaml` 의 `image.repository` 와 **정확히 일치**해야 함
7. **infra 레포 bump**: 빌드 성공한 컴포넌트의 tag 만 골라 `apps/<slug>/stg/values.yaml` 의 **중첩 키** 에 yq 로 교체
8. **bump 커밋 메시지**: `[skip ci]` 포함 → infra 저장소에 CI 가 있다면 루프 방지
9. **bump 부분 성공 허용**: `always() + needs.<job>.result == 'success'` 로 컴포넌트 단위 독립 반영

### values bump 스키마

chart 가 컴포넌트별 태그를 어디서 읽는지가 계약. deep-learner 의 경우:

```yaml
# apps/deep-learner/stg/values.yaml
be:      { image: { tag: "sha-..." } }
fe:      { image: { tag: "sha-..." } }
workers:
  <name>: { image: { tag: "sha-..." } }   # 폴더 worker-<name> → values 키 <name>
```

CI 의 yq 명령 (deep.learner workflow 참고):

```bash
yq -i ".be.image.tag = strenv(NEW_TAG)" "$VALUES_FILE"
yq -i ".fe.image.tag = strenv(NEW_TAG)" "$VALUES_FILE"
yq -i ".workers.<name>.image.tag = strenv(NEW_TAG)" "$VALUES_FILE"
```

새 앱은 chart 구조에 맞춰 키 경로만 바꾸면 됨.

## 앱 저장소 측 Secret

workflow 가 두 가지 자격을 쓴다.

### GHCR push (runtime token)

`GITHUB_TOKEN` 으로 처리. 추가 Secret 불필요. workflow 에 `permissions.packages: write` 만 포함 (deep.learner 레퍼런스에 있음).

### infra 저장소 push (PAT)

1. GitHub → Settings → Developer settings → **Personal access tokens (classic)**
2. Generate new token (classic)
3. Scope: `repo` (private 저장소라면) 또는 `public_repo`
4. 앱 저장소 → Settings → Secrets and variables → Actions → New repository secret
5. Name: `INFRA_DEPLOY_TOKEN`, Value: 발급한 PAT

## GHCR pull 자격 (클러스터 측)

클러스터 파드가 private 이미지를 받으려면 각 앱 네임스페이스에 `ghcr-pull-secret` Secret 필요. SealedSecret 으로 만들어 커밋 → [06-adding-an-app.md](06-adding-an-app.md) "3. infra 저장소: SealedSecret" 참고.

## Prod 승격 프로세스

stg 에서 원하는 sha 태그를 확인한 뒤:

1. ArgoCD UI `<slug>-stg` Application 에서 현재 이미지 태그 확인 (예: `sha-a1b2c3d`)
2. infra 저장소에서 `apps/<slug>/prod/values.yaml` 편집:
   ```yaml
   be:
     image:
       tag: "sha-a1b2c3d"   # stg 에서 검증한 값
   ```
3. PR 생성 · 리뷰 · 머지
4. ArgoCD 가 자동 sync (syncPolicy.automated)

CI 는 이 파일을 건드리지 않으므로 "자동 반영 = PR 머지 후" 가 보장됨.

## 롤백

### 앱 단위 (한 컴포넌트만)

infra 저장소에서 해당 환경 values 파일의 `<component>.image.tag` 를 이전 태그로 되돌리는 **revert PR**:

```bash
# stg
git checkout -b revert-be-to-prev-sha
sed -i '' 's/sha-CURRENT/sha-PREV/' homelab/k8s/apps/<slug>/stg/values.yaml
# PR
```

prod 도 동일한 방식 (PR 필수).

### 플랫폼 단위

`platform/<name>/values.yaml` 이나 `charts/<name>/` 를 이전 커밋으로 revert → PR 머지 → ArgoCD sync.

### 완전 수동 rollback (긴급)

```bash
# ArgoCD 수동 sync 를 원하는 커밋으로
kubectl patch application -n argocd <name> --type merge \
  -p '{"operation":{"sync":{"revision":"<commit-sha>","prune":true}}}'
```

단 이건 **git 과 cluster 가 일시적으로 괴리** 되니, 반드시 뒤이어 PR 로 git 상태를 맞춰야 함.

## 배포 실패 시 → [09-troubleshooting.md](09-troubleshooting.md)

자주 보는 증상:
- stg values bump 는 됐는데 파드가 안 뜬다 → ghcr-pull-secret 또는 이미지 태그 오타
- migration Job 실패 → alembic 로그 확인
- CreateContainerConfigError → Secret 키 부재
