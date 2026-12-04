# 3 Design

Output: `MD/<KEY>/issue/design.md`, `5_verify.md`, `tla/` if used

1. Write 2–3 fix options: where it changes, pros, risks, performance impact. Avoid proposing optimization fallbacks.
2. Recommend one, with the reason.
3. Use TLA+ only when concurrency, resource ownership or state transitions are the core.
   - Run `~/.claude/skills/cubrid-issue/scripts/check_tools.sh design` first. If java or the jar is missing, tell the user and ask before downloading. Models in `tla/`.
   - One mutant per claim: plugging in the pre-fix behavior must violate it. If not, the model cannot see that claim.
4. Risk check: if the change touches storage, recovery, logging, locking, page/latch handling, or on-disk format, say so and agree with the user now on how to fix and how to verify it (extra tools, TLA+, fault injection, repeated rounds of fresh agents, stop rule). Write the agreed plan in `3_design.md`; step 5 follows it.
5. Build the `5_verify.md` table; one row = one thing step 5 checks.

```
| # | 확인할 것 | 출처 | 방법 | 결과 |
|---|---|---|---|---|
| E1 | <Expected Result 하나> | jira | 재현 SQL, PR vs develop | |
| D1 | <설계 결정 하나의 불변식> | design | 차등 SQL / ASan / TLA+ | |
| R1 | <바뀌는 기존 경로의 동작 유지> | diff | 회귀 SQL, 기존 TC | |
```

   - E row per Expected Result, D row per design decision, R row per changed existing path.
   - Pick methods from the step 5 tool list that fit this issue.

Done when: `3_design.md` has options and the recommendation; `5_verify.md` table exists.
