#!/bin/bash
# Ubuntu / WSL 용 Oh My Zsh 셋업. workstation/bash/setup-ohmyzsh.sh 의 GNU sed 버전이다.
#
# macOS 버전과 다른 점
#   - sed -i 를 GNU 문법으로 쓴다. (BSD 의 `sed -i ''` 는 GNU sed 에서 치환식을 파일명으로 읽어 실패한다)
#   - zsh, git, curl 이 없으면 apt 로 설치한다. (Ubuntu 는 zsh 가 기본 설치가 아니다)
#
# 이미 된 항목은 건너뛰므로 다시 실행해도 안전하다.
# 셋업할 계정으로 실행한다. (sudo 를 붙이지 않는다. 패키지를 설치할 때만 스크립트가 sudo 를 쓴다)
#
# 사용법: ./setup-ohmyzsh.sh
#   홈랩 노드에는 k3s 클러스터 구성의 마지막 단계가 접속 계정으로 실행해 준다.
#   (k3s/bash/setup-k3s-cluster.sh 의 [8/8], k3s/ansible 의 ohmyzsh role)
#
# 결과(stdout 마지막 줄): OHMYZSH=<changed | unchanged>
set -e

RESULT=unchanged # 하나라도 설치하거나 고치면 changed

echo "=== 필수 패키지 확인 ==="

MISSING=()
for cmd in zsh git curl; do
  if ! command -v "$cmd" > /dev/null 2>&1; then
    MISSING+=("$cmd")
  fi
done

if [ "${#MISSING[@]}" -eq 0 ]; then
  echo "zsh, git, curl이 이미 설치되어 있습니다. 건너뜁니다."
else
  echo "${MISSING[*]} 패키지를 설치합니다..."
  sudo apt-get update
  # 터미널 없이(SSH, Ansible) 실행될 때 패키지 설정 화면에서 멈추지 않게 한다.
  sudo env DEBIAN_FRONTEND=noninteractive apt-get install -y "${MISSING[@]}"
  RESULT=changed
fi

echo "=== Oh My Zsh 설치 ==="

# Oh My Zsh 설치 (이미 설치되어 있으면 건너뜀)
if [ -d "$HOME/.oh-my-zsh" ]; then
  echo "Oh My Zsh가 이미 설치되어 있습니다. 건너뜁니다."
else
  echo "Oh My Zsh를 설치합니다..."
  sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  RESULT=changed
fi

ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

echo "=== 플러그인 설치 ==="

# zsh-syntax-highlighting (하이라이팅)
if [ -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
  echo "zsh-syntax-highlighting이 이미 설치되어 있습니다. 건너뜁니다."
else
  echo "zsh-syntax-highlighting을 설치합니다..."
  git clone https://github.com/zsh-users/zsh-syntax-highlighting.git "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
  RESULT=changed
fi

# zsh-autosuggestions (자동 완성)
if [ -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
  echo "zsh-autosuggestions이 이미 설치되어 있습니다. 건너뜁니다."
else
  echo "zsh-autosuggestions을 설치합니다..."
  git clone https://github.com/zsh-users/zsh-autosuggestions.git "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
  RESULT=changed
fi

# kube-ps1 (쿠버네티스 프롬프트)
# kubectl 플러그인은 Oh My Zsh 내장이므로 별도 설치 불필요
if [ -d "$ZSH_CUSTOM/plugins/kube-ps1" ]; then
  echo "kube-ps1이 이미 설치되어 있습니다. 건너뜁니다."
else
  echo "kube-ps1을 설치합니다..."
  git clone https://github.com/jonmosco/kube-ps1.git "$ZSH_CUSTOM/plugins/kube-ps1"
  RESULT=changed
fi

echo "=== agnoster 테마 및 프롬프트 커스터마이징 ==="

ZSHRC="$HOME/.zshrc"

if [ ! -f "$ZSHRC" ]; then
  echo ".zshrc 파일이 존재하지 않습니다."
  exit 1
fi

# .zshrc 를 제자리에서 고친다.
# --follow-symlinks: .zshrc 가 dotfiles 저장소를 가리키는 심볼릭 링크여도 링크를 끊지 않고 원본을 고친다.
sed_inplace() {
  sed -i --follow-symlinks "$1" "$ZSHRC"
}

# .zshrc에서 테마를 agnoster로 변경
if ! grep -q '^ZSH_THEME=' "$ZSHRC"; then
  echo 'ZSH_THEME="agnoster"' >> "$ZSHRC"
  echo "테마 설정을 .zshrc에 추가했습니다."
  RESULT=changed
elif grep '^ZSH_THEME=' "$ZSHRC" | grep -qvx 'ZSH_THEME="agnoster"'; then
  sed_inplace 's/^ZSH_THEME=.*/ZSH_THEME="agnoster"/'
  echo "테마를 agnoster로 변경했습니다."
  RESULT=changed
else
  echo "테마가 이미 agnoster입니다. 건너뜁니다."
fi

# prompt_context 커스터마이징 (랜덤 이모지 프롬프트)
PROMPT_CUSTOM='
# Custom prompt_context (agnoster 테마 커스터마이징)
prompt_context() {
  if [[ "$USER" != "$DEFAULT_USER" || -n "$SSH_CLIENT" ]]; then
    prompt_segment black default "%(!.%{%F{yellow}%}.)$USER"
  fi
}

prompt_context() {
  # Custom (Random emoji)
  emojis=("⚡️" "🔥" "🐭" "🐳" "🌸" "🦁" "🍳" "🦄" "🌈" "🍻" "🍭" "💡" "🎉" "🍖" "🧁" "🌙")
  RAND_EMOJI_N=$(( $RANDOM % ${#emojis[@]} + 1))
  prompt_segment black default "shawn ${emojis[$RAND_EMOJI_N]} "
}'

if grep -q "# Custom prompt_context" "$ZSHRC"; then
  echo "prompt_context 커스터마이징이 이미 적용되어 있습니다."
else
  echo "$PROMPT_CUSTOM" >> "$ZSHRC"
  echo "prompt_context 커스터마이징을 .zshrc에 추가했습니다."
  RESULT=changed
fi

echo "=== .zshrc 플러그인 설정 ==="

# plugins=(...) 라인에 플러그인 추가
if grep -q "^plugins=" "$ZSHRC"; then
  # 이미 플러그인이 포함되어 있는지 확인 후 교체
  current_plugins=$(grep "^plugins=" "$ZSHRC")
  ALL_PRESENT=true
  for p in zsh-syntax-highlighting zsh-autosuggestions kubectl kube-ps1; do
    if ! echo "$current_plugins" | grep -q "$p"; then
      ALL_PRESENT=false
      break
    fi
  done
  if [ "$ALL_PRESENT" = true ]; then
    echo "플러그인이 이미 .zshrc에 설정되어 있습니다."
  else
    sed_inplace 's/^plugins=(.*)$/plugins=(git zsh-syntax-highlighting zsh-autosuggestions kubectl kube-ps1)/'
    echo "플러그인을 .zshrc에 업데이트했습니다."
    RESULT=changed
  fi
else
  echo 'plugins=(git zsh-syntax-highlighting zsh-autosuggestions kubectl kube-ps1)' >> "$ZSHRC"
  echo "plugins 라인을 .zshrc에 새로 추가했습니다."
  RESULT=changed
fi

echo ""
if [ "$RESULT" = changed ]; then
  echo "=== 설치 완료 ==="
  echo "터미널을 재시작하거나 'source ~/.zshrc'를 실행하세요."
else
  echo "=== 변경 없음 (이미 모두 설치·설정되어 있습니다) ==="
fi

# Ubuntu 의 기본 로그인 셸은 bash 다. zsh 가 아니면 바꾸는 방법만 안내한다. (직접 바꾸지는 않는다)
LOGIN_SHELL="$(getent passwd "$(id -un)" | cut -d: -f7)"
if [ "${LOGIN_SHELL##*/}" != "zsh" ]; then
  echo "기본 셸이 zsh가 아닙니다. 바꾸려면: chsh -s \"\$(command -v zsh)\""
fi

# 호출한 쪽(Ansible 등)이 변경 여부를 알 수 있게 마지막 줄에 결과를 낸다.
echo "OHMYZSH=$RESULT"
