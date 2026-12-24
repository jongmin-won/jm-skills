# PITFALLS

Mistakes and review findings from working issues. One line each, phrased as what prevents it. Read in steps 5 and 8.

- Comparing values alone passes even when the fix is not applied. Confirm the path with a probe log or trace.
- `build.sh` install does not update the runtime tree. Copy bin, lib, msg, vm from `_install/CUBRID` and check the version string.
- Build/install resets conf and databases.txt. Restore them before every measurement.
- origin is a fork with a stale develop. Check develop behavior on upstream/develop.
- CTP `init.sh` runs `pkill cub`. Use only the dedicated pkill-free copy.
- Merging all of TC develop brings answers for a newer engine and fails. Pull only the needed TC.
- Bulk-deleting other issues' folders/DBs removed needed data (27826). Show the list and delete only what the user picks.
- A "parallel" repro actually ran serially. Check workers in `SHOW TRACE`.
- Do not change existing issue tags or intentional blank lines even when review flags them (27748).
- On TC "반영" only the push was done and the bot title ("Draft: TC changes for PR ...") stayed (28814). Replace title and body from `tc_pr.md` and check with `gh pr view`.
- A lookup added inside DDL (db_find_unique, sm_find_synonym, db_find_class on a system class) flushes dirty classes and starts a server top operation, which savepoints names the statement reserved earlier; a multi-pair RENAME reverting a name then failed with "already exists" (28480). Put lookups before anything is marked dirty and test same-transaction sequences: rename then revert, retry after a refusal, multi-pair.
- A fix whose agreed placement looks wrong after a defect: lay out the candidate placements with facts only and let at least 5 agents vote, then decide with the user on where the check belongs (where the name or state is actually claimed), not on the smallest diff (28480).
- The engine clone's origin can be CUBRID/cubrid, not the fork: a push to origin created a branch upstream (28823). Before pushing, read the PR head repository (`gh pr view <N> --json headRepositoryOwner,headRepository`) and push to that URL.
- A test client that read the whole broker error log into memory grew to 9 GB and caused an OOM on the shared server (28144). Cap java with `-Xmx512m`, read only the log tail, and follow "Shared server load" in rules/02-safety.md.
