#!/bin/bash
# infra 저장소의 stg values 파일에서 image.tag 를 새 태그로 교체하고 커밋·push 한다.
#
# 앱 저장소의 GitHub Actions workflow 에서 호출한다.
# (templates/github-actions/ 의 workflow 예시 참고)
#
# 사용법:
#   ./bump-image-tag.sh <앱-슬러그> <새-이미지-태그>
#
# 예시:
#   ./bump-image-tag.sh deep-learner sha-a1b2c3d
#
# 환경변수 (GitHub Actions 에서 주입):
#   GITHUB_TOKEN  - infra 저장소 push 권한이 있는 PAT (또는 GitHub App 토큰)
#   INFRA_REPO    - infra 저장소 (기본값: ryu0n/cicd-platform-orca)
#   GIT_USER_NAME - 커밋 작성자 이름 (기본값: github-actions[bot])
#   GIT_USER_EMAIL- 커밋 작성자 이메일 (기본값: github-actions[bot]@users.noreply.github.com)
set -euo pipefail

APP_SLUG="${1:-}"
NEW_TAG="${2:-}"

if [ -z "$APP_SLUG" ] || [ -z "$NEW_TAG" ]; then
  echo "사용법: $(basename "$0") <앱-슬러그> <새-이미지-태그>"
  echo "예시:  $(basename "$0") deep-learner sha-a1b2c3d"
  exit 2
fi

# DNS 라벨 형식(kebab-case, 소문자, 숫자, 하이픈) 검사
if ! [[ "$APP_SLUG" =~ ^[a-z0-9][a-z0-9-]*[a-z0-9]$ ]] && [[ "${#APP_SLUG}" -gt 1 ]]; then
  echo "오류: APP_SLUG 는 kebab-case DNS 라벨이어야 합니다 (소문자·숫자·하이픈, 하이픈으로 시작/끝 불가)."
  echo "      받은 값: $APP_SLUG"
  exit 2
fi

INFRA_REPO="${INFRA_REPO:-ryu0n/cicd-platform-orca}"
GIT_USER_NAME="${GIT_USER_NAME:-github-actions[bot]}"
GIT_USER_EMAIL="${GIT_USER_EMAIL:-github-actions[bot]@users.noreply.github.com}"

# GITHUB_TOKEN 으로 clone URL 구성
if [ -z "${GITHUB_TOKEN:-}" ]; then
  echo "오류: GITHUB_TOKEN 환경변수가 없습니다."
  exit 1
fi

CLONE_URL="https://x-access-token:${GITHUB_TOKEN}@github.com/${INFRA_REPO}.git"
WORK_DIR="$(mktemp -d)"
# 종료 시 임시 디렉터리 정리
trap 'rm -rf "$WORK_DIR"' EXIT

VALUES_FILE="homelab/k8s/apps/${APP_SLUG}/stg/values.yaml"

echo "infra 저장소 clone: $INFRA_REPO"
git clone --depth=1 "$CLONE_URL" "$WORK_DIR"

cd "$WORK_DIR"

if [ ! -f "$VALUES_FILE" ]; then
  echo "오류: $VALUES_FILE 를 찾을 수 없습니다."
  echo "      homelab/k8s/apps/${APP_SLUG}/stg/values.yaml 이 존재하는지 확인하세요."
  exit 1
fi

# 이미 같은 태그면 커밋하지 않는다 (같은 commit SHA 로 workflow 재실행 시 중복 방지)
CURRENT_TAG="$(grep -E '^\s+tag:' "$VALUES_FILE" | head -n1 | sed 's/.*tag:[[:space:]]*//' | tr -d '"')"
if [ "$CURRENT_TAG" = "$NEW_TAG" ]; then
  echo "stg values 의 image.tag 가 이미 '$NEW_TAG' 입니다. 커밋을 건너뜁니다."
  exit 0
fi

echo "image.tag 교체: $CURRENT_TAG → $NEW_TAG"

# tag: 값만 교체 (첫 번째 매칭만)
sed -i "s/^\(\s*tag:\s*\)\".*\"/\1\"${NEW_TAG}\"/" "$VALUES_FILE"

# 교체가 실제로 됐는지 확인
UPDATED_TAG="$(grep -E '^\s+tag:' "$VALUES_FILE" | head -n1 | sed 's/.*tag:[[:space:]]*//' | tr -d '"')"
if [ "$UPDATED_TAG" != "$NEW_TAG" ]; then
  echo "오류: image.tag 교체에 실패했습니다. $VALUES_FILE 를 확인하세요."
  exit 1
fi

git config user.name "$GIT_USER_NAME"
git config user.email "$GIT_USER_EMAIL"

git add "$VALUES_FILE"
# [skip ci] 를 붙여 infra 저장소 CI 가 무한 루프에 빠지지 않도록 한다.
git commit -m "chore(${APP_SLUG}): stg image.tag → ${NEW_TAG} [skip ci]"
git push

echo "stg image.tag 를 '$NEW_TAG' 로 bump 하고 push 했습니다."
