#!/usr/bin/env bash
# check-doc.sh — specs 의 형식과 크기를 기계적으로 검증한다.
#
#   check-doc.sh spec <file>              스펙 전체 검증
#   check-doc.sh show <file> [section]    특정 섹션만 출력 (기본: "For the reviewer")
#
# 종료 코드 0 (성공) + 한 줄 요약, 또는 1 + 발견사항 1줄씩 (file:line: msg).
# 사용법 오류는 2.
#
# 검사 항목:
#   - 필수 섹션(이름·순서)이 있는가
#   - 전체 길이가 SPEC_MAX_LINES 이하인가
#   - frontmatter 가 유효한가 (status, slug, created 존재, status 값이 허용 목록)
#   - slug 형식: <area>-<change> kebab-case
#   - acceptance criteria 가 하나 이상 있고 AC-n 형식인가
#   - 열린 질문이 있으면 Questions 블록 포맷이 맞는가
#
# macOS /bin/bash 3.2 호환.

set -u

SPEC_MAX_LINES=150
QUESTIONS_MAX=4
CRITERIA_MAX=12
CRITERIA_MIN=1

SPEC_SECTIONS="For the reviewer|Non-goals|Acceptance criteria|Edge cases|Alternatives considered|Risks"

usage() {
  sed -n '2,8p' "$0" | sed 's/^# \{0,1\}//' >&2
  exit 2
}

KIND="${1:-}"
FILE="${2:-}"
[[ -n "$KIND" && -n "$FILE" ]] || usage
[[ -f "$FILE" ]] || { echo "check-doc: no such file: $FILE" >&2; exit 2; }

if [[ "$KIND" == "show" ]]; then
  awk -v want="${3:-For the reviewer}" '
    /^[ \t]*(```|~~~)/ { fence = !fence }
    !fence && /^## / {
      name = substr($0, 4); sub(/[ \t\r]+$/, "", name)
      inside = (name == want)
      if (inside) found = 1
    }
    inside { print }
    END { if (!found) { printf "check-doc: no \"## %s\" section\n", want > "/dev/stderr"; exit 1 } }
  ' "$FILE"
  exit $?
fi

[[ "$KIND" == "spec" ]] || usage

WORK="$(mktemp -d "${TMPDIR:-/tmp}/check-doc.XXXXXX")" || exit 2
trap 'rm -rf "$WORK"' EXIT
FINDINGS="$WORK/findings.txt"
: > "$FINDINGS"

add() { printf '%s\t%s\n' "$1" "$2" >> "$FINDINGS"; }

# --- Frontmatter ---
# 파일이 --- 로 시작하고 두 번째 --- 까지가 frontmatter.
frontmatter_end=0
if [[ "$(head -n 1 "$FILE")" == "---" ]]; then
  frontmatter_end=$(awk 'NR>1 && /^---[ \t\r]*$/ { print NR; exit }' "$FILE")
fi
if [[ "$frontmatter_end" -eq 0 ]]; then
  add 1 "frontmatter 가 없다: 파일 상단에 --- ... --- 로 status, slug, created 를 두어야 한다"
else
  fm_body="$(sed -n "2,$((frontmatter_end-1))p" "$FILE")"
  status_value="$(printf '%s\n' "$fm_body" | awk -F ': *' '$1 == "status" { print $2; exit }')"
  slug_value="$(printf '%s\n' "$fm_body" | awk -F ': *' '$1 == "slug" { print $2; exit }')"
  created_value="$(printf '%s\n' "$fm_body" | awk -F ': *' '$1 == "created" { print $2; exit }')"

  case "$status_value" in
    draft|active|superseded|abandoned) ;;
    "") add 1 "frontmatter 에 status 가 없다" ;;
    *) add 1 "status 값이 유효하지 않다: '$status_value' (draft|active|superseded|abandoned 중 하나)" ;;
  esac

  if [[ -z "$slug_value" ]]; then
    add 1 "frontmatter 에 slug 가 없다"
  elif ! printf '%s' "$slug_value" | grep -qE '^[a-z][a-z0-9]*(-[a-z0-9]+)+$'; then
    add 1 "slug 형식이 올바르지 않다: '$slug_value' — <area>-<change> kebab-case 여야 한다 (예: cicd-pipeline)"
  fi

  if [[ -z "$created_value" ]]; then
    add 1 "frontmatter 에 created 가 없다"
  elif ! printf '%s' "$created_value" | grep -qE '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'; then
    add 1 "created 형식이 올바르지 않다: '$created_value' — YYYY-MM-DD"
  fi
fi

# --- 섹션 ---
awk -v sections="$SPEC_SECTIONS" '
  function trim(s) { sub(/^[ \t]+/, "", s); sub(/[ \t\r]+$/, "", s); return s }
  BEGIN { nsec = split(sections, SEC, "|"); for (i=1; i<=nsec; i++) POS[SEC[i]] = i }
  /^[ \t]*(```|~~~)/ { fence = !fence; next }
  fence { next }
  /^## / {
    s = trim(substr($0, 4))
    if (s in POS) {
      if (POS[s] < last) printf "F\t%d\tsection \"%s\" 의 순서가 맞지 않다\n", NR, s
      last = POS[s]; SEEN[s] = NR
    }
  }
  /^[ \t]*[-*][ \t]+\*\*AC-[0-9]+/ { crit++; if (!crit_line) crit_line = NR }
  /^\*\*Q[0-9]+\./ {
    nq++
    qline = NR
    if ($0 ~ /\*\*[ \t\r]*$/) qopen++
    options = 0
  }
  qline && /^[ \t]*[-*][ \t]+\([a-z]\)/ { options++ }
  END {
    for (i=1; i<=nsec; i++) if (!(SEC[i] in SEEN)) printf "F\t1\tsection \"%s\" 가 없다\n", SEC[i]
    printf "M\ttotal\t%d\n", NR
    printf "M\tcrit\t%d\n", crit
    printf "M\tcrit_line\t%d\n", crit_line
    printf "M\tnq\t%d\n", nq
    printf "M\tqopen\t%d\n", qopen
  }
' "$FILE" > "$WORK/out.txt" || { echo "check-doc: awk failed on $FILE" >&2; exit 2; }

total=0; crit=0; crit_line=1; nq=0; qopen=0
while IFS=$'\t' read -r tag a b; do
  case "$tag" in
    F) printf '%s\t%s\n' "$a" "$b" >> "$FINDINGS" ;;
    M)
      case "$a" in
        total) total="$b" ;;
        crit) crit="$b" ;;
        crit_line) [[ "$b" != "0" ]] && crit_line="$b" ;;
        nq) nq="$b" ;;
        qopen) qopen="$b" ;;
      esac
      ;;
  esac
done < "$WORK/out.txt"

# --- 크기·개수 ---
[[ "$total" -gt "$SPEC_MAX_LINES" ]] \
  && add 1 "파일이 $total 줄이다. 한도는 $SPEC_MAX_LINES — 두 스펙으로 쪼개거나 '어떻게' 를 덜어낸다"
[[ "$crit" -lt "$CRITERIA_MIN" ]] \
  && add "$crit_line" "acceptance criterion 이 없다: - **AC-n** 형식 리스트 항목이 최소 1개 필요"
[[ "$crit" -gt "$CRITERIA_MAX" ]] \
  && add "$crit_line" "criterion 이 $crit 개다. 한도는 $CRITERIA_MAX — 결과(무엇을 얻는지)만 남기고 방법은 뺀다"
[[ "$qopen" -gt "$QUESTIONS_MAX" ]] \
  && add 1 "열린 질문이 $qopen 개다. 한도는 $QUESTIONS_MAX — 사용자가 결정해야 하는 것만 묻고 나머지는 결정한다"

# --- 결과 ---
if [[ -s "$FINDINGS" ]]; then
  sort -t "$(printf '\t')" -k1,1n "$FINDINGS" | while IFS=$'\t' read -r line message; do
    printf '%s:%s: %s\n' "$FILE" "$line" "$message"
  done
  count="$(wc -l < "$FINDINGS" | tr -d ' ')"
  echo "check-doc: $count 개의 발견사항이 있다 in $FILE" >&2
  exit 1
fi

echo "OK spec $FILE — $total 줄 (한도 $SPEC_MAX_LINES); criterion $crit 개; 열린 질문 $qopen 개"
exit 0
