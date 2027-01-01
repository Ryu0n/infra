#!/bin/bash
# 홈랩 k8s Day-1 플랫폼 bootstrap.
#
# homelab/k3s/ ansible/bash 가 완료된 클러스터에서 한 번만 실행한다.
# 이 스크립트가 한 번 실행된 뒤에는 모든 변경을 git push 로 반영한다.
#
# 사전 요구 사항:
#   - kubectl 이 클러스터를 가리키고 있어야 한다 (KUBECONFIG)
#   - ArgoCD 가 클러스터에 설치되어 있어야 한다
#     (설치 방법 → homelab/k8s/runbooks/02-initial-setup.md 참고)
#
# 사용법: ./bootstrap.sh
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_OF_APPS="$SCRIPT_DIR/app-of-apps.yaml"

echo "=== homelab/k8s bootstrap ==="
echo "app-of-apps 뿌리 Application 을 클러스터에 적용합니다."
echo ""

# kubectl 연결 확인
if ! kubectl cluster-info > /dev/null 2>&1; then
  echo "오류: kubectl 이 클러스터에 연결되지 않습니다."
  echo "KUBECONFIG 환경변수 또는 ~/.kube/config 를 확인하세요."
  exit 1
fi

# argocd 네임스페이스 확인
if ! kubectl get namespace argocd > /dev/null 2>&1; then
  echo "오류: argocd 네임스페이스가 없습니다."
  echo "ArgoCD 를 먼저 설치하세요. homelab/k8s/runbooks/02-initial-setup.md 참고."
  exit 1
fi

# app-of-apps 뿌리 Application 적용
kubectl apply -f "$APP_OF_APPS"

echo ""
echo "=== bootstrap 완료 ==="
echo "ArgoCD 가 platform/ 과 apps/ 아래의 Application 을 자동으로 생성합니다."
echo "진행 상황은 ArgoCD UI 에서 확인하세요."
echo ""
echo "ArgoCD UI 접근:"
echo "  kubectl port-forward -n argocd svc/argocd-server 8080:443"
echo "  → https://localhost:8080"
echo ""
echo "초기 admin 비밀번호:"
echo "  kubectl get secret -n argocd argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
