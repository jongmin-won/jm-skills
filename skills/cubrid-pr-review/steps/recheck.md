# Re-check (author pushed fixes, or resuming)

1. Read `state.md`, `review.md`, `comments.md`. Find the head reviewed last time.
2. `git range-diff <old base>..<old head> <new base>..<new head>` to see what changed.
3. For each earlier finding: re-run its SQL on the new head. Verdict fixed / not fixed / changed.
4. For the new commits only: run phase 2 with lenses that fit the new diff. Full re-review only if the new diff is large or rewrites the design.
5. Check the fix did not break a row that passed before (re-run those `verify.md` rows).
6. Update `review.md` with a dated section, draft replies in `comments.md` (fixed: one line; not fixed: why, with the SQL).

Done when: every earlier finding has a verdict and new commits are checked. **STOP** before posting.
