# 1 Understand

1. Issue: if `MD/review/<KEY>/engine-review/1_explain.md` or the user's own `MD/<KEY>/issue/1_investigate.md` (or `MD/patch/<KEY>/issue/`) exists, read it and skip the rest of this item. Otherwise read the Jira issue (REST): problem, fix, Planned/Fix versions, QA comments.
2. Engine PR: `gh pr diff <engine PR>`; what the fix compares or changes, in one or two lines.
3. TC: category (sql, medium, sql_by_cci, shell), file paths, what each case checks.
4. History: earlier TC PRs for the key, Jira QA comments on them, what this PR adds or fixes and why.
5. Kind: new or revised TC → steps 2 and 3. Answer update only (engine change moved the output) → skip step 2, step 3 answer-update branch.
6. Existing reviews and bot comments: list them so step 4 does not repeat them.

Write this to `MD/<KEY>/tc-review/1_understand.md`. Report to the user in a few lines: issue, TC kind, what changed since the last TC.
