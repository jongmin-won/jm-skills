# 2 Rulebook (new or revised TCs)

Read the rulebook from `checks.md`. Check the format only; what the cases are worth is step 3.

Table `| 항목 | 룰북 (file:line) | 이 TC | 판정 |` covering at least: place and file pair, encoding and line ends, header block (key, Coverage, no `--`, `'`, `?`, line-ending `;`), `evaluate 'Case N: …'` labels matching Coverage, ASCII labels, English comments, no expected values in comments, premise comments for cross-case state, statement endings, refusal error codes, catalog check after a refused statement, ORDER BY and no whole-catalog output, cleanup and restored settings, PR body (Jira link, engine PR, cases, builds).

For a changed existing TC also: scenario kept, only nondeterministic output changed, `.answer_win` untouched.

Write the table to `MD/<KEY>/tc-review/2_rulebook.md`. Rulebook copies go to `MD/<KEY>/tmp/gh/`. Report violations first, then minor points. Say which existing review comments are right and which are not.
