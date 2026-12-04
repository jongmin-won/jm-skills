# 4 Implement, PR

1. In the main clone, `git fetch upstream develop` and branch `CBRD-<n>` from that latest upstream/develop (a worktree only when the main clone is busy). Before switching, report uncommitted changes in the main clone instead of stashing them silently; note the previous branch in `state.md`. Keep the fix uncommitted until "반영", so the user's tool shows it as local changes.
2. Implement only the agreed design. No out-of-scope cleanup. Code and comment rules are in context (05-code, 04-writing).
3. Build debug (asserts) per the build rules and run the repro. Release build too before step 5 ends (`-Werror`, no asserts).
4. Run `~/codestyle.sh` on each changed source file (formatting rules).
5. Plan commits by bundle (fix, TC answers, cleanup). Show the diff summary and wait.
6. Write `4_pr.md`: title `[CBRD-<n>] <description>`; body = Jira link, `### Purpose`, `### Implementation`, `### Remarks`. No "Generated with Claude Code" line.
7. On "반영": commit, push, and update the PR title and body from `4_pr.md`. If there is no PR yet, open one only when the user asks (draft by default). Before pushing, fetch the remote head and `git range-diff` if it moved.

Done when: the code change builds; then start step 5 without asking. Commit, push and PR follow on "반영" (usually after step 5's report), so step 4 is marked done when they happen.
