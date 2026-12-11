# 2 Review

Runs on its own once the user says to start. Stop only if a build fails for an environment reason or the PR head moves (then re-run on the new head).

1. Baseline: `git fetch upstream pull/<N>/head:pr<N> develop`; base = `git merge-base pr<N> upstream/develop`. Worktrees `MD/review/<KEY>/tmp/wt/head` and `MD/review/<KEY>/tmp/wt/base`, install prefixes `MD/review/<KEY>/tmp/build/head` and `MD/review/<KEY>/tmp/build/base`; build them one after the other (never in parallel, OOM risk) in one background command, each with its own prefix; confirm each by version string and a PR-specific string.
2. `2_verify.md` table: one row per PR claim (from `1_explain.md`), per ①②③ risk, and per changed existing path.

```
| # | 확인할 것 | 출처 | 방법 | base | head | 판정 |
```

   Always add one row for code style and quality (item 4, last lens).

3. Tools: run `~/.claude/skills/cubrid-issue/scripts/check_tools.sh verify`, pick what fits (differential SQL, ASan/valgrind for memory, TSan or TLA+ for concurrency and state, fault injection for recovery). Missing tools: use a fallback, note it.
4. Agents in parallel. Count by diff size: <50 lines 1, 50–200 lines 2, >200 lines or storage/recovery 3, plus one repro agent. Lenses: behavior equivalence, error paths and resources, query/privilege semantics, concurrency, TC answer changes, code style and quality. Code style and quality: run the formatter (`~/codestyle.sh`, fallback `.github/workflows/codestyle.sh`) on a copy of each changed `.c/.h/.cpp/.hpp/.ipp/.java` file and report only changes on the PR's lines; check names against what the code does, stale or wrong comments, duplicated or dead code, needless wrappers, and the module `AGENTS.md`. Report only what is worth a `[코드 품질]` comment; do not force nitpicks. Each agent: own DB name, install, `CUBRID_DATABASES`; servers only via cubrid utilities; reproduce before claiming.
5. Bot findings (greptile, codex): reproduce each, verdict right / wrong / unreproduced.
6. Every suspected defect: try to reproduce in SQL on head, run the same on base. Classify:
   - PR defect: fails on head, fine on base
   - legacy: same on base (record, not the PR's fault)
   - unreproduced: code reading only
7. One cross review at the end (different model family if its CLI exists, otherwise a fresh agent) on the findings, to knock out wrong ones.

Done when: every `2_verify.md` row has base, head and a verdict; each suspicion is classified.
