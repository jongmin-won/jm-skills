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
| Review rounds | always | see "Review rounds" below |

Add when the issue calls for it: TSan (locks, shared state), fault injection (recovery, error paths), SQLancer-style TLP/NoREC (optimizer results), valgrind (leaks). Do not run everything. Under `5_verify.md`, one line per tool: chosen or not, and why.

## Review rounds

- One round = at least 5 fresh agents on the final diff, each with a different lens: behavior equivalence with develop, error paths and resources, query/privilege semantics, bypass/attack, performance, concurrency when relevant, and same-transaction sequences with autocommit off (an earlier statement's state, revert, retry after a refusal, multi-statement or multi-pair forms). At least one runs on a different model family if its CLI exists (`codex`, `gemini`), otherwise on another Claude model.
- Each agent gets the code and the spec, not your conclusion, and may run SQL on its own DB. Agents use tools that fit the issue (differential SQL, TLA+, ASan, valgrind, fault injection, random SQL vs develop).
- A round passes when no agent finds a reproduced defect. A reproduced defect or regression vs develop: fix, re-run the affected rows, reset the count to 0. If the fix changes the agreed design, stop, agree it with the user, update `3_design.md`, run design rounds (step 3) again from 0, then re-run the `5_verify.md` rows and restart these rounds from 0. Unreproduced suspicions, trivial cleanups and legacy defects are recorded and still count. So do doc fixes that leave the code and results unchanged (a wrong example, a missing `5_verify.md` row): add the row, run it, and record it.
- Done after 3 consecutive passing rounds. Use fresh agents and vary the lenses each round. Record each round (agents, models, lenses, tools, findings) in `5_verify.md`.

### Keeping rounds running

Rounds run unattended. Nothing in them may wait on the user.
- Write one shared brief file per issue (spec, out-of-scope items, accepted changes, installs, rules) and give each agent its path, so a restarted or new agent starts from the same state. The brief carries the folder rules for agents: builds install under `MD/<KEY>/tmp/build/<short name>` (never `~/CUBRID_*`), install copies, DBs and outputs stay in the agent's own folder, agents read code only in the task's worktrees `MD/<KEY>/tmp/wt/<purpose>` (never `grep -r` from the clone root) and make no worktree of their own unless the brief names one, and the agent deletes what it made before writing DONE.
- Each agent works only in its own folder (`MD/<KEY>/tmp/run/rounds/<round><agent>/`) with its own DB names and `CUBRID_DATABASES`. Standalone mode unless the lens needs a server; then its own install copy and ports.
- Agents clean up themselves without asking anyone: `cubrid deletedb` their DBs and delete large outputs at the end, keeping SQL and short summaries. They never touch other folders, never kill processes (own shells included), never start shared servers.
- Before each round check `df -h` and `free -g`. Do not start a round with a build or measurement running, or when free memory or disk is low; never run two builds at once.
- The server is shared, so memory goes into every agent brief (rounds, prototypes, any long agent), word for word:
  - Before each build, server start or test batch run `free -g`. Below 25 GB available, or swap nearly full, do not start: write it in `progress.log`, stop your own servers with the utilities and report.
  - java `-Xmx512m`, TLC `-Xmx2g`, a size check before a script loads a file. Never read a whole log; read its tail.
  - Check your own processes during a run (`ps -u $USER -o pid,rss,etime,args --sort=-rss`). A test client over 2 GB is a bug: end that client and find out why. `cub_*` processes are stopped only with the utilities.
  - Do not run a build while a test or a measurement runs. At the end stop every server you started, check that nothing is left, and write the lowest available memory you saw in the report.
- The lead checks `free -g` before starting an agent and at every progress check, and starts no second heavy agent while one builds or measures.
- Agents never wait on anyone: no questions, no approval requests. Every command is non-interactive and bounded: `< /dev/null`, `timeout <sec>` on each csql or script, no foreground sleep. When blocked, an agent writes the blocker into its report and finishes.
- Keep every agent tool call free of permission prompts, since one prompt stalls the round until the user answers: no shell function definitions, no `for`/`sed -i` loops, no nested quotes or braces (`${X:-{0\}}`) in a Bash call. Longer shell goes into a script written with the Write tool in the agent's own folder and runs as one `bash <file>`; config and model files are written with Write/Edit, not sed. Put this rule in the shared brief.
- Each agent appends a line to `<its folder>/progress.log` at each step and writes `<its folder>/DONE` (with its verdict) as its last action, after cleanup.
- Long runs (builds, benchmarks, random SQL) go to background commands with their output in a file.
- Watchdog: when a round starts, run `~/.claude/skills/cubrid-issue/scripts/round_watchdog.sh <rounds dir> <agent tags> -- 20` as a background command. It exits, and so wakes the main session, when all agents wrote DONE, when an agent's folder has had no file change for 20 minutes, or when free memory or disk is low. On each exit act, then start it again for the agents still running.
- A stale or failed agent: read its `progress.log` and what it left. If its last command is hung, record it and start a fresh agent with the same lens and brief. Never kill CUBRID processes; stop servers only with cubrid utilities. Do not wait for the user.
- After each round: read every report, record the round in `5_verify.md`, delete what the agents left behind that is not needed, append a `5 wip` line to `state.md` (round number, pass count, next lens set), then start the next round at once.
- If the session is interrupted, resume from `state.md` and the round table; never restart the count unless a defect was fixed.

### Keeping token use down

Each agent rereads large sources and the design, and its report comes back into the main context, so rounds use tokens fast.
- Short reports: the agent writes its full findings to `<its folder>/findings.md` and returns only a verdict line, the defects and decisions needed (one or two lines each), and that file's path. The main session reads the file only for a defect or decision.
- Models: run most round agents on Sonnet. Keep Opus for one or two lenses that need deep source tracing (control flow across files, memory lifetime, concurrency).
- Fixes once per round: collect every finding and user decision of the round, then give them to one fix agent in one brief. Do not send follow-up fix requests for the same round.
- Do not re-summarize a finished agent when its completion notice repeats its report.

## Rules

- Repeat nondeterministic results N times. For parallel, confirm workers > 1.
- Only reproduced findings are defects. Unreproduced suspicions go in a separate "소스 분석, 미재현" list.
- Also check what CI misses: license header, include order, `file:line` inside comments, comment rules.
- Each agent gets its own DB name, install and `CUBRID_DATABASES`. Start/stop servers only with cubrid utilities, and stop what you started.

## Stop rule

Done when every `5_verify.md` row passes and 3 consecutive review rounds pass. On a defect: fix, re-run that row, and restart the round count.
For risky changes, follow the verification plan agreed in step 3's `3_design.md`. If a risk shows up that step 3 did not foresee, stop and discuss it.

## Final report

One message in Korean: `5_verify.md` summary (rows passed, tools used/skipped), then each defect found and fixed during the loop, SQL-first as below, with the fix diff. Then legacy/other-PR defects recorded but not fixed. Then wait for "반영".

## Reporting a defect (SQL first)

1. One-line symptom.
2. SQL that runs as is: setup, statement, `-- PR:` actual, `-- 기대:` expected, develop result, build mode and conf.
3. Code walk, one block per step: location, the lines, what the repro values do there. Pause after each block for questions.

If SQL cannot show it (race, crash-only, internal state), say so and give the closest observable (probe log, gdb backtrace).

Done when: every result cell in `5_verify.md` is filled with the command and output location; throwaway DBs and installs created in this step are deleted. Older artifacts in the folder: list them and ask.
