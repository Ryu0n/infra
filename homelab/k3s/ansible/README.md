# k3s + Cilium 클러스터 구성 (Ansible)

`../bash/` 의 `setup-k3s-cluster.sh` + `commands/*.sh` 를 Ansible 로 옮긴 구성이다. 기능은 동일하다.

## 구조

```
ansible/
├── ansible.cfg
├── site.yml                       # 전체 플레이북 (phase 1~8)
├── inventory.example.yml          # 인벤토리 예시
├── group_vars/all.yml             # 버전·공통 변수
└── roles/
    ├── preflight/                 # config-cgroup.sh + check-node.sh
    ├── k3s_server/                # config-master.sh
    ├── k3s_agent/                 # config-worker.sh
    ├── cilium/                    # config-cilium.sh + verify-cilium.sh
    └── ohmyzsh/                   # ../../node/bash/setup-ohmyzsh.sh 를 접속 계정으로 실행
```

bash 버전의 phase 와 매핑:

| bash phase            | ansible play         |
| --------------------- | -------------------- |
| [1] cgroup 설정·재부팅 | preflight            |
| [2] 사전 점검         | preflight            |
| [3] 마스터 구성       | k3s_server           |
| [4] 워커 구성 (병렬)  | k3s_agent (forks 10) |
| [5] 노드 등록 대기    | k3s_server 내부 대기 |
| [6] Cilium 설치       | cilium               |
| [7] Ready·검증        | cilium               |
| [8] Oh My Zsh 셋업    | ohmyzsh              |

## 준비

```bash
# 제어 호스트(= 이 플레이북을 돌리는 Mac/워크스테이션)에 Ansible 설치
pip install ansible kubernetes

# Cilium helm chart 를 쓰기 위한 collection
ansible-galaxy collection install kubernetes.core

# 인벤토리 복사·수정 (inventory.yml 은 git 에 올라가지 않는다)
cp inventory.example.yml inventory.yml
```

## 실행

```bash
cd homelab/k3s/ansible

# 연결 테스트
ansible -m ping k3s_cluster

# 전체 구성
ansible-playbook site.yml

# 특정 phase 만
ansible-playbook site.yml --tags preflight    # (tags 추가 후)

# 특정 노드만
ansible-playbook site.yml --limit berry-1

# 변수 재정의
ansible-playbook site.yml -e k3s_version=v1.36.7+k3s1 -e auto_reboot=false
```

## 기존 bash 버전과의 차이

- **멱등성**: 각 task 가 "이미 된 상태"면 건너뛴다. 전체를 반복 실행해도 안전하다.
- **병렬도**: `ansible.cfg` 의 `forks` 로 조절. 워커 수가 많아져도 코드 변경 불필요.
- **상태 전달**: bash 는 `KEY=VALUE` 문자열 파싱 → Ansible 은 `hostvars[masters[0]].k3s_token` 처럼 직접 참조.
- **민감 값**: 조인 토큰 등은 `ansible-vault` 로 암호화하거나 플레이북 외부에서 주입 가능.

## 한계·TODO

- `cilium connectivity test` 는 포함하지 않았다. 필요 시 `cilium` role 끝에 추가.
- SSH 설정이 복잡한 환경이라면 `inventory.yml` 의 `ansible_ssh_common_args` 로 proxy/jump 설정을 넣는다.
