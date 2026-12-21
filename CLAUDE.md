# CUBRID development rules (shared)

Rules for working on CUBRID engine issues, PR reviews and TCs with Claude Code.
Import this file from `~/.claude/CLAUDE.md` to apply it to every project and session.

- Answer the user in Korean. Keep code identifiers and technical terms as they are.
- "반영" from the user means: commit, push, and update the PR title and body. Do that only on the word "반영" or an explicit "커밋해/push해". "ㅇㅋ", "ㅇㅇ", "좋아" mean agreement with the content, not 반영.
- Jira (issues, fields, comments): drafts only, the user posts. Squash merge: only when the user asks. Comments, approve and `/run`: only after the user approves.
- When a slash command and the request disagree (e.g. `/cubrid-issue <KEY> 리뷰해 줘`), do not switch on your own. Check who owns the PR (`gh api user --jq .login` vs PR author), state the facts in one line, ask which skill to use, and wait. Someone else's PR: "<KEY> 는 <작성자> 님 PR #<N> 입니다. 리뷰 요청이시면 리뷰로 진행할까요?" (review rules, 03-review) The user's own PR: ask step 5 (self-check) or step 8 (apply review comments).
- For a question that is not a code change request (how to improve, why something happens), report analysis and options, then stop.

@rules/01-workflow.md
@rules/02-safety.md
@rules/03-review.md
@rules/04-writing.md
@rules/05-code.md
@rules/06-environment.md
