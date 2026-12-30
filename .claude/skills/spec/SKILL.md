---
name: spec
description: 인프라 변경 요청을 자연어로 받아 docs/specs/YYYY-MM-DD-<slug>.md 에 ADR 스타일 스펙으로 고정한다. "성급한 설계" 게이트 — 승인된 스펙 없이는 /impl 이 거부. 자연어 요청 예시 "CI/CD 파이프라인 만들어줘", "ArgoCD 부트스트랩", "Cloudflare 터널 설정". 단순 bugfix 나 1줄 수정에는 쓰지 않는다 (직접 편집).
---

# /spec — 스펙 게이트

자연어 요청을 `docs/specs/YYYY-MM-DD-<slug>.md` 에 ADR 스타일 스펙으로 고정한다. 탐색과 작성은 **`spec-writer` sub-agent** 가 자기 컨텍스트에서 돌리고, 이 스킬은 orchestrator 쪽 — 사용자에게 질문을 전달하고 승인을 기록한다.

스펙은 **draft** (`status: draft`) 로 쓰이고 사용자가 승인해 **active** 로 동결된다.

스펙은 `## For the reviewer` 로 시작한다 — 사용자가 보는 것, 지금과 이후, 왜, 그리고 사용자만 답할 수 있는 질문들. 그 부분이 사용자가 승인 대상으로 읽는 부분이며, 두 가지가 그걸 사용자가 보기 전에 검사한다: `check-doc.sh` (형식·크기), 그리고 사용자 자신 (`## For the reviewer` 를 직접 읽음).

## 워크플로우

1. **`spec-writer` 시작** (Agent 툴, foreground, phase 1). 사용자의 요청을 원문 그대로 전달. 요청이 가리키는 게 있으면 (이전 메시지, 문서, 화면) 그 위치와 사용자가 그것에 대해 한 말을 더한다. 당신(orchestrator)이 코드를 읽어 아는 것은 **당신 것으로 표시** — spec-writer 가 확인할 재료지 요청의 일부가 아니다.

   결과: `docs/specs/<date>-<slug>.md` 의 draft 경로, `check-doc.sh` 한 줄 결과, 열린 질문 개수, 확인 못 한 것들.

   만약 "요청이 하나의 `<area>-<change>` slug 로 맞지 않는다" 고 보고하면 — 요청이 두 스펙이라는 뜻 — 사용자에게 쪼개 달라고 요청하고 처음부터 다시.

2. **draft 체크:** `bash .claude/skills/spec/check-doc.sh spec <draft path>`. 발견사항이 나오면 사용자에게 보여주지 말고, 발견사항을 가지고 `spec-writer` 를 다시 시작 (rewording).

3. **draft 를 사용자에게 보여준다.** `bash .claude/skills/spec/check-doc.sh show <draft path>` 가 `## For the reviewer` 를 출력. 그 텍스트를 **그대로** 사용자에게 보여줘라 — 앞에 당신의 요약을 붙이지 말고 draft 경로와 함께. 그다음 spec-writer 가 "확인 못 한 것" 으로 반환한 걸 한두 문장씩 — 사용자가 얻는 것이 달라지는 지점이면.

4. **질문을 묻는다** (AskUserQuestion 으로, 한 호출에 모두). draft 는 최대 4개. 각 질문은 draft 에 쓰인 대로 — 그 문장, 선택지, 추천. 추천이 맨 앞.
   - 자기 결정을 해주지 말고, 질문을 빠뜨리지 마라.
   - 사용자가 "너가 결정해" 하면 draft 의 추천을 (default) 로 표시해 넘긴다.
   - 사용자가 질문을 이해 못 하면 **다시 말하거나 프로그램 내부를 설명하지 말고**, 사용자가 보는 것 — 케이스, 지금 받는 것, 각 선택지가 줄 것 — 에서부터 다시 말한다. 그렇게도 말할 수 없으면 사용자의 질문이 아니었다는 뜻 — spec-writer 에게 default 로 넘긴다.

   질문이 없는 draft 는 7번으로 바로.

5. **`spec-writer` 를 phase 2 로 다시 시작** (foreground). draft 경로와 질문 id 별 답변을 전달. 신선하게 시작하니 당신이 전달하는 것만 안다.

   결과: 완성된 스펙 경로와 `check-doc.sh` 한 줄 결과. 남은 질문이 반환되면 4번으로.

6. **승인.** 스펙 경로를 보여주고, 답변이 바꾼 게 있으면 `## For the reviewer` 를 다시, 그리고 acceptance criteria 와 edge cases 를 (`bash .claude/skills/spec/check-doc.sh show <spec path> "Acceptance criteria"`, 같은 걸로 `"Edge cases"`) 그대로. `(default)` 가 무슨 뜻인지 한 번 설명: 아무도 명시 안 한 결과를 spec-writer 가 채운 것, 사용자가 바꿀 수 있음. 그리고 AskUserQuestion:

   질문: "이 스펙을 승인하시겠습니까?"
   선택지:
   - **Approve** → 스펙의 `status: draft` 를 `status: active` 로 (Edit 툴 사용). `docs/specs/INDEX.md` 에서 해당 줄의 ` (draft)` 제거. 스펙이 동결됨.
   - **Request changes** → 무엇을 바꿀지 묻고, draft 경로와 변경 요청으로 `spec-writer` 를 phase 2 로 다시 시작, 이 단계로 돌아옴.
   - **Cancel** → 스펙의 `status:` 를 `abandoned` 로, INDEX 줄의 ` (draft)` 를 ` (abandoned)` 로. phase 2 가 이전 스펙을 superseded 로 표시했다면 그 스펙의 `status:` 를 다시 `active` 로 복구.

7. **중단.** 사용자에게 스펙 경로와 상태를 넘긴다. 설계와 구현은 이 스킬의 일이 아니다.

## 규칙

- **질문하기 전에 보여라.** 모든 질문은 사용자가 방금 본 텍스트에 관한 것이다 — `## For the reviewer` 를 draft 에 있는 대로. 질문 id 나 코드의 이름을 사용자에게 보여주지 않은 상태로 쓰지 마라.
- **이 대화에서 스펙을 검색하거나 쓰지 마라.** 그건 `spec-writer` 의 일. 당신의 유일한 편집은 6단계의 승인 기록: 스펙의 status 줄과 INDEX 줄.
- **사용자가 결정할 것만 묻는다.** 사용자에게 보이는 것, 저장되는 것, 비용을 바꾸는 선택만.
- **Sub-agent 는 foreground 로 실행하고 결과를 기다린다.** background 는 추가 왕복이 든다.
- **승인될 때까지 draft.** `active` 스펙은 동결 — 본문은 건드리지 않고 `status:` 와 `superseded_by:` 만 바뀐다.
- **설계도 코드도 없다.** 이 스킬은 스펙을 만든다. 끝.
- **사용자와는 한국어로.**

정확한 스펙 포맷은 이 스킬 디렉터리의 `template.md`. `spec-writer` 가 읽는다. `check-doc.sh` 는 기계가 체크할 수 있는 것을 검증한다.
