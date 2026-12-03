# 환경

## Jira

- `jira.cubrid.org` 는 REST API 를 익명으로 읽을 수 있다. WebFetch 는 리다이렉트 루프로 실패하니 curl 을 쓴다.
  ```
  curl -sSL --max-redirs 5 -m 30 "http://jira.cubrid.org/rest/api/2/issue/CBRD-XXXXX?fields=summary,status,description,comment,fixVersions,customfield_210441"
  ```
- `jira.cubrid.com` 은 인증이 필요하다. 토큰이나 붙여 넣은 내용을 요청한다.

## 저장소

| 저장소 | 용도 |
|---|---|
| CUBRID/cubrid | 엔진. `upstream` = CUBRID, `origin` = 개인 fork |
| CUBRID/cubrid-testcases | sql, medium TC. 룰북 `sql/rules/`, `medium/rules/` |
| CUBRID/cubrid-testcases-private-ex | shell TC. 룰북 `shell/rules/` |
| CUBRID/cubrid-testtools | CTP |

- TC 변경은 봇이 만드는 `tc/pr-<엔진PR>` 브랜치에 올린다. CI 는 그 브랜치를 쓴다.
- 엔진 모듈별 규칙은 `src/<모듈>/AGENTS.md`.

## 빌드 선행 조건

- develop 의 OpenSSL 빌드는 Perl 모듈(Time::Piece, IPC::Cmd, Digest::SHA 등)이 필요하다. 시스템에 없으면 `~/perl5` 에 설치하고 `export PERL5LIB=$HOME/perl5/lib/perl5`.

## 다른 DBMS 비교

- 접속 정보는 `local/servers.md` (저장소에 올리지 않음).
- Oracle 은 python-oracledb thin 모드로 접속한다. 병렬 실행 여부는 같은 세션의 `v$pq_sesstat` 'Queries Parallelized' 차이로 확인한다. FREE 에디션이나 Live SQL 은 다운그레이드되는 회차가 섞인다.
- PostgreSQL 은 `parallel_setup_cost=0`, `parallel_tuple_cost=0`, `min_parallel_table_scan_size=0` 으로 작은 테이블도 병렬로 돌릴 수 있다.
