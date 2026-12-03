# 이슈 진행 순서

| # | 단계 | 하는 일 | 산출물 (`MD/<이슈키>/`) |
|---|---|---|---|
| 1 | 조사 | 재현, 원인, 다른 DBMS 동작 비교, 최초 발생 버전 추적 | 메모 |
| 2 | Jira 등록 | 본문, 버전 필드 | `jira.txt` |
| 3 | 설계 | 수정 방향, 선택지, 리스크. 사용자와 합의 | |
| 4 | 구현, PR | 수정, 커밋, 엔진 PR | `pr.md` |
| 5 | 로컬 검증 | release, debug 빌드, 재현 케이스, 회귀 | |
| 6 | TC | 필요하면 추가 (`tc/pr-<엔진PR>` 브랜치) | `tests/` |
| 7 | 리뷰 요청 | Teams | |
| 8 | 리뷰 반영 | 고칠 것 수정, 답글 | |
| 9 | 머지 | TC PR 먼저, 그다음 엔진 PR | `squash.md` |
| 10 | 마무리 | Jira 상태 변경, Fix Version/s 등록, QA 팀에 코멘트 (dev 머지, 추가한 TC) | |

## Jira 버전 필드

| 필드 | 값 | 시점 |
|---|---|---|
| Affects Version/s | 결함이 처음 생긴 버전. 각 릴리즈 라인의 최신 설치본에서 재현해 찾는다. 릴리즈 최소 버전보다 낮으면 최소 버전 (최소 버전은 미정, 그때 사용자에게 묻는다) | 등록 |
| Planned Version(s) (`customfield_210441`) | 고칠 계획인 버전들 | 등록 |
| Fix Version/s | 실제로 머지된 버전 | 머지 후 |

- 이슈가 끝났는지는 Planned 의 모든 버전이 Fix 에 있는지로 판단한다. 상태(Resolved/Closed)나 PR 머지만으로 판단하지 않는다.
- Duplicate, Won't Fix 로 닫힌 이슈는 Fix 가 없어도 끝난 것이다.

## 산출물 폴더

- 이슈 작업은 `MD/<이슈키>/` 한 곳에 모은다: `jira.txt`, `pr.md`, `squash.md`, `summary.md`, `tests/`.
- 초안은 `_v2` 같은 파일을 늘리지 않고 같은 파일을 덮어쓴다. 실행 출력과 중간 결과는 끝나면 지운다.
- 리뷰 보고서는 `MD/<YYYYMMDD>/review_pr<번호>.md`.
- TC 초안은 먼저 MD 에 두고 전달한다. 사용자가 TC PR 브랜치를 지목했을 때만 그 브랜치에 커밋한다.
- 사용자에게 줄 산출물은 세션 scratchpad 가 아니라 MD 에 둔다.

## 최초 발생 버전 찾기

- 각 릴리즈 라인의 최신 설치본에서 같은 재현 케이스를 돌린다. 재현되는 가장 낮은 라인이 Affects Version.
- 릴리즈 라인 목록은 Jira 에서 뽑는다: `curl -sSL "http://jira.cubrid.org/rest/api/2/project/CBRD/versions"` (archived 제외, released 여부).
- 2026-12-03 기준 패치가 계속 나오는 라인(아직 안 나간 Patch 가 있는 라인): 10.1, 10.2, 11.0, 11.2, 11.3, 11.4, develop(11.5, 코드명 guava).

## Teams 리뷰 요청 문구

길면 TC 리뷰를 건너뛰므로 링크를 먼저, 요약은 2~3줄로 쓴다. TC 는 따로 한 줄로 무엇을 보면 되는지 적는다.

```
[리뷰 요청] CBRD-xxxxx <이슈 제목 요약>

엔진: <PR 링크> (커밋 N개, 묶음별로 나눔)
TC: <TC PR 링크> (<suite>, <case 수>, 실행 약 N분)

<무엇이 문제였고 무엇을 고쳤는지 1~2줄>
<관련 이슈와의 차이 1줄, 필요할 때만>
TC 는 <무엇을 검사하는지 한 줄> 확인 부탁드립니다.
```

## QA 팀 코멘트 (머지 후 Jira)

기본형:

```
develop 에 머지했습니다.

||구분||PR||커밋||
|엔진|CUBRID/cubrid#<N>|<hash>|
|sql|CUBRID/cubrid-testcases#<N>|<hash>|
|shell|CUBRID/cubrid-testcases-private-ex#<N>|<hash>|

<예외 사항: 여전히 NOK 인 TC, 이 이슈와 무관하게 develop 에서 이미 실패하던 TC 와 그 원인 PR>
```

간략형 (예외가 없을 때): `develop 에 머지했습니다. sql TC 를 추가했습니다.` / `answer 만 바꿨습니다.` 처럼 한두 줄.
