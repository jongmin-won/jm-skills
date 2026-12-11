---
name: cubrid-tc-review
description: Use when asked to review a CUBRID TC PR (CUBRID/cubrid-testcases or CUBRID/cubrid-testcases-private-ex), new or revised TCs or answer updates. Triggers like "TC PR #4xxx 리뷰해 줘", "tc 리뷰".
---

# cubrid-tc-review

Four steps. Read only the step file of the current step. Talk to the user in Korean.
Folder: `MD/review/<KEY>/tc-review/` under the engine clone, byproducts in `MD/review/<KEY>/tmp/{build,gh,run}/` (rules/01-workflow, Output folders). In this skill `MD/<KEY>/` means `MD/review/<KEY>/`.

## Entry

1. `gh pr view <N> -R <repo> --json title,author,state,baseRefName,headRefName,headRefOid,body,files,commits`. If the TC PR author is the user (`gh api user --jq .login`), do not review: go to `cubrid-issue` step 6 (step 8 if the PR has review comments to apply).
2. `<KEY>` from the title. The engine PR from the body or `tc/pr-<engine PR>`.
3. If `MD/<KEY>/tc-review/4_comments.md` exists, this is a re-check: read the numbered files, see what the new commits changed, re-run only what they touch.

## Steps

| # | File | Done when | Gate |
|---|---|---|---|
| 1 | `steps/1_understand.md` → `1_understand.md` | issue and TC summarized; kind decided (new/revised or answer update) | runs on |
| 2 | `steps/2_rulebook.md` → `2_rulebook.md` | every rulebook item checked (new/revised TCs) | runs on |
| 3 | `steps/3_cases.md` → `3_cases.md` | per-case value table from real runs, duplicates checked; or answer-update checks | runs on |
| 4 | `steps/4_report.md` → `4_comments.md` | findings reviewed with the user; survivors in `4_comments.md` | **STOP** post only on "올려줘"; approve only when the user says so |

## Always

- Run steps 1 to 3 without waiting for the user. After each step, give a short progress note (a few lines) and go on. When the user asks a question, answer it, then continue. The first stop is step 4.
- Shared checks live in `checks.md`; `cubrid-issue` step 6 uses the same file for self-checks.
- Every finding says whether it is a rulebook rule (cite file and line) or a judgment. A judgment is at most `[제안]`.
- Do not repeat what existing reviewers (people and bots) already said.
- Comment format: `~/.claude/skills/cubrid-pr-review/comment_format.md`.
- Append `<step> done|wip <date> — <evidence>` to `MD/<KEY>/tc-review/state.md`.
- Keep `MD/review/<KEY>/` (worktrees in `tmp/wt/`) while the TC PR is open; remove its worktrees and delete it once the PR is merged or closed.
