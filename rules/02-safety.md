# Safety

## CUBRID processes

- Never kill/pkill cub_server, cub_master, csql and the like. Stop with `cubrid server stop <db>` or `cubrid service stop`.
  - Orphans the utilities cannot reach (install deleted: master gone, or a CAS without its broker; try `cub_commdb -A` with a conf holding that master's port first): list pid, command and exe, explain why the utilities cannot stop them, and ask for kill approval. With approval, SIGTERM first, SIGKILL only if still alive.
- Do not pipe start/stop output: the daemon holds the pipe and the shell never returns.
  - Start with `cubrid server start <db> > file 2>&1 < /dev/null &`, then poll `csql -u dba <db> -c "select 1"` every 2 seconds until it connects.
  - Stop the same way and confirm with `pgrep -f "cub_server <db>"`.
- A server you started must be stopped and confirmed at the end.
- Test servers use their own install, their own `CUBRID_DATABASES` and their own ports, so they never mix with other sessions' servers.

## CTP

- CTP `shell/init_path/init.sh` runs `pkill cub` in `init` and `finish`, killing all of the user's CUBRID processes.
- Run shell TCs only with a dedicated CTP copy with those two lines disabled. Check any new CTP copy for pkill/kill first.

## Shared server load

- Other people work on this server. One test must not take its memory, disk or CPU (12-24: a test java client read a 1.2 GB log into memory, grew to 9 GB twice, and the OOM killer took other processes).
- Give every test process a memory limit: java `-Xmx512m` (TLC `-Xmx2g`), and `ulimit -v` or a size check for scripts that load files. Never read a whole log into memory: read its tail, and start a new log per test batch.
- Before each batch check `free -g`: below 25 GB available (or swap nearly full) do not start, wait or stop your own work first. While it runs, a test client over 2 GB is a bug: stop it and find out why.
- One heavy job at a time (build, measurement, model check, agent round), counted over all of this user's sessions. This is the default. When it is slow, the user may allow more for a while. Do not loosen it on your own, and even then run one build at a time and measure performance alone.
- From 2027-01-02 the user's 3 containers on the shared server share one cap: 64 GB memory (`/tmp` included), 8 GB swap, 650 GB disk (home and core dumps). Going over kills the user's own processes or fails writes, and 64 GB is not guaranteed when the whole server is short. One container cannot see the other two, so check its own use too (`/sys/fs/cgroup/memory.current`, which includes file cache).
- Agents get these limits in their brief. When an agent or batch ends, check that nothing it started is left (`ps -u $USER`, processes whose cwd or exe is under the task folder), including waiting shells and stopped (`T`) processes.
- Delete run outputs (DBs, installs, logs) when a round's report is written, not at the end of the issue. Keep the report, SQL and scripts.

## Deleting

- The server is shared. Until 2027-01-01 admins delete files by last-used date when the disk fills. From 2027-01-02 nothing is cleaned up for us: no idle server, orphan process, core dump or temp file. After a test, delete this task's unneeded artifacts (test DBs, install copies, build trees, worktrees, run outputs) right away, and report what was kept, why, and its size (`du -sh`).
- Delete byproducts (`MD/<KEY>/tmp/`: worktrees, installs, runs) once develop is merged (the folder moves to `MD/patch/` with documents only, plus the `tmp/wt/<version>` and `tmp/build/<version>` of backports still in progress). Delete a review's whole `MD/review/<KEY>/`, its worktrees included, once the PR is squash-merged or closed (check with `gh pr view <N> --json state`). Until then keep them for re-checks, and report them with their size when cleaning up.
- Documents (`.md`, `.txt`, `.html`, TC drafts, saved diffs) stay until the whole folder is deleted (rules/01-workflow, Output folders).
- Core dumps go to `/var/crash`. When a round ends, list the ones this task made (time, `file <core>` for the executable), keep a backtrace in the report if it matters, then delete them. Cores of unknown origin: show the list and ask.
- Pure temp files (run outputs, scratch scripts, throwaway DBs): delete without asking.
- Things that may still be needed (measurement env or worktree of a PR under review): do not delete. Explain why it may be needed and ask for approval.
- Delete only the current task's artifacts. For other issues' folders or DBs, show a list with sizes and delete only what the user picks.
- Stop servers running from a path with cubrid utilities before deleting it. `cub_server <db>` has no path in its command line, so find them by `readlink /proc/<pid>/exe` and the `CUBRID` in `/proc/<pid>/environ`, not `pgrep -f <path>`.

## Commits and posting

- After a code change, show a diff summary and wait. When the user says "반영": commit, push, and update the PR title and body to match. Small changes (review fixes, comment cleanup) too.
- Opening a new PR: only when the user asks, as a draft by default. After that, "반영" keeps it updated.
- Merge only when the user asks. Do not offer it or ask "머지할까요?". Draft the squash title and body first; when asked, squash-merge with them and `--match-head-commit <approved head>`.
- If a wrong commit is not pushed yet, mention it can be undone with `git reset --soft HEAD~1`.
- While the user is reviewing a draft (comment, body), hold the later steps (commit, push, post) and wait.
- A CI `/run` comment is outward posting too: ask first.

## Builds

- Build yourself when a test needs it, in the background (`run_in_background`), and say which mode and why. No code change, no build.
- Never run two full builds at once (shared server: parallel debug builds once triggered the OOM killer, which kills the whole login session). Chain base and head builds in one background command, and check `free -g` first if other heavy jobs run.
- Main clone: install into `$CUBRID` (`~/CUBRID`); overwriting it is fine. Follow `~/make_build_demodb.sh` if present (run with `bash`): `cubrid service stop` if the master runs, `./build.sh -t 64 -m <mode> -g ninja -p $CUBRID build`, then recreate demodb. Then check the binary's version string.
- Worktrees (PR review base/head, release lines): each gets its own `-p <prefix>` and `CUBRID_DATABASES`, never `$CUBRID`. The prefix goes under the task folder, `MD/<KEY>/tmp/build/<short name>` (`MD/review/<KEY>/tmp/build/` for reviews), never `~/CUBRID_*`, so the install goes away with the folder. Keep `<prefix>/var/CUBRID_SOCK/sp_<db>.soc` under 107 characters (PL socket limit). Worktrees go to `tmp/wt/<purpose>` of the same task folder (rules/01-workflow).
- If a build fails for an environment reason (missing tool, Perl module) or would take over another session's server, ask the user.
- Measure performance on release. Release compiles asserts out, so run control-flow changes once on a debug build before committing.
- Always pass a target to `./build.sh` (omitting it runs `all`, which wipes the install path). `build.sh install` may not update the runtime tree (`$CUBRID`); check the binary's version string before verifying.
