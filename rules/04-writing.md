# Writing

## Code comments

- Only where truly needed or not evident from the code, and short. Long explanations go to PR line comments.
- Do not join clauses with `--`, `;` or `:`. Split into short complete sentences or join with "and".
- No issue numbers (`CBRD-xxxxx:`) in new comments. Do not remove existing issue references.
- Words: `select`, not `pick`; say what it does instead of words like `tier` or `dispatch`. Full words, not abbreviations.

## PR body

- Engine PR template: Jira link, `### Purpose`, `### Implementation`, `### Remarks`.
- No "🤖 Generated with Claude Code" line at the end. Keep Co-Authored-By in commits.
- PR title `[CBRD-xxxxx] description`.

## Jira

- Body and comments in Jira wiki markup (`h2.`, `||table||`, `{code:sql}`, `{noformat}`), Korean.
- No `{{...}}` inline monospace in Jira drafts; write identifiers, statements and messages as plain text (the rendering breaks up the sentences). Longer code goes in `{code}` blocks.
- Comparison/investigation comments: 결과 → 테스트 결과 → 재현 쿼리.
- Mark inferred (unmeasured) content as inference.

## Reporting to the user

- Bugs found in verification or review: SQL repro before explanation.
  1. One-line symptom.
  2. SQL that runs as is (setup, statement, `-- PR:` actual, `-- 기대:` expected, develop result if relevant, build mode and conf).
  3. Walk the code one logic step at a time: location (`file:line`), the code, what the repro values do at that step. Do not explain the whole cause up front; pause per step so the user can look and ask.
  - If SQL cannot reproduce it (race, crash, internal state), say so and give the closest observable (probe log, gdb backtrace, csql output).
- Explain a cause in plain words first (what happens, in what order, why it fails), then the function names and file:line. A dense chain of internal names was not understood (28480).
- Conclusion first, evidence in tables. Separate what was checked from what was inferred.
- Report only results actually observed. List skipped checks with reasons.

## Bugs found along the way

Applies to bugs found while working an issue or reviewing, not the issue itself.
1. Report SQL-first as above.
2. Judge the origin: caused by the current change / legacy also in upstream develop / regression from another PR (name the commit).
3. Caused by the current change: fix it here. Otherwise do not fix; record it in `MD/<KEY>/issue/found.md` (or the review's `3_report.md`) and offer a Jira draft. Once registered it is a new issue for `cubrid-issue` step 1.
