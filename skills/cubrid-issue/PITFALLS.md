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
