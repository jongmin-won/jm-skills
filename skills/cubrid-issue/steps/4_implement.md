# 4 Implement, PR

1. Branch `CBRD-<n>` from latest upstream/develop (worktree if needed).
2. Implement only the agreed design. No out-of-scope cleanup. Code and comment rules are in context (05-code, 04-writing).
3. Build debug (asserts) per the build rules and run the repro. Release build too before step 5 ends (`-Werror`, no asserts).
4. Run `~/codestyle.sh` on each changed source file (formatting rules).
5. Plan commits by bundle (fix, TC answers, cleanup). Show the diff summary and wait.
6. Write `pr.md`: title `[CBRD-<n>] <description>`; body = Jira link, `### Purpose`, `### Implementation`, `### Remarks`. No "Generated with Claude Code" line.
7. On "반영": commit, push, and update the PR title and body from `pr.md`. If there is no PR yet, open one only when the user asks (draft by default). Before pushing, fetch the remote head and `git range-diff` if it moved.

Done when: the code change builds; then start step 5 without asking. Commit, push and PR follow on "반영" (usually after step 5's report), so step 4 is marked done when they happen.
