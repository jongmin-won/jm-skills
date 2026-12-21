# Issue workflow

Detailed procedure lives in the `cubrid-issue` skill. This file keeps only the order and the Jira fields.

| # | Step | What | Output (`MD/<KEY>/`) |
|---|---|---|---|
| 1 | Investigate | repro, cause, other-DBMS comparison, first bad version | `1_investigate.md` |
| 2 | Jira | draft body and version fields only; the user reads, edits and registers it | `2_jira.txt` |
| 3 | Design | fix options, choice, risks; agree with the user | `3_design.md`, `5_verify.md` |
| 4 | Implement, PR | fix, commits, engine PR | `4_pr.md` |
| 5 | Local verify | release and debug builds, repro, regressions | `5_verify.md` |
| 6 | TC | first search existing TCs for the same scenario; if covered, name file and case and propose skipping; otherwise add on `tc/pr-<engine PR>` | `6_tests/` |
| 7 | Review request | Teams | `7_review_request.txt` |
| 8 | Apply review | fix, reply | `8_review.md` |
| 9 | Merge | engine PR only; the merge-guard bot merges the TC PRs after it, close empty TC PRs | `9_squash.md` |
| 10 | Close | Jira status, Fix Version/s, comment to QA (merged to develop, TCs added) | `10_qa_comment.txt` |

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
MD/<KEY>/                  the user's own issue in progress, under the engine clone (`/MD/` in .git/info/exclude)
├── issue/                 cubrid-issue: 1_investigate.md, 2_jira.txt, 3_design.md, 4_pr.md, 5_verify.md, 6_tests/, 7_review_request.txt, 8_review.md, 9_squash.md, 10_qa_comment.txt
├── backport-<version>/    backport under the same key: 4_pr.md, 6_tests/, tc_pr.md
└── tmp/
    ├── wt/<purpose>/      git worktrees (dev, fix, tc, base, head, 114 ...)
    ├── build/             installs, build scripts and logs
    ├── gh/                raw copies: PR, comments, Jira JSON, diffs, rulebooks
    └── run/               agent folders, repro SQL, DBs, run outputs
MD/patch/<KEY>/            merged to develop, other Planned versions (backports) not yet in Fix Version/s
MD/draft/<YYYYMMDD>-<topic>/   work before a Jira key exists, same layout; move it into MD/<KEY>/ once registered
MD/review/<KEY>/           someone else's PR
├── engine-review/         engine PR review: 1_explain.md, 2_verify.md, 3_report.md, 4_comments.md
├── tc-review/             TC PR review: 1_understand.md, 2_rulebook.md, 3_cases.md, 4_comments.md
└── tmp/                   same as above
```

- The top level holds only the user's own issues in progress. Folders are placed by the user's own issues: reviews of other people's PRs (engine or TC, even under the user's key) go to `MD/review/<KEY>/`.

- Where a folder lives (from Jira Planned Version(s) and Fix Version/s):
  - `MD/<KEY>/`: in progress, the develop version is not in Fix yet. A merged PR with an empty Fix stays here (step 10 is left).
  - `MD/patch/<KEY>/`: the develop version is in Fix, another Planned version is not.
  - Delete the folder when every Planned version is in Fix or the issue closed without a fix (Duplicate, Won't Fix). Delete `MD/review/<KEY>/` when the reviewed PR is merged or closed. Delete a draft once the issue is registered and assigned to someone else.
  - Move or delete at step 10, when a backport merges, or when the user asks to clean up MD. Resolved with an empty Fix: read the comments; closed without a fix means delete, a merged fix without Fix means in progress.
- `MD/<KEY>/` in cubrid-issue means `MD/patch/<KEY>/` once the folder has moved there: look in both. The review skills use `MD/review/<KEY>/`.

- Documents only in `issue/`, `engine-review/`, `tc-review/`, `backport-*/`. Nothing over a few MB there; byproducts go to `tmp/build`, `tmp/gh` or `tmp/run`, never loose in `tmp/`.
- Document names start with the step number that writes them, so `ls` shows the reading order. The highest number is the final text (what gets posted or pasted). Also allowed: `state.md` (progress log), `found.md` (bugs found along the way), `ci.md`, `tla/`. No other names; add a section to the step's file instead of a new file.
- A second PR reviewed under the same key gets its own subfolder: `MD/review/<KEY>/engine-review/pr<N>/`, `tc-review/pr<N>/`.
- Create a folder only when its first file is written. A backport with its own key gets its own `MD/<KEY>/`; note each key in the other's `state.md`.
- Before starting step 1 of any skill, look for `MD/review/<KEY>/engine-review/1_explain.md` or `MD/<KEY>/issue/1_investigate.md` (or `MD/patch/<KEY>/issue/`) and reuse it instead of reading the issue again.
- Worktrees go in the task folder: `MD/<KEY>/tmp/wt/<purpose>` (`MD/review/<KEY>/tmp/wt/<purpose>` for reviews, `MD/patch/<KEY>/tmp/wt/<version>` for backports), created with `git worktree add <path>` from the clone of that repo. Tasks never share a worktree, and the agents of one task read the task's worktrees and write only in their own `tmp/run/` folders. Search code only inside the worktree path you mean (`rg`/Grep skip `MD/` through `.git/info/exclude`; never `grep -r` from the clone root). Never run `git clean -x` in the engine clone (it would delete `MD/`). Before deleting a task folder, run `git worktree remove --force <path>` for each of its worktrees (or `git worktree prune` afterwards) in each repo.
- Session scratchpad: only throwaway scripts of the current session. Deliverables go to MD.
- Overwrite drafts in place; no `_v2` files.
- TC drafts go to `issue/6_tests/` first. Commit to a TC PR branch only when the user names it.
