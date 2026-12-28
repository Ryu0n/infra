#!/bin/bash
# 파일 안의 ${변수} 를 환경변수 값으로 치환한다.
# helm values 와 kubectl 매니페스트는 환경변수 문법을 지원하지 않으므로, 적용하기 전에 이 스크립트를 거친다.
#
# 사용법: ./render.sh <파일>              치환한 내용을 stdout 으로 낸다
#         ./render.sh <폴더> <출력 폴더>  폴더를 복사한 뒤 그 안의 파일을 치환한다 (차트 전체를 치환할 때)
#   예) ./render.sh kubectl/storageclasses/efs.yaml | kubectl apply -f -
#       ./render.sh helm/vault/custom-values.yaml | helm upgrade --install vault helm/vault -f -
#       ./render.sh helm/station-msa-api /tmp/station-msa-api   # 이 차트는 images/ 아래 파일도 직접 읽는다
#
# - 값은 같은 폴더의 .env 에서 읽는다. (.env.example 을 복사해 만든다) .env 가 없으면 셸의 환경변수를 쓴다.
# - .env.example 에 선언된 변수만 치환한다. 그 밖의 $ 표현(차트 주석의 $ARGOCD_APP_NAME 등)은 그대로 둔다.
# - 파일이 쓰는 변수 중 값이 빈 것이 있으면 치환하지 않고 실패한다.
# - 폴더를 치환할 때 charts/ 아래(외부에서 가져온 하위 차트)는 건드리지 않는다.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

if [ "$#" -lt 1 ] || [ "$#" -gt 2 ]; then
  echo "사용법: $(basename "$0") <파일> | <폴더> <출력 폴더>" >&2
  exit 2
fi
source_path="$1"
output_dir="${2:-}"

if [ -f "$ROOT/.env" ]; then
  set -a
  # shellcheck source=.env.example
  source "$ROOT/.env"
  set +a
fi

# .env.example 에 선언된 변수 이름과, envsubst 에 넘길 치환 대상 목록
names="$(sed -n 's/^\([A-Za-z_][A-Za-z0-9_]*\)=.*/\1/p' "$ROOT/.env.example")"
# shellcheck disable=SC2016,SC2086  # ${이름} 을 글자 그대로 만들어야 하고, 이름 목록은 단어로 나뉘어야 한다
allowed="$(printf '${%s} ' $names)"

# 파일 하나를 치환해 stdout 으로 낸다.
render_file() {
  local name missing=""
  for name in $names; do
    if grep -qF "\${$name}" "$1" && [ -z "${!name:-}" ]; then
      missing="$missing $name"
    fi
  done
  if [ -n "$missing" ]; then
    echo "$1: 값이 비어 있는 변수:$missing (.env 를 확인하세요)" >&2
    return 1
  fi
  envsubst "$allowed" < "$1"
}

if [ -f "$source_path" ]; then
  if [ -n "$output_dir" ]; then
    echo "파일을 치환할 때는 출력 폴더를 받지 않습니다. 결과는 stdout 으로 나옵니다." >&2
    exit 2
  fi
  render_file "$source_path"
elif [ -d "$source_path" ]; then
  if [ -z "$output_dir" ]; then
    echo "폴더를 치환하려면 출력 폴더를 지정하세요." >&2
    exit 2
  fi
  if [ -e "$output_dir" ]; then
    echo "출력 폴더가 이미 있습니다: $output_dir" >&2
    exit 1
  fi
  cp -R "$source_path" "$output_dir"
  # ${...} 가 들어 있는 텍스트 파일만 원본에서 읽어 복사본에 덮어쓴다.
  # 하나라도 실패하면 반쯤 치환된 폴더가 쓰이지 않도록 출력 폴더를 지운다.
  if ! (cd "$source_path" && grep -rlI --exclude-dir=charts -e '\${' . || true) | while IFS= read -r file; do
    render_file "$source_path/$file" > "$output_dir/$file" || exit 1
  done; then
    rm -rf "$output_dir"
    exit 1
  fi
  echo "$output_dir"
else
  echo "파일이나 폴더를 찾을 수 없습니다: $source_path" >&2
  exit 2
fi
