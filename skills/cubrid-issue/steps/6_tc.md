# 6 TC

1. Search for duplicates first: grep cubrid-testcases and private-ex for the same scenario (statement shape, code path). If an existing TC covers it, name the file and case and propose skipping; wait for the answer.
2. Read the rulebooks from the TC PR base branch (origin/develop):
   - sql/medium: `sql/rules/test-perspectives.md`, `sql/rules/writing-rules.md`, `medium/rules/*`
   - shell: `shell/rules/test-perspectives.md`, `shell/rules/writing-rules.md`
3. Draft in `MD/<KEY>/tests/` as `.sql` + `.answer`. Never add to the repo directly.
   - Include a positive control (a trace/plan line proving the intended shape) and a negative control (a variant proving the case can fail).
   - No `;` in header comments (CTP splits statements on it).
   - Never overwrite an existing answer with run output blindly; justify each changed line.
4. Run on three builds: pre-fix (must fail), fix (3 runs, identical), latest develop. For sql, also check `sql_by_cci`.
   - Shell TCs only through the pkill-free CTP copy.
5. Save the results table in `tests/`. On "반영", commit and push to `tc/pr-<engine PR>`.

Done when: TC draft (or skip reason) and the three-build results table exist.
