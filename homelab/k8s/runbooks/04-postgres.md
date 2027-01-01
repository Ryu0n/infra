# 04. Postgres 운영

홈랩 단일 인스턴스를 모든 앱이 공유한다. 앱별 · 환경별 DB 를 분리해 격리.

## 스키마

- **인스턴스**: 하나 (`platform/postgres/`, bitnami/postgresql chart, `architecture: standalone`)
- **네임스페이스**: `postgres`
- **노드 배치**: primary 파드는 **berry-0 고정** (`nodeSelector: kubernetes.io/hostname=berry0-desktop`) — SSD 가 여기 달려 있음
- **StorageClass**: `ssd` (OpenEBS LocalPV-hostpath, base path `/mnt/ssd01/openebs-hostpath`) → 자세한 내용 [10-persistent-volume.md](10-persistent-volume.md)
- **Service DNS**: `postgres.postgres.svc.cluster.local:5432`
- **공용 유저**: `deep_learner` (읽기·쓰기 권한)
- **DB**:
  - `deep_learner_stg` (chart install 시 자동 생성)
  - `deep_learner_prod` (운영자가 1회 수동 생성)
- **인증**: 유저·관리자 공용 비밀번호를 `postgres-auth` SealedSecret 에 둠

다른 앱이 붙으면 같은 인스턴스 안에 DB 를 추가 (`<app>_stg`, `<app>_prod`). 인스턴스 분리가 필요해지면 그때 별도 Application 추가. HA 로 가는 미래 이관 계획 → [11-postgres-ha.md](11-postgres-ha.md).

## 초기 세팅 1: postgres-auth SealedSecret

bitnami chart 의 `auth.existingSecret: postgres-auth` 가 이걸 참조. 없으면 Postgres 파드가 뜨지 않음.

```bash
# 강한 비밀번호 생성
PASSWORD="$(openssl rand -base64 32 | tr -d '\n=/+' | cut -c1-32)"
echo "저장: $PASSWORD"   # 1Password 등에 보관

kubectl create secret generic postgres-auth \
  --namespace postgres \
  --from-literal=postgres-password="$PASSWORD" \
  --dry-run=client -o yaml \
| kubeseal \
    --controller-name sealed-secrets-controller \
    --controller-namespace kube-system \
    --format yaml \
> homelab/k8s/platform/postgres/auth.yaml

git add homelab/k8s/platform/postgres/auth.yaml
git commit -m "chore(postgres): postgres-auth SealedSecret"
git push
```

push 뒤 app-of-apps 가 SealedSecret 을 apply → sealed-secrets 가 unseal → Postgres 파드가 뜬다.

## 초기 세팅 2: prod DB 수동 생성

bitnami chart 는 `auth.database` 에 지정한 DB 하나(`deep_learner_stg`)만 자동 생성. prod 는 수동.

```bash
# Postgres 파드 Running 확인 후
kubectl exec -n postgres postgres-0 -- \
  env PGPASSWORD="$(kubectl get secret -n postgres postgres-auth -o jsonpath='{.data.postgres-password}' | base64 -d)" \
  psql -U postgres -c "CREATE DATABASE deep_learner_prod OWNER deep_learner;"

# DB 목록 확인
kubectl exec -n postgres postgres-0 -- \
  env PGPASSWORD="$(kubectl get secret -n postgres postgres-auth -o jsonpath='{.data.postgres-password}' | base64 -d)" \
  psql -U postgres -c "\l"
```

## 초기 세팅 3: 앱별 db-credentials SealedSecret

각 앱 네임스페이스(`<slug>-stg`, `<slug>-prod`)에 DATABASE URL 과 개별 DB_\* 변수를 동시에 담은 Secret 을 만든다. 단일 키로 끝낼 수 없는 이유는 아래 "환경변수 계약" 참고.

```bash
PW="$(kubectl get secret -n postgres postgres-auth -o jsonpath='{.data.postgres-password}' | base64 -d)"
HOST="postgres.postgres.svc.cluster.local"

(
  kubectl create secret generic db-credentials \
    --namespace deep-learner-stg \
    --from-literal=url="postgresql+asyncpg://deep_learner:${PW}@${HOST}:5432/deep_learner_stg" \
    --from-literal=host="$HOST" \
    --from-literal=port="5432" \
    --from-literal=name="deep_learner_stg" \
    --from-literal=user="deep_learner" \
    --from-literal=password="$PW" \
    --dry-run=client -o yaml \
  | kubeseal --controller-name sealed-secrets-controller --controller-namespace kube-system --format yaml
  echo "---"
  kubectl create secret generic db-credentials \
    --namespace deep-learner-prod \
    --from-literal=url="postgresql+asyncpg://deep_learner:${PW}@${HOST}:5432/deep_learner_prod" \
    --from-literal=host="$HOST" \
    --from-literal=port="5432" \
    --from-literal=name="deep_learner_prod" \
    --from-literal=user="deep_learner" \
    --from-literal=password="$PW" \
    --dry-run=client -o yaml \
  | kubeseal --controller-name sealed-secrets-controller --controller-namespace kube-system --format yaml
) > homelab/k8s/apps/deep-learner/db-credentials.yaml
```

## 환경변수 계약: be 와 worker 는 다르다

같은 앱 안에서도 컴포넌트마다 읽는 규약이 다를 수 있다. deep-learner 의 경우:

| 컴포넌트 | 읽는 변수 |
|---|---|
| **be** (FastAPI) | `DATABASE_URL` 우선, 없으면 `DB_HOST/DB_PORT/DB_NAME/DB_USER/DB_PASSWORD` 로 조립 |
| **worker** (DB 큐) | `DB_HOST/DB_PORT/DB_NAME/DB_USER/DB_PASSWORD` **만** 읽음. `DATABASE_URL` 은 보지 않음 |

그래서 `db-credentials` Secret 은 **6키 구조**:
- `url` — be 호환 (SQLAlchemy async 드라이버 포함: `postgresql+asyncpg://...`)
- `host`, `port`, `name`, `user`, `password` — worker 호환

Chart 의 `values.yaml` 에서 `db.credentialsSecretName` 과 `db.urlKey` 로 Secret 이름·URL 키를 파라미터화. be/fe/workers 템플릿이 각자 필요한 키를 `secretKeyRef` 로 꺼내 씀. 앱별로 규약이 다르면 chart values 에서 조정.

## Postgres 접속 (디버그·DB 수동 변경)

```bash
# psql 진입 (관리자)
kubectl exec -n postgres -it postgres-0 -- \
  env PGPASSWORD="$(kubectl get secret -n postgres postgres-auth -o jsonpath='{.data.postgres-password}' | base64 -d)" \
  psql -U postgres

# 특정 DB 로 바로
kubectl exec -n postgres -it postgres-0 -- \
  env PGPASSWORD="$(kubectl get secret -n postgres postgres-auth -o jsonpath='{.data.postgres-password}' | base64 -d)" \
  psql -U deep_learner -d deep_learner_stg
```

로컬 psql/TablePlus 에서 접속하고 싶으면 port-forward:

```bash
kubectl port-forward -n postgres svc/postgres 5432:5432
# 로컬 localhost:5432 로 접속
```

## 공유 인스턴스의 위험

- **폭발 반경**: stg 가 DB 를 과부하시키면 prod 도 영향. 리소스 limit + 필요 시 prod 분리.
- **PVC 손실**: 하나 날아가면 stg/prod 모두 영향. 별도 백업 전략 필요 (현재 없음 — 추후 개선 과제).

## 마이그레이션은 chart Helm hook 이 돌린다

`charts/deep-learner/templates/be/migration-job.yaml` 이 `helm.sh/hook: pre-install,pre-upgrade` 로 선언돼 ArgoCD 가 **PreSync** 로 해석. be 파드가 뜨기 전에 `alembic upgrade head` 를 실행. 실패하면 Sync 가 Degraded 로 멈춤 → `kubectl logs` 로 Job 로그 확인 → [09-troubleshooting.md](09-troubleshooting.md).

CI 쪽에서 별도 migration 단계를 두지 않는다 (앱 배포 흐름과 결합되어 있어야 배포 원자성 유지).
