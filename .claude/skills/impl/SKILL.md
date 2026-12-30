---
name: impl
description: 승인된 (status active) 스펙을 입력으로 받아 리포지토리에 파일을 작성한다. implementer sub-agent 가 자기 컨텍스트에서 실제 편집을 수행하고, 이 스킬은 gap 처리와 결과 리포트를 담당. 스펙이 draft 면 거부. 자연어 요청보다 "docs/specs/...md 구현해줘" 같은 명시적 호출에 쓴다.
---

# /impl — 구현 게이트

승인된 스펙 하나(또는 여럿)를 `implementer` sub-agent 에게 넘겨 리포지토리에 파일을 작성/수정한다. 이 스킬은 orchestrator — gap 을 사용자에게 돌리고 스펙에 amendment 로 기록 후 implementer 를 재시작한다.

## 워크플로우

1. **입력 확인.** 사용자가 스펙 경로를 전달했는지 확인. 없거나 모호하면 AskUserQuestion 으로 묻는다 — `ls docs/specs/*.md` 결과를 보여주고 선택하게. 여러 개도 허용.

2. **스펙 상태 확인.** 각 스펙 파일의 frontmatter 를 Read 로 읽어 `status:` 를 확인.
   - `active` 가 아니면 중단. 사용자에게 "스펙이 <상태> 상태입니다. `/spec` 으로 승인부터 하거나 다른 스펙을 지정하세요" 라고 보고.
   - 여럿일 때 하나라도 active 아니면 전체 중단.

3. **`implementer` 시작** (Agent 툴, foreground). 스펙 경로(들)를 명시적으로 전달. 다른 입력은 넣지 마라 — implementer 는 신선하게 시작해 스펙만 보고 작업.

   결과:
   - 변경된 파일 목록
   - AC 매핑
   - 남은 gap (또는 "none")

4. **gap 처리.** gap 이 있으면 **진행하지 마라.**
   - gap 을 정렬. 사용자의 것(결과·저장·비용을 바꾸는 선택)과 기술적 default 로 해결될 것(threshold, 로그, 알고리즘 등)을 분리.
   - 사용자의 것은 AskUserQuestion 으로 묻는다. implementer 의 원문 대신 사용자가 보는 관점에서 — 케이스, 각 선택이 줄 결과, 당신의 추천.
   - 사용자 답변을 받으면 스펙에 `## Amendments` 섹션을 (없으면) 추가하고 `A-n` 번호로 기록:
     ```
     ## Amendments

     **A-1 (YYYY-MM-DD).** <사용자 결정 요약>.
     - 영향: <어떤 AC/edge case 가 바뀌는지>
     - 결정 사유: <사용자 답변 그대로>
     ```
   - 기술적 default 로 해결될 것은 당신이 결정하고 같은 `## Amendments` 에 기록 (`A-n (default)`).
   - 그러고 나서 `implementer` 를 다시 시작. 스펙 경로 + "amendments 가 추가되었습니다" 만 전달. implementer 는 재진입해 amendment 를 읽는다.

5. **완료 리포트.** gap 이 모두 해소되고 구현이 끝나면 사용자에게:
   ```
   ✓ <스펙 slug> 구현 완료

   - 스펙: docs/specs/<...>
   - 변경 파일: N 개
     - <파일 경로 목록>
   - AC 커버리지: X / Y
   - Amendments 추가: N 개 (있으면)

   다음 단계: /dry-run 으로 정적 검증을 돌릴 수 있습니다.
   ```

## 규칙

- **승인된 스펙만.** `active` 가 아니면 거부.
- **gap 은 절대 묵과하지 마라.** implementer 가 "none" 반환할 때까지 반복.
- **Amendment 기록은 orchestrator (당신) 의 일.** implementer 가 스펙을 편집하지 않는다.
- **이 대화에서 파일을 편집하지 마라.** 편집은 implementer 가. 당신의 유일한 편집은 스펙의 `## Amendments` 섹션.
- **구현이 끝나면 멈춘다.** 자동으로 `/dry-run` 을 호출하지 않는다. 사용자가 다음 단계를 트리거.
- **사용자와는 한국어로.**
