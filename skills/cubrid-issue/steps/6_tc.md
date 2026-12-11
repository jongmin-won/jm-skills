# 6 TC

1. Read `~/.claude/skills/cubrid-tc-review/checks.md` (rulebook, duplicates, running a TC, flakiness). Search for duplicates first; if an existing TC covers the scenario, name the file and case and propose skipping; wait for the answer.
2. Write to the rulebook from the TC PR base branch (same file).
3. Draft in `MD/<KEY>/issue/tests/` as `.sql` + `.answer`. Never add to the repo directly.
   - Include a positive control (a trace/plan line proving the intended shape) and a negative control (a variant proving the case can fail).
   - No `;` in header comments (CTP splits statements on it).
   - Never overwrite an existing answer with run output blindly; justify each changed line.
4. Run on three `optdebug` builds (CI mode, see `checks.md`) as `checks.md` says: pre-fix (must fail), fix (the flakiness runs of `checks.md`), latest develop. For sql, also check `sql_by_cci`.
5. Save the results table in `6_tests/`. On "반영", commit and push to `tc/pr-<engine PR>`, then replace the bot's TC PR title ("Draft: TC changes for PR ...") and body with `tc_pr.md` (`gh pr edit --title --body-file`), and check both with `gh pr view`.

Done when: TC draft (or skip reason) and the three-build results table exist.
