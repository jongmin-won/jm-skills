# jm-skills

CUBRID 개발 작업(이슈 수정, PR 리뷰, TC)에서 Claude Code 가 따를 규칙과 스킬 모음.
다른 세션, 다른 계정, 다른 서버에서 같은 방식으로 일하도록 git 으로 공유한다.
규칙과 스킬 본문은 토큰을 아끼려고 영어로 쓰고, 대화와 게시 문구는 한국어로 한다. 매 세션 읽히는 건 `rules/` 뿐이고, 스킬은 쓸 때만 읽힌다.

## 구성

| 경로 | 내용 |
|---|---|
| `CLAUDE.md` | 진입점. `rules/*` 를 import |
| `rules/01-workflow.md` | 이슈 진행 순서, Jira 버전 필드, MD 산출물 폴더 |
| `rules/02-safety.md` | CUBRID 프로세스, CTP pkill, 삭제, 커밋·게시 승인, 빌드 |
| `rules/03-review.md` | 엔진·TC PR 리뷰 절차, 코멘트·답글 형식, 반복 검증, CI 실패 분석 |
| `rules/04-writing.md` | 코드 주석, PR 본문, Jira, 보고, 작업 중 발견한 버그 처리 |
| `rules/05-code.md` | 헬퍼 작성, 최적화 fallback, 발동 로그 검증 |
| `rules/06-environment.md` | Jira REST, 저장소, 빌드 선행 조건, 다른 DBMS 비교 |
| `skills/cubrid-issue` | 이슈 10단계 진행 ("CBRD-xxxxx 진행하자") |
| `skills/cubrid-pr-review` | 남의 엔진 PR 설명·리뷰·재검증 ("PR #8xxx 리뷰해 줘") |
| `skills/cubrid-tc-review` | TC PR 리뷰: 이슈·TC 파악, 룰북, 케이스별 수정 전·후 실행과 중복 ("TC PR #4xxx 리뷰해 줘") |

## 스킬 사용법

### cubrid-issue (이슈 진행)

| 하고 싶은 것 | 이렇게 요청 |
|---|---|
| 새 이슈를 처음부터 | `/cubrid-issue CBRD-28xxx 진행하자` |
| 하다 끊긴 이슈 이어서 | `/cubrid-issue CBRD-28xxx 이어서` |
| 특정 단계만 | `/cubrid-issue CBRD-28xxx 5번 검증 해줘`, `Jira 초안만 써줘` |
| 코드·PR 반영 | diff 를 본 뒤 `반영` (커밋 + push + PR 제목·본문 갱신) |
| 새 PR 열기 | `PR 열어줘` (기본 draft) |

동작:
- 시작하면 Jira, 엔진 PR, TC PR, `MD/<이슈키>/issue/state.md` 를 보고 지금 상태를 2~3줄로 알려 준 뒤 어느 단계를 할지 묻는다.
- 한 번에 한 단계만 읽고 한다. 단계가 끝나면 "다음 N단계 할까요?" 라고 묻는다.
- 예외: 4단계(구현)가 끝나면 5단계(검증)는 묻지 않고 자동으로 돈다. 결함은 고치고 다시 검증하며, 끝나면 SQL 재현 중심으로 한 번 보고한다.
- 끊긴 작업은 처음부터 하지 않는다. `state.md`, 브랜치, 반쯤 채운 파일을 보고 "여기부터 이어서 할까요?" 라고 한 번 묻는다.
- 남의 PR 에 리뷰를 요청하면 이슈 진행 대신 리뷰로 할지 묻는다.
- Jira 와 스쿼시 머지는 초안만 만든다. 올리기와 머지는 사람이 한다.

| 단계 | 하는 일 | 사람이 할 일 |
|---|---|---|
| 1 조사 | 재현, 원인, 다른 DBMS, 최초 발생 버전 | 결과 확인 |
| 2 Jira | `2_jira.txt` 초안 | 읽고 고쳐서 등록 |
| 3 설계 | 선택지, 위험한 변경이면 검증 계획, `5_verify.md` | 설계 합의 |
| 4 구현 | 수정, 빌드, codestyle, `4_pr.md` | `반영` |
| 5 검증 | 자동 반복 검증, 최종 보고 | 보고 확인 후 `반영` |
| 6 TC | 기존 TC 중복 확인, 초안, 세 빌드 실행 | `반영` |
| 7 리뷰 요청 | Teams 문구 | Teams 에 올림 |
| 8 리뷰 반영 | 지적 판정, 수정, 답글 초안 | `반영`, 답글 승인 |
| 9 머지 | 리뷰어별 approve 확인, `9_squash.md` | 머지 |
| 10 마무리 | Fix Version, QA 코멘트 초안 | Jira 반영 |

산출물은 엔진 clone 의 `MD/<이슈키>/` 아래 `issue/`, `backport-<버전>/`, `tmp/{build,gh,run}/`(테스트 부산물) 로 나뉜다. 문서 이름 앞에 단계 번호를 붙여(`1_explain.md`, `4_comments.md` …) `ls` 순서가 읽는 순서이고, 가장 큰 번호가 최종본이다 (`.git/info/exclude` 에 `/MD/`). Jira 키 전에는 `MD/draft/<날짜>-<주제>/`. develop 에 머지되고 백포트가 남으면 `MD/patch/<이슈키>/` 로 옮기고, 계획 버전이 모두 Fix 에 들어가면 폴더를 지운다. 남의 PR 리뷰는 `MD/review/<이슈키>/` 아래 `engine-review/`, `tc-review/` 에 두고 PR 이 머지되거나 닫히면 지운다.

### cubrid-pr-review (남의 PR 리뷰)

| 하고 싶은 것 | 이렇게 요청 |
|---|---|
| 리뷰 시작 | `/cubrid-pr-review https://github.com/CUBRID/cubrid/pull/8xxx` |
| 작성자가 고친 뒤 다시 보기 | `PR #8xxx 재검증해 줘` |
| 초안 게시 | 초안을 하나씩 검토한 뒤 `올려줘` |

| 단계 | 하는 일 | 사람이 할 일 |
|---|---|---|
| 1 설명 | `1_explain.md`, 흐름이 복잡하면 그림 페이지(claude.ai 아티팩트 링크) | 읽고 질문, "시작" |
| 2 리뷰 | merge-base·head 순차 빌드, `2_verify.md`, 관점별 에이전트, 봇 판정, SQL 재현 | 없음 (자동) |
| 3 보고 | `3_report.md`, 지적을 하나씩 같이 검토, 살아남은 것만 `4_comments.md` | 유지·삭제 결정, `올려줘`, approve |

- 라벨: `[결함]` SQL 재현만, `[제안]`, `[질문]`, `[성능저하]` release 측정 표 필수.
- 초안 형식은 `skills/cubrid-pr-review/comment_format.md` 와 견본 `example_perf.md`.
- PR 이 머지되거나 닫히면 `MD/review/<이슈키>/` 폴더(안의 worktree `tmp/wt/` 포함)를 지운다.

### cubrid-tc-review (TC PR 리뷰)

`/cubrid-tc-review https://github.com/CUBRID/cubrid-testcases/pull/4xxx`

| 단계 | 하는 일 | 사람이 할 일 |
|---|---|---|
| 1 파악 | 이슈(기존 explain 재사용), TC 종류, 이전 TC 대비 변경, 새 TC/answer 갱신 판별 | 확인 |
| 2 룰북 | base 브랜치 룰북 항목별 대조 | 확인 |
| 3 케이스 | 수정 전·후 엔진에서 실행(csql → CTP), 결함 재현/대조/경로 밖, 기존 TC 중복 | 확인 |
| 4 보고 | 지적을 하나씩 같이 검토, 살아남은 것만 `4_comments.md` | `올려줘`, approve |

- 본인 TC PR 이면 `cubrid-issue` 6단계로 간다. 공통 검사는 `skills/cubrid-tc-review/checks.md` 하나.

### 그 밖의 일

CI 실패 분석은 스킬 없이 링크와 함께 요청하면 `rules/` 를 따라 처리한다.
- `<CI 링크> 왜 실패야? 내 회귀야? 머지하려면 뭐 해야 돼?`

## 설치 (서버마다 한 번)

```bash
git clone https://github.com/jongmin-won/jm-skills ~/github/jm-skills
~/github/jm-skills/install.sh
```

`install.sh` 가 하는 일:
- `~/.claude/CLAUDE.md` 에 `@<kit>/CLAUDE.md` 한 줄을 넣는다 (이미 있으면 그대로).
- `skills/<이름>/` 을 `~/.claude/skills/<이름>` 으로 링크한다.

## 갱신

```bash
cd ~/github/jm-skills && git pull && ./install.sh
```

규칙을 고칠 때는 이 저장소에서 고치고 commit, push 한다. 세션별 자동 메모리(`~/.claude/projects/*/memory/`)에 쌓인 것 중 다른 곳에서도 필요한 규칙은 여기로 옮긴다.

## 넣지 않는 것

- 이슈별 진행 상태 (PR 번호, 커밋, 남은 일): 세션 메모리와 `MD/<이슈>/` 에 둔다.
- 개인 정보, 비밀번호, 토큰, DB 접속 정보: 이 저장소에 넣지 않는다. 서버별 Claude 로컬 메모리에 두거나 그때마다 사용자에게 받는다.
