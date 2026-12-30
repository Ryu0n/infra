---
name: dry-run
description: 현재 working tree 의 변경 사항을 정적 검증 도구로 검증한다. shell·YAML·Kubernetes manifest·Helm chart·Ansible playbook 을 각각 맞는 linter·dry-run 도구로 돌리고 결과를 한 번에 리포트. 커밋 전 체크, /impl 이후 확인, 또는 손으로 수정한 매니페스트 검증에 쓴다. 파일을 수정하지는 않는다.
---

# /dry-run — 검증 게이트

working tree 의 변경을 정적 검증 도구들로 돌려본다. `dry-runner` sub-agent 가 자기 컨텍스트에서 실제 검증을 수행하고 이 스킬은 결과를 사용자에게 전달한다.

## 워크플로우

1. **입력 확인.** 사용자가 범위를 명시했는지 확인:
   - 지정 없음 → 변경된 파일 전체
   - 특정 경로 (예: `cluster/apps/`) → 그 경로 아래만
   - 특정 카테고리 (예: `--only k8s`, `--only shell`) → 해당 카테고리만

2. **`dry-runner` 시작** (Agent 툴, foreground). 범위를 명시적으로 전달.

   dry-runner 는:
   - `git status` 로 변경 파일 수집 + 분류
   - 각 카테고리별로 적절한 도구 실행
   - 수정하지 않음 (Write/Edit 권한 없음)
   - 결과를 리포트로 반환

3. **결과 사용자에게 전달.** dry-runner 의 리포트를 거의 그대로 사용자에게 보여준다. 단:
   - 리포트 맨 앞에 "검증 결과를 요약합니다" 같은 짧은 한 줄 추가
   - 리포트 끝의 "dry-run 통과 ≠ 안전 보증" 문구는 반드시 유지
   - 실패가 있으면 다음 단계를 안내: "실패 항목을 수정하려면 implementer 에게 다시 넘기거나(`/impl <스펙>`) 직접 편집 후 다시 `/dry-run` 을 돌리세요"

4. **스킵된 검사 안내.** dry-runner 가 "도구가 없어서 스킵" 이라 보고한 게 있으면:
   - 도구 설치 방법을 한 줄씩 안내 (예: `brew install shellcheck`, `brew install yamllint`, `brew install kubeconform`, `brew install helm`, `brew install ansible`)
   - 설치는 자동으로 하지 않는다 — 사용자에게 안내만.

5. **중단.** 사용자가 결과를 보고 다음을 결정.

## 규칙

- **수정하지 않는다.** dry-runner 도 orchestrator 도. 발견한 문제는 리포트만.
- **네트워크는 cluster 접근 외에 쓰지 않는다.** 이미지 pull, DNS 쿼리 등은 하지 않는다.
- **도구 부재는 실패가 아니다.** 스킵으로 처리하고 리포트에 명시.
- **서버 dry-run 실패는 조건부 허용.** cluster 접근 불가 시 스킵, 전체 성공 처리.
- **자동으로 다른 스킬을 호출하지 않는다.** `/impl` 호출은 사용자가.
- **사용자와는 한국어로.**
