# Writing and verifying code

## Writing

- No generic tree walkers like `parser_walk_tree` in helpers. If the grammar fixes the node shapes, recurse directly.
- Name by what it does. No `name`/`names` pairs. `_internal` only for a function that truly takes over part of the outer function's work.
- Do not add wrappers. Show the call graph before splitting or renaming functions.
- Before calling a refactor "behavior-preserving", check meanings such as cast ranges did not change.
- When aligning results across paths, an optimization-disabling fallback comes last. First find a way to keep the optimization and fix the computation. If that is the only way to keep user-visible results, say so.
- Before every "반영", run `~/codestyle.sh <file>` (fallback `.github/workflows/codestyle.sh`, from the repo root) on each changed `.c/.h/.i/.cpp/.hpp/.ipp/.java` file. If it changes lines outside your diff, show them and ask before including.

## Verifying

- Confirm the fix actually runs on that path with a temporary probe log. ON/OFF result comparison cannot catch an optimization that never engages.
  - Per site: `{ static int poc_dbg = 0; if (poc_dbg < 4) { poc_dbg++; _er_log_debug (ARG_FILE_LINE, "POCDBG engage: <tag>"); } }`
  - SA: a new csql process per path; server: restart per query. Before commit confirm removal with a source grep and `strings | grep -c POCDBG`.
- For A/B diffs, check output files exist and rc first. Two empty outputs compare equal.
- Before verifying, confirm the binary's origin (version string, a PR-specific string).
- For develop's current behavior, `git fetch upstream develop` and use `upstream/develop`. `origin` is a personal fork and lags.
