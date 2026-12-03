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
- Pre-fix engine: the parent of the engine PR merge commit (or the PR merge-base if not merged). Post-fix: the engine PR head or merge commit; reuse an existing install of a later develop if it contains the fix (`git merge-base --is-ancestor`). Build in `~/github/wt_<KEY>_pre` with prefix `MD/<KEY>/tmp/pre`, sequentially, never two builds at once.
- sql and medium: csql SA first (`csql -S -u dba <db> -i <file>`, own `CUBRID_DATABASES` under `MD/<KEY>/tmp/`). If csql cannot reproduce it or the result does not match the answer or the PR's claim, run CTP. If the TC relies on CTP-only syntax (`$` binds, `--@queryplan`, holdcas, server-message), use CTP from the start. Medium TCs need the medium DB.
- sql_by_cci: CTP `run_cci` when a `.answer_cci` exists or CCI output differs.
- shell: run the TC script with the pkill-free CTP copy only (check any copy for `pkill`/`kill -9` first; `common/script/util_common.sh` still has `kill -9`).
- When cases chain on one object, run a masked case alone to see whether it reproduces by itself.

Classify each case: reproduces the bug (output differs pre-fix), control (same before and after, guards against over-correction), outside the fix path.
