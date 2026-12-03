# 안전 규칙

## CUBRID 프로세스

- cub_server, cub_master, csql 등은 kill/pkill 로 죽이지 않는다. `cubrid server stop <db>`, `cubrid service stop` 으로 내린다.
- start/stop 출력을 파이프로 받지 않는다. 데몬이 파이프를 물고 있어 셸이 끝나지 않는다.
  - `cubrid server start <db> > file 2>&1 < /dev/null &` 로 띄우고 `csql -u dba <db> -c "select 1"` 이 붙을 때까지 2초 간격으로 확인한다.
  - stop 도 같은 방식으로 띄우고 `pgrep -f "cub_server <db>"` 로 확인한다.
- 서버를 올렸으면 끝날 때 반드시 내리고 확인한다.
- 테스트용 서버는 전용 설치본, 전용 `CUBRID_DATABASES`, 전용 포트로 띄워 다른 세션의 서버와 섞이지 않게 한다.

## CTP

- CTP `shell/init_path/init.sh` 의 `init`, `finish` 에 `pkill cub` 가 있어 사용자의 모든 CUBRID 프로세스를 죽인다.
- shell TC 는 이 두 줄을 막은 전용 CTP 사본으로만 돌린다. 새 CTP 사본은 먼저 pkill/kill 을 검사한다.

## 삭제

- 지금 작업의 산출물만 지운다. 다른 이슈의 임시 폴더나 DB 는 목록과 크기를 보여 주고 사용자가 고른 것만 지운다.
- 지우기 전 그 경로에서 도는 서버를 cubrid 유틸리티로 내린다.

## 커밋과 게시

- 코드 수정 후 diff 요약을 보여 주고 사용자가 커밋하라고 한 뒤에만 커밋한다. 리뷰 반영, 주석 정리 같은 작은 변경도 같다.
- push 전에 잘못 커밋했으면 `git reset --soft HEAD~1` 로 되돌릴 수 있다고 알린다.
- 초안(코멘트, 본문)을 사용자가 검토하는 중이면 그 흐름의 뒤 단계(커밋, push, 게시)를 멈추고 답을 기다린다.
- CI `/run` 코멘트도 외부 게시이므로 먼저 묻는다.

## 빌드

- 빌드는 사용자가 트리거한다. 필요하면 "release 빌드 필요합니다" 처럼 알리고 기다린다.
- 코드를 바꾸지 않았으면 빌드하지 않는다.
- 성능 측정은 release 로 한다. release 는 assert 가 빠지므로 제어 흐름을 바꾼 변경은 커밋 전 debug 빌드로 한 번 돌린다.
- `./build.sh` 는 target 을 명시한다(생략하면 `all` 이 설치 경로를 지운다). `build.sh install` 은 실행 트리(`$CUBRID`)를 갱신하지 않을 수 있으니, 검증 전 바이너리 버전 문자열로 반영을 확인한다.
