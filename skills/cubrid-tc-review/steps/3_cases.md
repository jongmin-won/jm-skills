# 3 Case value

## New or revised TCs

1. Run the TC on the pre-fix and post-fix engines (`checks.md`, Running a TC). The post-fix output must match the answer.
2. Duplicates (`checks.md`).
3. Table:

```
| Case | 수정 전 | 수정 후 | 성격 (결함 재현 / 대조 / 경로 밖) | 기존 TC 중복 |
```

4. Point out: cases that never reach the fix path, cases masked by an earlier case, missing scenarios from the Jira issue, scenarios that only repeat an existing TC.

## Answer updates

1. Run the changed TCs on the engine PR head (must equal the new answer) and on its merge-base (must equal the old answer). Same run method as above; `.answer_cci` via `run_cci`.
2. Each changed line is explained by the engine change (spec, arithmetic), and no check got weaker.
3. Missing updates: grep the three TC repos (sql, medium, shell, `.answer_cci`) for the statement or message the engine changed.

Report the table or the answer-update result with the real outputs.
