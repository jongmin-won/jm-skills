# 9 Merge

1. Check approval per reviewer: latest state of each reviewer in `gh pr view <N> --json reviews`. Do not rely on `reviewDecision`.
2. Check CI. Report failures; analyze only if the user asks (CI rules).
3. Order: TC PR first, engine PR second.
4. `9_squash.md` (the user merges by hand): squash title `[CBRD-<n>] <description> (#<PR>)` and body draft.

Done when: per-reviewer approval table and `9_squash.md` exist. Never merge; the user reads `9_squash.md` and merges.
