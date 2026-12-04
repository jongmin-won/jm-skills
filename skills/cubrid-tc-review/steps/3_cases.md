# 3 Case value

## New or revised TCs

1. Run the TC on the pre-fix and post-fix engines (`checks.md`, Running a TC). The post-fix output must match the answer.
2. Duplicates (`checks.md`).
   Flakiness (`checks.md`): read and run every new or changed case.
3. Table:

```
| Case | 수정 전 | 수정 후 | 성격 (결함 재현 / 대조 / 경로 밖) | 기존 TC 중복 | 플래키 (결정적 / 위험: 원인) |
```

4. Point out: cases that never reach the fix path, cases masked by an earlier case, missing scenarios from the Jira issue, scenarios that only repeat an existing TC.

## Answer updates

1. Run the changed TCs on the engine PR head (must equal the new answer) and on its merge-base (must equal the old answer). Same run method as above; `.answer_cci` via `run_cci`.
2. Flakiness (`checks.md`) for the changed lines: an answer change that is only a new row order or tie pick is a missing ORDER BY, not an engine change.
3. Each changed line is explained by the engine change (spec, arithmetic), and no check got weaker.
4. Missing updates: grep the three TC repos (sql, medium, shell, `.answer_cci`) for the statement or message the engine changed.

Write the table or the answer-update result to `MD/<KEY>/tc-review/3_cases.md`; DBs and outputs go to `MD/<KEY>/tmp/run/`. Report it with the real outputs.
