# 5 Local verify

Goal: a reviewer in another session or agent finds no defect.

**This step runs on its own.** Build, run, spawn agents, fix defects caused by the change, and re-verify without asking. Stop and ask only when (a) a fix would change the agreed design, (b) the same row still fails after 3 fix attempts, or (c) the defect is not caused by this change (legacy or another PR: record it, do not fix). Never commit or push here; that waits for "반영". Build what you need yourself (build rules); the final state is verified on both release and debug.

If `5_verify.md` is missing, create it first: `| # | 확인할 것 | 출처 | 방법 | 결과 |`, with E rows per Expected Result, D rows per design decision, R rows per changed existing path.
If the PR is already merged, ask whether to verify anyway; then compare `merge^1` against `merge` instead of merge-base against head. Read `~/.claude/skills/cubrid-issue/PITFALLS.md` first.

## Tool check first

Run `~/.claude/skills/cubrid-issue/scripts/check_tools.sh verify` before picking tools. Do not stop for a missing tool: use the fallback (another tool or skip) and keep going. In the final report, list each missing tool you would have picked: what it would have checked for this issue and the install hint. Never install anything during this step. Record skipped tools and why under `5_verify.md`.

## Pick tools per issue

Baseline (usually run):

| Tool | When | How |
|---|---|---|
| Differential SQL | always | same script on develop (merge-base) and PR builds; counts as evidence only if the target path is shown to run: `SHOW TRACE` for server paths, a probe log or valgrind/ASan stack for client paths |
| Red-green | always | in a separate worktree with the fix reverted (never revert in the working branch), the repro and TC must fail |
| Static analysis | C/C++ changes | changed files only (cppcheck, clang-tidy, whichever exists); if neither, skip and rely on CI cppcheck |
| ASan+UBSan | memory/lifetime changes | separate build dir and prefix: `./build.sh -m debug -b <asan build dir> -p <scratch prefix> -c "-DCMAKE_C_FLAGS=-fsanitize=address,undefined -DCMAKE_CXX_FLAGS=-fsanitize=address,undefined" build` (no spaces inside a value: build.sh splits on spaces; not yet tried, check the compile line keeps the project flags), server conf `use_system_malloc=yes` |
| gcov | new branches | `./build.sh -m coverage build`; were the changed lines executed |
| Multi-lens agents | always | lenses: behavior equivalence, error paths and resources, query/privilege semantics, concurrency. Count by diff size: <50 lines 1 agent, 50–200 lines 2, >200 lines or storage/recovery 3. Finish with one cross review by a different model family if its CLI exists (`codex`, `gemini`), otherwise a fresh agent on another Claude model |

Add when the issue calls for it: TSan (locks, shared state), fault injection (recovery, error paths), SQLancer-style TLP/NoREC (optimizer results), valgrind (leaks). Do not run everything. Under `5_verify.md`, one line per tool: chosen or not, and why.

## Rules

- Repeat nondeterministic results N times. For parallel, confirm workers > 1.
- Only reproduced findings are defects. Unreproduced suspicions go in a separate "소스 분석, 미재현" list.
- Also check what CI misses: license header, include order, `file:line` inside comments, comment rules.
- Each agent gets its own DB name, install and `CUBRID_DATABASES`. Start/stop servers only with cubrid utilities, and stop what you started.

## Stop rule

Done when every `5_verify.md` row passes and the final cross review finds nothing new. On a defect: fix, re-run that row and the cross review.
For risky changes, follow the verification plan agreed in step 3's `3_design.md`. If a risk shows up that step 3 did not foresee, stop and discuss it.

## Final report

One message in Korean: `5_verify.md` summary (rows passed, tools used/skipped), then each defect found and fixed during the loop, SQL-first as below, with the fix diff. Then legacy/other-PR defects recorded but not fixed. Then wait for "반영".

## Reporting a defect (SQL first)

1. One-line symptom.
2. SQL that runs as is: setup, statement, `-- PR:` actual, `-- 기대:` expected, develop result, build mode and conf.
3. Code walk, one block per step: location, the lines, what the repro values do there. Pause after each block for questions.

If SQL cannot show it (race, crash-only, internal state), say so and give the closest observable (probe log, gdb backtrace).

Done when: every result cell in `5_verify.md` is filled with the command and output location; throwaway DBs and installs created in this step are deleted. Older artifacts in the folder: list them and ask.
