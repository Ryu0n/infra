# 10. Postgres HA 이관 절차

현재 Postgres 는 **single primary** (`architecture: standalone`) — berry-0 SSD 에 PV 고정, HA 없음. 이 문서는 나중에 **각 노드에 SSD 가 확장된 뒤** HA 로 단계적으로 이관하는 절차를 기록한다.

지금 당장의 작업이 아니다. "아직 데이터 잃을 시나리오를 HA 로 막을 만큼 앱이 중요해졌는가?" 를 먼저 판단하고, 그렇지 않으면 **[03-secrets.md](03-secrets.md) 수준의 백업 강화**가 우선순위다.

## 두 가지 HA 를 분리해서 본다

| 레이어 | 단일 장애 시 | HA 수단 |
|---|---|---|
| 스토리지 (PV 데이터) | 디스크·노드 죽으면 데이터 접근 불가 | 분산 블록 스토리지 (Longhorn 등) |
| Postgres (DB 서비스) | primary 파드·노드 죽으면 서비스 중단 | streaming replication + automatic failover |

두 레이어는 **독립** 결정. 이 문서는 DB 레이어만 다룬다. 스토리지 HA 는 별도 과제.

## 오해 해소

### 1. StorageClass 를 "갈아엎지" 않는다

HA 전환해도 `ssd` StorageClass 는 그대로 유지. primary 가 계속 그 PV 를 쓴다. **replica 에 새 PV 가 추가**되는 것뿐.

`ssd` SC 는 base path `/mnt/ssd01/openebs-hostpath` 를 모든 노드 공통으로 선언했기 때문에, 같은 SC 이름으로 primary 는 berry-0 에, replica 들은 berry-1/2/3 에 프로비저닝 된다 (`WaitForFirstConsumer` + 파드 nodeSelector/topologySpread).

```
Before:
  primary (ssd PV on berry-0)

After:
  primary   (ssd PV on berry-0)   ← 데이터 그대로
  replica-0 (ssd PV on berry-1)   ← 빈 상태 → primary 로부터 자동 base backup
  replica-1 (ssd PV on berry-2)
  replica-2 (ssd PV on berry-3)
```

### 2. 데이터 동기화는 Postgres 엔진 레벨

replica 파드가 뜰 때 엔진이 자동으로 primary 에서 **base backup** 받고, 이후 primary 가 **WAL(Write-Ahead Log)** 을 실시간 스트리밍. 파일 복사·rsync 같은 수동 작업 없음. `ms` 수준 lag.

쓰기는 primary 에만. replica 는 read-only. **앱이 read connection 을 분리해야만** replica 가 실질적 읽기 부하를 받음.

## 단계 A. 워커 노드 SSD 확장

**물리**: berry-1/2/3 각 노드에 SSD 연결 · 파티션 · 포맷 · 마운트. 네이밍 규약 상 각 노드 안에서 **첫 SSD 는 `/mnt/ssd01`** → 모든 노드 같은 마운트 경로 유지.

**StorageClass 추가 작업 없음**. 이미 `ssd` 라는 StorageClass 가 `/mnt/ssd01/openebs-hostpath` 를 **모든 노드 공통** base path 로 쓰고 있으니, 각 워커에 그 디렉터리만 준비:

```bash
# 각 워커 노드에서
sudo mkdir -p /mnt/ssd01/openebs-hostpath
sudo chown 1000:1000 /mnt/ssd01/openebs-hostpath
```

이 단계는 Postgres 를 건드리지 않는다. 기존 데이터 안전. 언제든 독립적으로 수행 가능. 자세한 SC 설계는 [10-persistent-volume.md](10-persistent-volume.md).

## 단계 B. bitnami replication 모드로 전환 (수동 failover 수준)

`platform/postgres/values.yaml`:

```yaml
architecture: replication           # standalone → replication

primary:
  nodeSelector:
    kubernetes.io/hostname: berry0-desktop   # primary 는 계속 berry-0
  persistence:
    storageClass: ssd                        # 현재와 같은 SC 그대로
    # existingClaim 은 쓰지 않음. chart 가 기존 PVC 를 그대로 인식
  resources:
    requests: { cpu: 500m, memory: 2Gi }
    limits:   { cpu: 2,    memory: 4Gi }

readReplicas:
  replicaCount: 3                            # berry-1/2/3 각 노드당 1
  persistence:
    storageClass: ssd                        # 같은 SC — WaitForFirstConsumer 로 각 노드에 PV 생성
  # 노드당 1 replica 보장 (한 노드에 여러 replica 쏠림 방지)
  topologySpreadConstraints:
    - maxSkew: 1
      topologyKey: kubernetes.io/hostname
      whenUnsatisfiable: DoNotSchedule
  resources:
    requests: { cpu: 500m, memory: 1Gi }
    limits:   { cpu: 2,    memory: 2Gi }
```

### 핵심: 단일 `ssd` StorageClass 로 끝

bitnami chart 는 `readReplicas.persistence.storageClass` 를 **모든 replica 에 같은 값** 으로 적용. 만약 `berry1-ssd`·`berry2-ssd`·`berry3-ssd` 처럼 노드별 SC 를 따로 만들었다면 chart 를 patch 해야 하지만, 우리는 **`ssd` 하나를 모든 노드 공통 base path 로** 설정해둬서 자연히 회피됨.

- `volumeBindingMode: WaitForFirstConsumer` 로 **파드가 스케줄된 노드**에 PV 프로비저닝
- `topologySpreadConstraints` 로 노드 하나당 replica 하나 보장 → 3 replica 가 berry-1/2/3 에 자동 분산
- **이관 없이** 같은 SC 이름으로 read replica 들이 새 PV 에 뜸

대안 — 각 replica 에 개별 SC 를 꼭 지정해야 한다면 **cloudnative-pg 로 이주** (단계 D). CNPG 는 인스턴스별 storage 지정 가능.

### 적용

```bash
git add homelab/k8s/platform/postgres/values.yaml
git commit -m "feat(postgres): enable replication mode (primary + 3 replicas)"
git push
```

ArgoCD sync → 기존 primary 는 그대로 running → 새 replica 3개가 `WaitForFirstConsumer` 로 각 노드에 PV 프로비저닝 → 각자 primary 로부터 base backup 받고 streaming replication 시작.

```bash
# 확인
kubectl get pod -n postgres
# postgres-0 (primary) + postgres-read-0/1/2 (replicas)

# replication 상태
kubectl exec -n postgres postgres-0 -- env PGPASSWORD=$(...) \
  psql -U postgres -c "SELECT client_addr, state, sync_state, replay_lag FROM pg_stat_replication;"
```

### 이 단계가 제공하는 것

- **읽기 부하 분산** (앱이 read connection 을 따로 만들면)
- **데이터 내구성** — replica 중 하나가 primary 와 동기 상태
- **primary 죽으면 수동 failover 가능** (아래 "failover 수동 절차")

### 이 단계가 제공하지 않는 것

- **자동 failover** — primary 죽어도 서비스는 중단. 운영자가 promote 해야 함.

## 단계 C. 앱 레벨 read/write 분리 (선택)

bitnami chart 가 두 Service 를 만든다:

| Service | 대상 | 용도 |
|---|---|---|
| `postgres` | primary | read + write |
| `postgres-read` | 모든 replica 로 로드밸런싱 | **read-only** |

현재 be 는 `DATABASE_URL` 하나로 primary 만 본다. 읽기 부하를 replica 로 보내려면:

1. **앱 코드 변경**: SQLAlchemy `create_async_engine` 을 두 개 만들고 read/write 분리. Session factory 에서 읽기 쿼리는 read pool 쓰게.
2. **pgbouncer/pgpool middleware**: 앱 코드 안 건드리고 자동 read/write 라우팅. 추가 배포 필요.
3. **하지 않음**: read 부하가 primary 에 몰리지만 홈랩 규모에선 문제 없음. replica 는 hot standby 로만 기능.

3번 가장 간단. 앱이 실제 read 병목을 겪을 때 1 또는 2.

## 단계 D. automatic failover — cloudnative-pg 전환

bitnami replication 모드는 **수동 failover** 만. 자동으로 넘어가게 하려면:

### 옵션 1. patroni + etcd 추가

별도 etcd 배포 + patroni 설정. bitnami chart 는 내장 patroni 없으니 chart 자체를 재설계해야 해서 **비추천**.

### 옵션 2. cloudnative-pg operator 전환 (추천)

CNPG 는:
- 자동 failover (leader election 내장, etcd 불필요)
- PITR · 백업 · restore 내장
- pgvector 같은 extension 선언적 관리
- rolling update · minor version upgrade 자동
- arm64 지원

### CNPG 이주 단계

1. **CNPG operator 설치**: `platform/cnpg-operator/` 에 Application 추가 (helm chart `cloudnative-pg`)
2. **CNPG Cluster CR 작성**: `platform/postgres-cnpg/cluster.yaml`
   ```yaml
   apiVersion: postgresql.cnpg.io/v1
   kind: Cluster
   metadata:
     name: postgres
     namespace: postgres
   spec:
     instances: 3                        # primary + 2 replica (HA)
     imageName: ghcr.io/cloudnative-pg/postgresql:18.7
     bootstrap:
       pg_basebackup:                    # 기존 Postgres 에서 데이터 복사
         source: bitnami-postgres
     externalClusters:
       - name: bitnami-postgres
         connectionParameters:
           host: postgres.postgres.svc.cluster.local
           user: postgres
         password:
           name: postgres-auth
           key: postgres-password
     storage:
       storageClass: ssd                 # 현재 통합 SC 그대로
       size: 20Gi
     postgresql:
       parameters:
         shared_buffers: "1GB"
         max_connections: "200"
   ```
3. **CNPG Cluster 부트스트랩**: `kubectl apply` → operator 가 기존 bitnami primary 에서 **pg_basebackup 으로 데이터 복사** → 새 cluster 3 인스턴스 기동
4. **앱 연결 전환**: be/worker 의 db-credentials SealedSecret 호스트를 기존 `postgres.postgres.svc.cluster.local` → CNPG 가 만드는 `postgres-rw.postgres.svc.cluster.local` (read-write) 또는 `postgres-ro` (read-only) 로 교체. 새 SealedSecret 생성 · 커밋 · 파드 재시작
5. **검증 기간** (하루~며칠): 양쪽 cluster 병행 운영. 트래픽 문제 없으면
6. **기존 bitnami 해체**: `platform/postgres/` 디렉터리 삭제 · PR 머지 → ArgoCD prune → StatefulSet/PVC 제거. PV reclaimPolicy 가 Retain 이면 기존 데이터 남음 (롤백 대비)

### 이주 중 다운타임

`pg_basebackup` 단계는 **온라인** (기존 DB 에 쓰기 계속 가능). 앱 연결 전환 시점에만 짧은 다운 — 커넥션 드레이닝 + 파드 재시작 합쳐 보통 **수 초~수십 초**. 큰 작업 앞에 announcement 로 충분.

## 실전: 수동 failover 절차 (단계 B 까지만 적용된 상태)

primary 가 죽어서 replica 를 primary 로 승격:

```bash
# 1. 어느 replica 를 쓸지 결정 (가장 최신 lag 짧은 것)
kubectl exec -n postgres postgres-0 -- env PGPASSWORD=$(...) \
  psql -U postgres -c "SELECT * FROM pg_stat_replication ORDER BY replay_lag NULLS FIRST LIMIT 1;"

# 2. 해당 replica 에서 promote
kubectl exec -n postgres postgres-read-0 -- \
  psql -U postgres -c "SELECT pg_promote();"

# 3. Service 엔드포인트를 새 primary 로 redirect
# bitnami 는 label selector 기반이라 파드의 role 라벨만 바꾸면 됨
kubectl label pod -n postgres postgres-read-0 role=primary --overwrite
kubectl label pod -n postgres postgres-0 role=replica --overwrite   # 죽은 파드

# 4. 앱은 같은 Service DNS 를 보니 연결만 끊기고 재접속
# 5. 나중에 죽은 노드 복구되면 새 primary 에서 base backup 받아 replica 로 재합류
```

이 모든 걸 operator 가 자동으로 하는 것이 **CNPG 의 가치**.

## Longhorn/Rook 같은 분산 스토리지를 쓰면 어떻게 되나?

Longhorn 이나 Rook/Ceph 는 **볼륨 레벨** 에서 데이터를 여러 노드 replica 로 복제하는 엔진. 두 가지 오해를 피해야 함:

### 오해 1. "Longhorn 쓰면 Postgres HA 자동으로 됨"

반만 맞음. Longhorn 은 **블록 레벨** 가용성만 제공:

| 조합 | 제공되는 것 | 부족한 것 |
|---|---|---|
| 단일 Postgres instance + Longhorn RWO | 파드 있던 노드 죽으면 Longhorn 이 다른 replica 노드에 블록 attach → 파드 rescheduling (수 초~분 다운) | read 부하 분산 없음 · 수 초~수 분 서비스 단절 |
| Postgres replication + Longhorn RWO | **이중복제** — WAL 레벨 + 블록 레벨 | 리소스 낭비 큼. 실질 이득은 "서비스 단절 없음" |
| cloudnative-pg + Longhorn RWO | **삼중복제** (CNPG instances × Longhorn replicas) | Pi 홈랩 자원 부담 매우 큼 |

홈랩 실용 판단:
- **읽기 분산 + 수동 failover** 로 OK → 이 문서의 단계 B (OpenEBS LocalPV + WAL replication)
- **자동 failover 필요** → 단계 D (CNPG + OpenEBS LocalPV, **Longhorn 없이 가능**)
- **노드 자체가 죽어도 서비스 안 끊겨야 함** → CNPG + Longhorn (삼중복제 수용)

### 오해 2. "Postgres replica 에는 RWX 가 있어야 여러 파드가 공유"

아님. **Postgres 는 인스턴스마다 자기 데이터 디렉터리** 를 가져야 함. 여러 파드가 같은 디렉터리를 공유하면 데이터 손상. 따라서:

- Postgres HA 를 Longhorn 으로 하든 OpenEBS LocalPV 로 하든 **항상 RWO** PVC × N (인스턴스 수만큼)
- Longhorn RWX 는 Postgres 아니라 **영상 · 모델 파일 · 로그 수집** 같은 공유 파일 용도

자세한 엔진 비교·전환 비용 → [10-persistent-volume.md](10-persistent-volume.md).

## 롤백 전략

| 단계 | 롤백 |
|---|---|
| A (워커 SSD 확장) | 새 노드의 base path 디렉터리 제거. 기존 PV 영향 없음 |
| B (replication) | `architecture: standalone` 으로 되돌리고 replica 제거. primary PV 그대로 유지 |
| C (앱 read/write 분리) | 앱 코드 revert |
| D (CNPG 이주) | 앱 연결을 기존 bitnami Service 로 되돌림. bitnami Postgres 는 단계 6 전까진 그대로 running — 항상 fallback 가능 |

## 언제 이 문서를 실행해도 되나 체크리스트

- [ ] 실제로 primary 죽으면 **서비스가 서야 하는** 앱이 돌고 있다
- [ ] 각 워커 노드에 SSD 가 꽂혀 있다 (또는 꽂을 예정이다)
- [ ] 백업 정책이 이미 돌고 있다 — HA 는 백업 대체재가 아님 → [03-secrets.md](03-secrets.md)
- [ ] 복잡도 증가를 감당할 만큼 앱이 중요하다

세 개 이상 체크되면 단계 B 시작. 네 개 다면 D 까지 계획.

## 참고

- bitnami postgresql chart values 문서: `charts/postgresql/README.md` (vendored chart 내부)
- CNPG 공식: https://cloudnative-pg.io
- streaming replication 개념: Postgres 공식 문서 "26.2. Log-Shipping Standby Servers"
