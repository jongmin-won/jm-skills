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

## Output folders (all skills)

```
MD/<KEY>/                  under the engine clone (`/MD/` in .git/info/exclude)
├── issue/                 cubrid-issue documents (jira.txt, pr.md, verify.md, tests/ for TC drafts)
├── review/                engine PR review (explain.md, review_pr<N>.md, comments.md)
├── tc-review/             TC PR review (review_tc<N>.md)
├── backport-<version>/    backport done under the same key (pr.md, tc_pr.md)
└── tmp/                   every test byproduct: installs, DBs, run outputs, logs
MD/draft-<YYYYMMDD>-<topic>/   work before a Jira key exists, same layout; move it into MD/<KEY>/ once registered
```

- Documents only in `issue/`, `review/`, `tc-review/`, `backport-*/`. Nothing over a few MB there; byproducts go to `tmp/`.
- Create a folder only when its first file is written. A backport with its own key gets its own `MD/<KEY>/`; note each key in the other's `state.md`.
- Before starting step 1 of any skill, look for `MD/<KEY>/*/explain.md` or `investigate.md` and reuse it instead of reading the issue again.
- Worktrees stay outside MD: `~/github/wt_<KEY>_<purpose>` (a checkout inside the engine clone gets scanned by search and indexing, and `git clean -x` would take it).
- Session scratchpad: only throwaway scripts of the current session. Deliverables go to MD.
- Overwrite drafts in place; no `_v2` files.
- TC drafts go to `issue/tests/` first. Commit to a TC PR branch only when the user names it.
