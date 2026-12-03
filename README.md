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
