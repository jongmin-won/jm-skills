# Shared TC checks

Used by `cubrid-tc-review` steps 2–3 and by `cubrid-issue` step 6 on the user's own TC.

## Rulebook

Read from the TC PR base branch every time (`git show origin/<base>:<path>` in the TC clone after `git fetch`):
- cubrid-testcases: `AGENTS.md`, `sql/AGENTS.md`, `sql/rules/writing-rules.md`, `sql/rules/test-perspectives.md`, `medium/rules/*`
- private-ex: `AGENTS.md`, `shell/rules/writing-rules.md`, `shell/rules/test-perspectives.md`

## Duplicates

grep cubrid-testcases and private-ex (`git grep origin/develop`) for the same statement shape and scenario. For each case name the file and case that already covers it, or "없음". A case that only repeats an existing TC and does not reach the fix path is a removal candidate.

## Running a TC (pre-fix and post-fix)

Run only when the PR adds cases or changes statements or data. Labels, comments or header only: no run.
- Pre-fix engine: the parent of the engine PR merge commit (or the PR merge-base if not merged). Post-fix: the engine PR head or merge commit; reuse an existing install of a later develop if it contains the fix (`git merge-base --is-ancestor`). Build in the worktree `<task folder>/tmp/wt/pre` with prefix `<task folder>/tmp/build/pre` (task folder `MD/<KEY>/` or `MD/review/<KEY>/`), sequentially, never two builds at once.
- Build mode for TC runs (answers, CTP, flakiness, directory runs): `optdebug` (`./build.sh -m optdebug`), the mode CI uses (`gha-ci.yml`). It keeps asserts and runs much faster than `debug`. Use `debug` only when a step needs it (gdb), and reuse an existing release install only to confirm the output is the same.
- sql and medium: csql SA first (`csql -S -u dba <db> -i <file>`, own `CUBRID_DATABASES` under `MD/<KEY>/tmp/run/`). If csql cannot reproduce it or the result does not match the answer or the PR's claim, run CTP. If the TC relies on CTP-only syntax (`$` binds, `--@queryplan`, holdcas, server-message), use CTP from the start. Medium TCs need the medium DB.
- sql_by_cci: CTP `run_cci` when a `.answer_cci` exists or CCI output differs.
- shell: run the TC script with the pkill-free CTP copy only (check any copy for `pkill`/`kill -9` first; `common/script/util_common.sh` still has `kill -9`).
- When cases chain on one object, run a masked case alone to see whether it reproduces by itself.

Classify each case: reproduces the bug (output differs pre-fix), control (same before and after, guards against over-correction), outside the fix path.

## Flakiness (timing and run-to-run output)

Every new or changed case: does its output depend on something other than the engine fix? Check both ways and report per case: 결정적 / 위험 (원인).

Read the statements for:
- Row order not fixed: no ORDER BY, ties left in the ORDER BY (e.g. ROLLUP subtotal and total both NULL), LIMIT over a partial order, a ROWNUM condition before ORDER BY.
- A value picked from tied rows: a non-aggregated column outside GROUP BY, the representative of a DISTINCT or GROUP BY under a case-insensitive collation or of NUMERICs with different scales, FIRST_VALUE or LAG over a partial order, GROUP_CONCAT without ORDER BY.
- Values that change per run or machine: current date and time, RAND, OIDs, page or volume ids, whole-catalog output, row counts of system tables, server log paths.
- Plans or results near a threshold: page counts or statistics just past a parallel or index threshold, sort buffer size and run count, plan cache state, plans that depend on what earlier TCs left.
- Timing: `sleep` used to order statements, background work (vacuum, checkpoint, statistics update), shell waits without polling, fixed ports, process start without a ready check.

Then run (post-fix engine, the same method as Running a TC):
1. The TC 10 times in a row on one database; and once more on a new database. All outputs equal.
2. Once each with a condition that changes physical order or ties but not the result: parallel scan or sort on and off (hint or parameter), a smaller and a larger `sort_buffer_size` (changes the run count and tie order), rows inserted in reverse order when the data is generated.
3. Diff every output against the answer. A diff in 2 that SQL does not fix is a flakiness finding even when 1 passed; give the case, the condition and the diff.

Shell TCs: also run once under load (another heavy job or `taskset` to one CPU) when the script waits on timing.
