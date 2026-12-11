# 3 Report

Output: `MD/<KEY>/engine-review/3_report.md` (everything) and `MD/<KEY>/engine-review/4_comments.md` (only what will be posted). Updates after a re-check go into these two files as dated sections, never new files.

`3_report.md` order:
1. PR defects reproduced in SQL: script, head vs base output, build mode, conf.
2. Unreproduced suspicions: `file:line`, why, "소스 분석, 미재현". Not posted.
3. Bot verdicts.
4. Legacy defects also on base. Not posted unless the user asks.
5. Verdict: approve possible / needs fixes / comment only.

Tell the user SQL-first: one-line symptom, runnable SQL, then a code walk one step at a time with pauses for questions.

Then go through the findings with the user one at a time (SQL first for `[결함]`). For each: keep, change label, or drop. Do not batch-approve.

`4_comments.md`: read `~/.claude/skills/cubrid-pr-review/comment_format.md` and `example_perf.md`, and write to that standard. Only the findings that survived, none that duplicate existing comments.

Done when: every finding has a keep/drop decision and `4_comments.md` holds the survivors. **STOP**. Post only when the user says "올려줘"; approve and request-changes are the user's.
