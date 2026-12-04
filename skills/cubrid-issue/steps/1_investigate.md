# 1 Investigate

Output: `MD/<KEY>/issue/investigate.md`

1. Read the Jira issue and comments via REST (environment rules). Search duplicates with JQL over `https://jira.cubrid.org/rest/api/2/search?jql=...` (the http URL redirects and double-encodes the query).
   - If Jira already holds a cause and repro, re-verify them on current upstream/develop and update stale `file:line` instead of redoing.
   - Note the issue type; it changes step 3 below:
     - bug: as written.
     - regression: also find the introducing commit. Narrow by release lines, then `git log` of suspect files; if still several candidates, bisect by building the candidates yourself (own prefix each).
     - core: match the core file to its build, `gdb bt full`, walk the frames in code, then try to reach an SQL repro (say so if it cannot).
2. Build a repro:
   - One command or SQL script that runs as is. Write only what you actually ran.
   - Fails when the defect is present, same result every run. If nondeterministic, run N times and give the rate.
   - Parallel, re-execution and cache paths may not show in SA mode; use CS. For parallel, check `SHOW TRACE` shows workers > 1.
   - Claims about develop behavior need an upstream/develop build.
3. Find the cause. List 3–5 hypotheses first and eliminate them with evidence. State the result as `file:line` and what the repro values do there.
4. Compare other DBMSs (PG, Oracle, MySQL) with an equivalent query. Credentials live only in this server's Claude memory; if absent, ask the user. Never write them to MD, scripts or commits; pass by args or env vars.
5. First bad version:
   - The head of upstream `release/<ver>` is that line's latest (`git ls-remote --heads upstream 'release/*'`).
   - Per line, one worktree and its own install path; run the same repro. The lowest reproducing line is the Affects Version candidate.
   - If the feature was added in a known version (e.g. parallel scan), start the table from that line.
   - Per line: worktree, its own prefix and `CUBRID_DATABASES`; build it yourself in the background (reuse if the branch head did not change).
   - The minimum released version is undecided: show the per-line table and let the user choose.

`1_investigate.md` layout:

```
## 증상        one line
## 재현        SQL (setup, statement, -- 결과:, -- 기대:), build mode, conf
## 원인        one step per file:line
## 다른 DBMS   table (DBMS, version, result)
## 최초 발생   table (line, commit, reproduces?)
```

Done when: all five sections are filled and the repro was re-run in this session.
