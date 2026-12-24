---
name: cubrid-issue
description: Use when working on a CUBRID issue (CBRD-xxxxx) or its PR — starting a new issue, resuming one, or doing one step of it (investigate, Jira draft, design, implement, local verify, TC, review request, apply review, merge, Jira close). Triggers like "/cubrid-issue CBRD-28xxx", "이슈 진행하자", "5번 검증 해줘".
---

# cubrid-issue

Work one step at a time. Read **only the step file for the step being done**. Never read all step files up front.
General rules (safety, writing, review, environment) come from the jm-skills `rules/` imported by `~/.claude/CLAUDE.md`; they are already in context, do not re-read them. If they are not, tell the user `install.sh` has not been run.
Talk to the user in Korean. Drafts meant for Jira, Teams or GitHub are Korean.

## Entry

0. If the request is a review and the PR author is not the user (`gh api user --jq .login`), ask "<KEY> 는 <작성자> 님 PR #<N> 입니다. 리뷰 요청이시면 리뷰로 진행할까요?" and wait (review rules, 03-review). If it is the user's own PR, ask step 5 (no review comments yet) or step 8 (comments exist).
1. Get the issue key (ask if missing). Issue folder: `MD/<KEY>/issue/` under the engine clone; create it when the first file is written (check `.git/info/exclude` has `/MD/`).
2. Find where the issue stands, cheaply:
   - `MD/<KEY>/issue/state.md` (or `MD/patch/<KEY>/issue/state.md`) if it exists, and the file names in that `issue/`.
   - Jira: status, assignee, Fix/Planned versions. If assigned to someone else, say so.
   - Engine PR: `gh pr list -R CUBRID/cubrid --search "<KEY> in:title" --state all --json number,state,headRefName`.
   - TC PRs: same search in `CUBRID/cubrid-testcases` and `CUBRID/cubrid-testcases-private-ex`, plus head branch `tc/pr-<engine PR>` (TC titles vary).
3. Tell the user in 2–3 lines what exists and ask which step to do.
   - Nothing exists: propose step 1.
   - `state.md` exists: propose the step after its last `done`.
   - No `state.md` but artifacts exist: infer the step from them (`2_jira.txt`, `4_pr.md`, PR state, Jira status), propose it, and offer to write `state.md`.
   - Always do the step the user names.
4. Resuming interrupted work: never restart from step 1. Before proposing, also look at:
   - `state.md` `wip` lines (what was in progress and which rows/cases were done)
   - the issue branch or worktree: `git status`, `git stash list`, unpushed commits, PR head vs local head
   - half-filled files (`5_verify.md` empty result cells, TC drafts without results)
   - servers still running from this issue's installs (stop them with cubrid utilities), leftover test DBs
   - this server's Claude memory notes for the issue (project memory), if any
   - whether upstream/develop moved since the branch base (rebase may be needed)
   Then say in Korean, in 3–5 lines: what is done (with evidence), where it stopped, what will be reused, and "<N>단계 <어디>부터 이어서 할까요?". Wait for one answer, then continue (step 5 continues on its own).
5. Read that one step file and do it.

## After a step

1. Append one line to `state.md`: `<step> done <YYYY-MM-DD> — <evidence: file, commit, command output>`. During long steps (5, 6) also write `<step> wip <date> — <what is done so far, what is next>` at each milestone, so an interrupted run can resume.
2. Report the result in Korean, then ask "다음 <N+1>단계(<name>) 할까요?" and wait. Never move on by yourself, with one exception: after step 4 changes code, start step 5 without asking.
3. After context compaction, trust `state.md` and `git log` over memory.

## Steps

| # | File | Done when | Gate |
|---|---|---|---|
| 1 | `steps/1_investigate.md` | one repro command shows the defect every run; cause at `file:line`; first bad line; other-DBMS comparison | report |
| 2 | `steps/2_jira.md` | `2_jira.txt` draft exists | user registers |
| 3 | `steps/3_design.md` | `3_design.md` (options, choice, 3 consecutive passing review rounds; a large change also has a prototype that passes, see "Prototype track") and `5_verify.md` table exist | user agrees |
| 4 | `steps/4_implement.md` | code change builds (then step 5 starts) | commit+push+PR on "반영", usually after step 5 |
| 5 | `steps/5_verify.md` | every `5_verify.md` row passes; 3 consecutive review rounds pass | runs on its own; report at the end |
| 6 | `steps/6_tc.md` | TC draft (or skip reason) and three-build results exist | commit+push to TC branch on "반영" |
| 7 | `steps/7_review_request.md` | `7_review_request.txt` exists | user posts on Teams |
| 8 | `steps/8_review.md` | every comment judged, reply drafted | fix diff: "반영"; replies after approval |
| 9 | `steps/9_merge.md` | per-reviewer approvals checked; `9_squash.md` exists | user merges, or asks me to |
| 10 | `steps/10_close.md` | Jira change list and `10_qa_comment.txt` exist | user updates Jira |

## Always

- "반영" = commit + push + update PR title/body. Wait for it after showing the diff.
- Jira: drafts only. Squash merge: only when the user asks, with the title and body of `9_squash.md`. Comments, approve, `/run`: after approval.
- Build yourself when a test needs it (build rules); overwriting `$CUBRID` is fine.
- No completion claim without running the proving command in this step and reading its output. If something was not run, say so.
- When a reviewer finding or a mistake happens, propose one line for `PITFALLS.md`. Steps 5 and 8 read it.

## Issue folder

`state.md`, `1_investigate.md`, `2_jira.txt`, `3_design.md`, `tla/`, `4_pr.md`, `5_verify.md`, `6_tests/`, `7_review_request.txt`, `8_review.md`, `9_squash.md`, `10_qa_comment.txt`, `found.md`, `ci.md`. Byproducts in `MD/<KEY>/tmp/{build,gh,run}/` (rules/01-workflow).
Overwrite drafts in place. Delete run outputs and throwaway DBs when done.
