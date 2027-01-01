# 05. Cloudflare Tunnel (외부 노출)

홈랩은 공인 IP 가 없고 NAT 뒤. Cloudflare Tunnel 로 클러스터 내부 Service 를 공개 도메인에 매핑한다. 포트 개방 없음.

## 개념

- **Cloudflare Tunnel**: Cloudflare 측 엣지와 클러스터 안 `cloudflared` 파드 사이에 **outbound-only** 암호화 터널 유지
- **Public Hostname**: `<sub>.<root>` 요청 → Cloudflare → 터널 → 클러스터 내 Service URL
- **cloudflared 파드**: `platform/cloudflared/` 에서 관리. 2개 replica (가용성).

## 사전 준비: Cloudflare 계정

- 루트 도메인 1개 (Cloudflare 네임서버로 위임되어 있어야 함)
- Zero Trust 대시보드 접근 권한

## 1. Cloudflare Tunnel 생성

1. [Cloudflare Zero Trust](https://one.dash.cloudflare.com) → **Networks → Tunnels → Create a tunnel**
2. 터널 이름 지정 (예: `homelab-k3s`)
3. Connector 선택 화면 → **cloudflared** → **Docker** 탭
4. 표시된 토큰 복사 (긴 문자열, `eyJ...` 로 시작)

## 2. tunnel-token SealedSecret 생성

cloudflared 파드가 환경변수 `TUNNEL_TOKEN` 으로 읽는다.

```bash
TOKEN='<Cloudflare_대시보드에서_복사한_토큰>'

kubectl create secret generic cloudflared-tunnel-token \
  --namespace cloudflared \
  --from-literal=token="$TOKEN" \
  --dry-run=client -o yaml \
| kubeseal \
    --controller-name sealed-secrets-controller \
    --controller-namespace kube-system \
    --format yaml \
> homelab/k8s/platform/cloudflared/tunnel-token.yaml

git add homelab/k8s/platform/cloudflared/tunnel-token.yaml
git commit -m "chore(cloudflared): tunnel-token SealedSecret"
git push
```

커밋 · push 후 app-of-apps 가 반영 → cloudflared 파드가 토큰 읽고 터널 연결 → Cloudflare 대시보드에서 **Connector: HEALTHY** 로 바뀜.

## 3. Public Hostname 등록

Zero Trust → 해당 Tunnel → **Public Hostname → Add a public hostname** → route type 은 **Published application**.

### 서브도메인 네이밍 규약 — 반드시 **1-level**

Cloudflare 무료 Universal SSL 은 **`<domain>` 과 `*.<domain>` 만** 커버. `stg.deep-learner.ryu0n.com` 처럼 **2-level deep (`<sub>.<sub>.<domain>`)** 은 wildcard 에 안 들어가서 **TLS handshake 실패** (`sslv3 alert 40`).

그래서 환경 prefix 는 **`.` 대신 `-`** 로 붙인다:

| 잘못됨 (2-level, TLS fail) | 맞음 (1-level) |
|---|---|
| `stg.deep-learner.ryu0n.com` | `stg-deep-learner.ryu0n.com` |

2-level 꼭 써야 하면 Cloudflare **ACM 유료($10/mo) + Total TLS** 가 필요.

### 플랫폼 UI

| 서브도메인 | Service |
|---|---|
| `argocd.<루트도메인>` | `http://argocd-server.argocd.svc.cluster.local:80` |

### 앱 (deep-learner 예시, 루트도메인 = ryu0n.com)

fe 만 외부 노출, be 는 클러스터 내부 전용. 앱별로 네임스페이스 분리:

| 서브도메인 | Service |
|---|---|
| `stg-deep-learner.ryu0n.com` | `http://deep-learner-stg-fe.deep-learner-stg.svc.cluster.local:80` |
| `deep-learner.ryu0n.com` | `http://deep-learner-prod-fe.deep-learner-prod.svc.cluster.local:80` |

**Service URL 형식**: `http://<release>-<component>.<namespace>.svc.cluster.local:<port>`
- `<release>` = ArgoCD Application 이름 (`deep-learner-stg` 등)
- `<component>` = chart 가 만드는 Deployment 접미사 (`be`, `fe` 등)

## 4. Cloudflare DNS (자동)

Public Hostname 을 추가하면 Cloudflare 가 해당 서브도메인에 **CNAME → tunnel** 레코드를 자동으로 만든다. 별도 DNS 작업 불필요.

## 새 앱 추가 시 체크

새 앱을 플랫폼에 추가할 때([06-adding-an-app.md](06-adding-an-app.md)) 외부 노출이 필요한 컴포넌트가 있다면 Public Hostname 도 같이 등록. 위 네이밍 규약(**1-level only, env prefix 는 `-`**) 따름:

- stg: `stg-<slug>.<루트도메인>`
- prod: `<slug>.<루트도메인>`

## 장애

| 증상 | 원인·조치 |
|---|---|
| Cloudflare 대시보드 Connector DOWN | cloudflared 파드 상태 확인 (`kubectl -n cloudflared get pod`, log). 토큰 유효성 확인. |
| 브라우저 502/Bad Gateway | 공개 hostname 이 가리키는 Service 가 실제로 존재하는지 (네임스페이스·이름·포트). `kubectl -n <ns> get svc` |
| 토큰 만료·회전 필요 | [03-secrets.md](03-secrets.md) 의 "비밀값 실제 회전" 참고 + cloudflared Deployment 재시작 |

## 보안

- **Cloudflare 의존**: 장애 시 외부 접근 불가. 내부는 유지 — SSH + `kubectl port-forward` 로 긴급 접근 가능.
- **토큰 유출 시**: Cloudflare 대시보드에서 Tunnel 삭제 → 새로 생성 → 새 토큰으로 SealedSecret 교체.
- **Zero Trust Access 정책**: 필요 시 Cloudflare 측에서 해당 hostname 에 SSO 등 접근 제어 추가 가능 (기본은 공개).
