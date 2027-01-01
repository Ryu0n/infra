# 10. Persistent Volume

플랫폼 스토리지 레이어 — **NFS 셋업** · **StorageClass 설계** · **OpenEBS·nfs-subdir provisioner 설치** · **엔진 비교** · **이관 절차**.

PV 를 어느 엔진 위에 올릴지는 규모에 따라 다르다. 이 문서는 **현재 결정** 을 기록하고, **언제 어떤 엔진으로 전환해야 하는지** 판단 기준과 실제 이관 단계를 같이 둔다.

## 현재 플랫폼 구성

```
┌─────────────────────────────────────────────────────────────┐
│ berry-0 (8GB, SSD /mnt/ssd01 916GB, NFS 서버)               │
│   ├── /mnt/ssd01/openebs-hostpath    ← OpenEBS LocalPV 풀   │
│   │        → StorageClass: ssd (RWO)                         │
│   │        → Postgres · 단일 writer DB · 로컬 캐시           │
│   │                                                           │
│   └── /mnt/ssd01/nfs-rwx             ← NFS export root       │
│            → StorageClass: nfs-shared (RWX)                  │
│            → 영상 · 모델 · 미디어 · 공유 아카이브            │
│                                                               │
│ berry-1/2/3 (각 8GB, NFS 클라이언트로 /mnt/shared 마운트)   │
│   └── /var/openebs/local             ← 각 노드 루트 파티션  │
│            → StorageClass: local-storage (RWO)               │
│            → 임시 · per-node 캐시 · 테스트                   │
└─────────────────────────────────────────────────────────────┘
```

워커 노드에 SSD 를 추가로 꽂게 되면, **각 노드 자기 안에서** `/mnt/ssd01` 로 통일 마운트 → 같은 base path `/mnt/ssd01/openebs-hostpath` 에 프로비저닝 → **`ssd` StorageClass 이름 유지** → Postgres·앱 values 에서 고칠 것 없음. [11-postgres-ha.md](11-postgres-ha.md) 참고.

## StorageClass 3 종

| StorageClass | Provisioner | Base path | 노드 | AccessMode | 용도 |
|---|---|---|---|---|---|
| **`ssd`** | openebs.io/local (hostpath) | `/mnt/ssd01/openebs-hostpath` | 모든 노드 공통 (SSD 있는 노드만 실제 사용) | RWO | Postgres · persistent DB · 고빈도 쓰기 |
| **`local-storage`** | openebs.io/local (hostpath) | `/var/openebs/local` | 파드 스케줄된 노드 | RWO | 임시 데이터 · per-node 캐시 · 테스트 |
| **`nfs-shared`** | nfs-subdir-external-provisioner | `/mnt/ssd01/nfs-rwx` (berry-0) | 모든 노드 공유 | **RWX** | 영상 · 모델 · 미디어 · 공유 아카이브 |

세 SC 모두 `volumeBindingMode: WaitForFirstConsumer`, `reclaimPolicy: Retain`.

### 네이밍 규약 — "모든 노드에서 `/mnt/ssd01` 이 그 노드의 첫 SSD"

처음엔 berry-0 만 SSD 가 있다. 그래도 **노드 자기 안에서 번호** 매기는 규약으로 통일:
- berry-0: `/mnt/ssd01` (현재) → 나중에 추가 시 `/mnt/ssd02`
- berry-1/2/3: 처음 꽂을 땐 각자 `/mnt/ssd01`

이러면 OpenEBS LocalPV base path 를 **노드 공통** 으로 선언 가능 → StorageClass 는 하나만 두고 파드 쪽 `nodeSelector` 로 어느 노드에 뜰지 제어.

### 왜 `berry0-ssd`·`node-ssd` 식으로 나누지 않는가

초기에는 `berry0-ssd` 로 노드 이름을 드러내고 나중에 통합 SC 로 바꾸는 안도 있었지만, **SC 를 바꾸면 PVC 도 새로 만들어야 함**. 같은 디스크라도 OpenEBS provisioner 는 새 서브디렉터리(uid) 로 프로비저닝. 즉 **SC 이름 변경 = 데이터 이관 작업 수반**. 이걸 피하려고 처음부터 단일 `ssd` SC 로 시작해 **미래 확장 시에도 이름 유지**.

## 1. NFS 셋업

berry-0 가 이미 `/mnt/ssd01` 을 NFS 로 export 하는 서버 역할. 워커에서 마운트만 하면 됨.

### 1-1. 서버 (berry-0)

`/etc/exports`:
```
/mnt/ssd01    172.30.1.0/24(rw,root_squash,sync,no_subtree_check)
```

대역은 **현재 클러스터 네트워크** 에 맞춰야 함. 이사·리팩터로 네트워크가 바뀌면 `sed -i` 로 수정 + `sudo exportfs -ra`. 그렇지 않으면 worker 에서 `Permission denied` 로 마운트 실패.

`sudo systemctl enable --now nfs-kernel-server`.

### 1-2. 워커 (berry-1/2/3)

```bash
sudo mkdir -p /mnt/shared
sudo mount -t nfs 172.30.1.100:/mnt/ssd01 /mnt/shared

# fstab 영구화 (재부팅 후 자동 마운트)
grep -q '/mnt/shared' /etc/fstab \
  || echo '172.30.1.100:/mnt/ssd01  /mnt/shared  nfs  defaults,_netdev,nofail  0  0' \
     | sudo tee -a /etc/fstab
```

### 1-3. berry-0 경로 통일 (선택)

berry-0 에서는 `/mnt/ssd01` 로 로컬 참조, 워커에서는 `/mnt/shared` 로 NFS 참조 → **같은 데이터가 노드마다 다른 경로**. hostPath 쓰거나 path 통일 필요할 때 어색.

해결: berry-0 에 심링크
```bash
sudo ln -sfn /mnt/ssd01 /mnt/shared
```

이러면 4 노드 전체에서 `/mnt/shared` 가 동일 데이터.

## 2. OpenEBS LocalPV-hostpath 설치

[08-operations.md](08-operations.md) 의 chart vendoring 패턴 따름.

### 2-1. chart vendor

```bash
helm repo add openebs https://openebs.github.io/openebs 2>/dev/null
helm repo update openebs
helm pull openebs/openebs-localpv-provisioner --untar --destination homelab/k8s/charts/
```

(또는 `openebs/openebs` 전체 chart 에서 localpv 만 enable — 여기선 작은 쪽 선택)

### 2-2. Application + values

`platform/openebs-localpv/application.yaml` (multi-source, deep-learner 와 같은 패턴)
`platform/openebs-localpv/values.yaml`:
```yaml
# 필요한 설정만
analytics:
  enabled: false
localpv:
  image:
    pullPolicy: IfNotPresent
  nodeSelector: {}
  # hostpath provisioner 만 필요
```

### 2-3. StorageClass 매니페스트

`platform/storage-classes/ssd.yaml`:
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: ssd
provisioner: openebs.io/local
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Retain
parameters:
  StorageType: hostpath
  BasePath: /mnt/ssd01/openebs-hostpath
```

`platform/storage-classes/local-storage.yaml`:
```yaml
apiVersion: storage.k8s.io/v1
kind: StorageClass
metadata:
  name: local-storage
provisioner: openebs.io/local
volumeBindingMode: WaitForFirstConsumer
reclaimPolicy: Retain
parameters:
  StorageType: hostpath
  BasePath: /var/openebs/local
```

각 노드에 base path 디렉터리 준비가 필요:
- berry-0: `sudo mkdir -p /mnt/ssd01/openebs-hostpath && sudo chown 1000:1000 ...`
- 모든 노드: `sudo mkdir -p /var/openebs/local`

## 3. nfs-subdir-external-provisioner 설치

### 3-1. chart vendor

```bash
helm repo add nfs-subdir https://kubernetes-sigs.github.io/nfs-subdir-external-provisioner 2>/dev/null
helm repo update nfs-subdir
helm pull nfs-subdir/nfs-subdir-external-provisioner --untar --destination homelab/k8s/charts/
```

### 3-2. Application + values

`platform/nfs-provisioner/values.yaml`:
```yaml
nfs:
  server: 172.30.1.100
  path: /mnt/ssd01/nfs-rwx
  mountOptions:
    - nfsvers=4.1
storageClass:
  create: true
  defaultClass: false
  name: nfs-shared
  reclaimPolicy: Retain
  accessModes: ReadWriteMany
```

(chart 가 직접 StorageClass 를 만들도록 → 별도 YAML 불필요)

### 3-3. NFS 디렉터리 준비

berry-0:
```bash
sudo mkdir -p /mnt/ssd01/nfs-rwx
sudo chown nobody:nogroup /mnt/ssd01/nfs-rwx
```

## 4. 엔진 선택 — OpenEBS · Longhorn · Rook/Ceph

PV 엔진 결정은 **두 질문으로 수렴**:

1. 이 PV 에 저장할 데이터가 노드 한 대 죽어도 **자동으로 살아남아야** 하나? (스토리지 HA)
2. 여러 파드가 **동시에 같은 볼륨을 쓰고 읽어야** 하나? (RWX)

| 엔진 | 분산 replica | RWX | Pi 리소스 | 셋업 |
|---|---|---|---|---|
| **OpenEBS LocalPV (hostpath)** | ✗ | ✗ | 낮음 | 낮음 |
| **OpenEBS LocalPV (LVM/ZFS)** | ✗ | ✗ | 낮음 | 중 |
| **OpenEBS Mayastor** | ✓ (NVMe-oF) | ✗ | 중 | 높음 |
| **Longhorn** | ✓ | ✓ (share-manager 모드) | 중 | 중 |
| **Rook/Ceph** | ✓ | ✓ (CephFS) | 높음 | 높음 |
| **nfs-subdir** | NFS 서버 의존 | ✓ | 낮음 | 낮음 |

### OpenEBS LocalPV

**아이디어**: "PV 는 그냥 노드의 로컬 디렉터리다" — 분산 없이 단순 프로비저닝.

- **hostpath**: 노드 디렉터리 아래 파드별 서브디렉터리 (현재 플랜)
- **LVM/ZFS**: 블록/파일 레벨 snapshot · resize 원할 때
- **Rawfile**: 실험용

장점 — 로컬 풀 스피드, 리소스 부담 거의 없음, arm64 완전 지원.
단점 — 분산 없음, RWO 만, 노드 자체 죽으면 파드 rescheduling 실패.

### Longhorn

**아이디어**: "각 노드 디스크를 풀로 묶어 블록을 여러 노드 replica 로 자동 분산" — Rancher 네이티브 분산 블록.

- 각 노드에 engine 파드 (iSCSI target)
- PVC 만들면 replica 수(보통 2-3) 만큼 자동 복제
- 파드 있던 노드 죽으면 → 다른 replica 노드에서 engine 재기동 → 파드 rescheduling

**RWO/RWX 처리**:

| Mode | Longhorn 내부 |
|---|---|
| RWO (기본) | 블록 디바이스를 한 노드에 attach. 다른 replica 는 hot standby |
| RWX | Longhorn **share-manager 파드** 가 내부 NFS 서버 역할. 여러 파드가 POSIX 공유 |

장점 — 진짜 자동 failover, UI, snapshot·backup(S3) 내장, arm64 지원.
단점 — iSCSI 설치 필요, replica × N 배의 공간·네트워크, 1Gbps 에서 쓰기 성능 제한.

### Rook/Ceph

**아이디어**: "분산 스토리지의 끝판왕 Ceph 를 k8s 로 운영" — 블록(RBD)·파일(CephFS)·오브젝트(RGW) 전부.

- MON·MGR·OSD(per disk)·MDS(CephFS)·RGW(S3) 여러 컴포넌트
- 최소 3 노드 × 3 MON
- CRUSH 알고리즘으로 데이터 분산

장점 — 기능 완전체, CephFS 로 RWX, 엔터프라이즈 급 내구성.
단점 — 리소스 부담 큼 (MON/MGR 1GB+, OSD disk 당 1-2GB), 셋업 복잡, 1Gbps 병목, arm64 커버리지 낮음.

### 선택 플로우

```
Q1. 이 PV 에 저장할 데이터가 노드 한 대 죽어도 살아남아야 하나?
    ├─ 아니오 (단일 writer, 백업으로 복구 OK)
    │     → OpenEBS LocalPV-hostpath
    │
    └─ 예
          Q2. RWX (여러 파드 동시 읽고 쓰기) 필요?
          ├─ 예 + NFS 서버 있음  → nfs-subdir-external-provisioner
          ├─ 예 + NFS 서버 없음  → Longhorn (share-manager 모드) 또는 Rook/CephFS
          └─ 아니오 (RWO)         → Longhorn
                                    (리소스 여유 + 여러 앱 → Rook 고려)
```

### 홈랩 Pi 5 × 4 판단

| 단계 | 엔진 | 이유 |
|---|---|---|
| **지금 (단일 SSD, 단일 Postgres)** | OpenEBS LocalPV + nfs-subdir (현재 플랜) | 분산 필요 없음 · 리소스 낭비 없음 · RWX 는 NFS 로 저렴하게 |
| **노드 SSD 확장 후 (4 SSD)** | 여전히 LocalPV. 필요하면 Longhorn 부분 도입 | 실제로 HA 필요한 앱이 생겼을 때 |
| **트래픽·데이터 크게 증가** | Longhorn 또는 Rook/Ceph | 앱이 스토리지 HA 를 실질적으로 요구 |

Ceph 는 Pi 5 × 4 + 1Gbps 에서는 **과잉**. 노드 8+ 에 10Gbps 로 붙으면 고려.

### Longhorn 쓰더라도 Postgres 에는 RWO

**Postgres WAL replication (앱 레벨) + Longhorn 블록 replication (스토리지 레벨)** 은 **이중 복제 오버킬**. 두 가지 조합 가능하지만:

| 조합 | 설명 | 판단 |
|---|---|---|
| Postgres replication + Longhorn RWO | 이중복제 | 오버킬 · 리소스 낭비 |
| 단일 Postgres + Longhorn RWO (HA 는 스토리지만) | 파드 죽으면 Longhorn 이 다른 노드 attach → 파드 재기동 | 수 초~분 다운, 단순. 수동 failover 없음 |
| cloudnative-pg + Longhorn RWO | 앱 + 스토리지 삼중복제 | 극단적 내구성, Pi 홈랩엔 과잉 |

즉 **Longhorn RWX 는 Postgres 용도 아님**. RWX 는 영상·모델·로그 같은 공유 파일 용도.

## 5. 엔진 · StorageClass 간 이관

한 번 고른 엔진에서 다른 엔진으로, 또는 같은 엔진 내에서 다른 SC 로 옮기려면 **앱 레벨 데이터 복사** 필요. 두 provisioner 공존시키고 **앱별 PVC 단위로 점진 이관** 이 안전.

### 공통 패턴

```
1. 새 엔진/SC 준비 (기존은 그대로 두고)
2. 새 PVC 생성
3. 데이터 복사 (앱 레벨)
4. 앱이 새 PVC 참조하게 수정 + 파드 재시작
5. 검증 기간 (구 PVC 아직 보존)
6. 구 PVC 정리
```

### 케이스 1: Postgres — 데이터 없음

현재 deep-learner 처럼 alembic 만 돌리면 되는 상태면 가장 단순:

```
1. 새 엔진 설치 (예: Longhorn)
2. bitnami values 에서 persistence.storageClass 를 새 SC 로 변경
3. 기존 PVC 삭제 (데이터 없으니 부담 없음)
4. ArgoCD sync → 새 PVC 는 새 엔진에서 프로비저닝
5. Postgres 파드 뜨면서 alembic PreSync hook 이 DB 스키마 재생성
6. 앱에서 DB 접속 → 정상 동작 확인
```

### 케이스 2: Postgres — 데이터 있음

```
1. 새 엔진 설치
2. pg_dump:
   kubectl exec -n postgres postgres-0 -- \
     env PGPASSWORD=... pg_dumpall -U postgres -f /tmp/dump.sql
   kubectl cp postgres/postgres-0:/tmp/dump.sql ./dump.sql

3. values 에서 storageClass 변경 + replicas=0 으로 내림 (구 PVC 남김)
4. ArgoCD sync → 새 PVC 프로비저닝
5. replicas=1 로 올려 새 파드 뜨면 pg_restore:
   kubectl cp ./dump.sql postgres/postgres-0:/tmp/dump.sql
   kubectl exec -n postgres postgres-0 -- \
     env PGPASSWORD=... psql -U postgres -f /tmp/dump.sql

6. 검증
7. 구 PV 수동 삭제 (reclaimPolicy: Retain 이면 데이터 유지)
```

### 케이스 3: 일반 파일 PVC (예: NFS → Longhorn RWX)

rsync Job:
```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: pvc-migrate
spec:
  template:
    spec:
      containers:
      - name: rsync
        image: alpine
        command:
        - sh
        - -c
        - apk add --no-cache rsync && rsync -av /old/ /new/
        volumeMounts:
        - { name: old, mountPath: /old, readOnly: true }
        - { name: new, mountPath: /new }
      volumes:
      - name: old
        persistentVolumeClaim: { claimName: <기존 PVC> }
      - name: new
        persistentVolumeClaim: { claimName: <새 PVC> }
      restartPolicy: Never
```

앱 Deployment 에서 PVC 레퍼런스 변경 → 파드 재시작 → 검증 → 구 PVC 삭제.

### 케이스 4: OpenEBS 완전 제거 (엔진 전환 최종 단계)

1. `kubectl get pvc -A | grep openebs` — 남은 PVC 없는지 확인
2. 있으면 각자 이관 완료까지 대기
3. `platform/openebs-localpv/` 삭제 → PR 머지 → ArgoCD prune → provisioner·SC 제거
4. 각 노드 base path 수동 청소 (`rm -rf /mnt/ssd01/openebs-hostpath/*` 등, reclaimPolicy: Retain 이면 잔류 데이터)

## 참고

- OpenEBS: https://openebs.io
- Longhorn: https://longhorn.io
- Rook: https://rook.io
- nfs-subdir: https://github.com/kubernetes-sigs/nfs-subdir-external-provisioner
