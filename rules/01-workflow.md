# Issue workflow

Detailed procedure lives in the `cubrid-issue` skill. This file keeps only the order and the Jira fields.

| # | Step | What | Output (`MD/<KEY>/`) |
|---|---|---|---|
| 1 | Investigate | repro, cause, other-DBMS comparison, first bad version | `investigate.md` |
| 2 | Jira | draft body and version fields only; the user reads, edits and registers it | `jira.txt` |
| 3 | Design | fix options, choice, risks; agree with the user | `design.md`, `verify.md` |
| 4 | Implement, PR | fix, commits, engine PR | `pr.md` |
| 5 | Local verify | release and debug builds, repro, regressions | `verify.md` |
| 6 | TC | first search existing TCs for the same scenario; if covered, name file and case and propose skipping; otherwise add on `tc/pr-<engine PR>` | `tests/` |
| 7 | Review request | Teams | `review_request.txt` |
| 8 | Apply review | fix, reply | `review.md` |
| 9 | Merge | TC PR first, then engine PR | `squash.md` |
| 10 | Close | Jira status, Fix Version/s, comment to QA (merged to develop, TCs added) | `qa_comment.txt` |

## Jira version fields

For Jira, everything is a draft: new issue, body/field edits, comments. The user reviews and posts.

| Field | Value | When |
|---|---|---|
| Affects Version/s | the version where the defect first appeared, found by running the repro on each release line's latest build; floored at the oldest released version (floor undecided: ask the user) | registration |
| Planned Version(s) (`customfield_210441`) | versions planned to fix | registration |
| Fix Version/s | versions actually merged | after merge |

- An issue is done only when every Planned version is in Fix. Status (Resolved/Closed) or a merged PR alone does not mean done.
- Issues closed as Duplicate or Won't Fix are done without Fix.

## Output folders

- Keep issue work in one folder `MD/<KEY>/`.
- Overwrite drafts in place; no `_v2` files. Delete run outputs and intermediate results when done.
- Review reports: `MD/<YYYYMMDD>/review_pr<N>.md`.
- TC drafts go to MD first. Commit to a TC PR branch only when the user names it.
- Deliverables for the user go to MD, not the session scratchpad.
