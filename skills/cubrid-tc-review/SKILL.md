---
name: cubrid-tc-review
description: Use when asked to review a CUBRID TC PR (CUBRID/cubrid-testcases or CUBRID/cubrid-testcases-private-ex), new or revised TCs or answer updates. Triggers like "TC PR #4xxx 리뷰해 줘", "tc 리뷰".
---

# cubrid-tc-review

Four steps. Read only the step file of the current step. Talk to the user in Korean.
Folder: `MD/<KEY>/tc-review/` under the engine clone, byproducts in `MD/<KEY>/tmp/` (rules/01-workflow, Output folders).

## Entry

1. `gh pr view <N> -R <repo> --json title,author,state,baseRefName,headRefName,headRefOid,body,files,commits`. If the TC PR author is the user (`gh api user --jq .login`), do not review: go to `cubrid-issue` step 6 (step 8 if the PR has review comments to apply).
2. `<KEY>` from the title. The engine PR from the body or `tc/pr-<engine PR>`.
3. If `MD/<KEY>/tc-review/review_tc<N>.md` exists, this is a re-check: read it, see what the new commits changed, re-run only what they touch.

## Steps

| # | File | Done when | Gate |
|---|---|---|---|
| 1 | `steps/1_understand.md` | issue and TC summarized; kind decided (new/revised or answer update) | report to the user |
| 2 | `steps/2_rulebook.md` | every rulebook item checked (new/revised TCs) | report to the user |
| 3 | `steps/3_cases.md` | per-case value table from real runs, duplicates checked; or answer-update checks | report to the user |
| 4 | `steps/4_report.md` | findings reviewed with the user; survivors in `comments.md` | **STOP** post only on "올려줘"; approve only when the user says so |

## Always

- Shared checks live in `checks.md`; `cubrid-issue` step 6 uses the same file for self-checks.
- Every finding says whether it is a rulebook rule (cite file and line) or a judgment. A judgment is at most `[제안]`.
- Do not repeat what existing reviewers (people and bots) already said.
- Comment format: `~/.claude/skills/cubrid-pr-review/comment_format.md`.
- Append `<step> done|wip <date> — <evidence>` to `MD/<KEY>/tc-review/state.md`.
- Keep `MD/<KEY>/tmp/` and `~/github/wt_<KEY>_*` while the TC PR is open; delete them once it is merged or closed.
