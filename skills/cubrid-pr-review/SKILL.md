---
name: cubrid-pr-review
description: Use when asked to review someone else's CUBRID engine PR (CUBRID/cubrid), to explain what an issue/PR does before reviewing, or to re-check a PR after the author pushed fixes. Triggers like "PR #8xxx 리뷰해 줘", "이 이슈 뭐 하는 거야", "재검증해 줘".
---

# cubrid-pr-review

Three phases. Read only the step file of the current phase. Talk to the user in Korean.
Folder: `MD/<KEY>/` under the engine clone, same as issue work (`<KEY>` = the PR's CBRD key).

## Entry

1. `gh pr view <N> -R CUBRID/cubrid --json title,author,state,headRefOid,baseRefName`. If the author is the user (`gh api user --jq .login`), ask whether to run `cubrid-issue` step 5 or 8 instead, and wait.
2. If `MD/<KEY>/state.md` or `review.md` exists, this is a re-check or a resume: read `steps/recheck.md`.
3. Otherwise start phase 1.

## Phases

| # | File | Done when | Gate |
|---|---|---|---|
| 1 | `steps/1_explain.md` | `explain.md` (and a picture if complex) lets the user say what the PR does | **STOP** user reads, asks questions; review starts when the user says so |
| 2 | `steps/2_review.md` | every row of `verify.md` checked on base and head; cross review done | runs on its own |
| 3 | `steps/3_report.md` | findings reviewed with the user; surviving drafts in `comments.md` | **STOP** post only when the user says "올려줘"; approve is the user's |

## Always

- Labels: SQL-reproduced → `[결함]`; unclear but worth changing → `[제안]`; genuine questions only → `[질문]`. Same results but slower than base, with a release-build measurement → `[성능저하]`. "It might..." is never `[결함]`; a counterexample costs more than it helps.
- Every finding is first reviewed with the user one by one. Only the drafts that survive are posted, and only when the user says "올려줘".
- Build base and head yourself, each with its own prefix (build rules). Never touch `$CUBRID` for a review.
- Append `<phase> done|wip <date> — <evidence>` to `MD/<KEY>/state.md`.
- When phase 3 ends (comments posted or dropped), delete the review's worktrees, builds, DBs and the `pr<N>` branch: stop their servers first. Keep only `MD/<KEY>/`. A re-check rebuilds from scratch.
