# Environment

## Jira

- `jira.cubrid.org` REST API is readable anonymously. WebFetch fails with a redirect loop; use curl.
  ```
  curl -sSL --max-redirs 5 -m 30 "http://jira.cubrid.org/rest/api/2/issue/CBRD-XXXXX?fields=summary,status,description,comment,fixVersions,customfield_210441"
  ```
- JQL search: use `https://jira.cubrid.org/rest/api/2/search?jql=...`; over http the redirect double-encodes the query.
- `jira.cubrid.com` needs auth. Ask for a token or pasted content.

## Repositories

| Repo | Use |
|---|---|
| CUBRID/cubrid | engine. `upstream` = CUBRID, `origin` = personal fork |
| CUBRID/cubrid-testcases | sql, medium TCs. Rulebooks `sql/rules/`, `medium/rules/` |
| CUBRID/cubrid-testcases-private-ex | shell TCs. Rulebook `shell/rules/` |
| CUBRID/cubrid-testtools | CTP |

- TC changes go to the bot-created `tc/pr-<engine PR>` branch, which CI uses.
- Engine module rules: `src/<module>/AGENTS.md`.

## Build prerequisites

- develop's OpenSSL build needs Perl modules (Time::Piece, IPC::Cmd, Digest::SHA, ...). If missing system-wide, install to `~/perl5` and `export PERL5LIB=$HOME/perl5/lib/perl5`.

## Other-DBMS comparison

- Credentials are never in this repo, for security. Use them from that server's local Claude memory if present; otherwise ask the user, and keep what you receive only in that server's local memory.
- Scripts take credentials by args or env vars; never write them into script files or MD outputs.
- Oracle: python-oracledb thin mode. Confirm parallel execution by the delta of 'Queries Parallelized' in `v$pq_sesstat` within the same session. FREE edition and Live SQL mix in downgraded runs.
- PostgreSQL: `parallel_setup_cost=0`, `parallel_tuple_cost=0`, `min_parallel_table_scan_size=0` make small tables run in parallel.
