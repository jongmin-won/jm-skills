# 코드 작성과 검증

## 작성

- 헬퍼에 `parser_walk_tree` 같은 범용 트리 순회를 넣지 않는다. 문법상 노드가 정해져 있으면 직접 재귀한다.
- 이름은 하는 일로 짓는다. `이름`/`이름s` 쌍 금지. `_internal` 은 바깥 함수의 일을 실제로 나눠 맡는 함수에만.
- 래퍼를 늘리지 않는다. 함수를 쪼개거나 이름을 바꾸기 전에 호출 관계를 먼저 보여 준다.
- "동작 동일" 리팩터링이라고 하기 전에 캐스트 범위 같은 의미가 바뀌지 않았는지 확인한다.
- 경로 간 결과를 맞출 때 최적화를 끄는 fallback 은 후순위로 둔다. 최적화를 살린 채 계산 쪽을 맞추는 방법을 먼저 찾는다. 단, 사용자 의미(결과)를 지킬 방법이 그것뿐이면 그렇게 밝힌다.
- 포맷: `.github/workflows/codestyle.sh <file>`.

## 검증

- 수정이 실제 그 경로에서 도는지 임시 발동 로그로 확인한다. ON/OFF 결과 비교는 최적화가 안 도는 것을 잡지 못한다.
  - 사이트마다 `{ static int poc_dbg = 0; if (poc_dbg < 4) { poc_dbg++; _er_log_debug (ARG_FILE_LINE, "POCDBG engage: <태그>"); } }`
  - SA 는 경로마다 새 csql 프로세스, 서버는 쿼리마다 재시작. 커밋 전 소스 grep 과 `strings | grep -c POCDBG` 로 제거 확인.
- A/B diff 는 출력 파일 존재와 rc 를 먼저 검사한다. 빈 출력끼리 비교하면 가짜 동일이 나온다.
- 검증 전 실행 바이너리의 출처(버전 문자열, PR 고유 문자열)를 확인한다.
- develop 의 현재 동작을 근거로 할 때는 `git fetch upstream develop` 후 `upstream/develop` 을 본다. `origin` 은 개인 fork 라 뒤처져 있다.
