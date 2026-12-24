# 3 Design

Output: `MD/<KEY>/issue/3_design.md`, `5_verify.md`, `tla/` if used

1. Write 2–3 fix options: where it changes, pros, risks, performance impact. Avoid proposing optimization fallbacks.
2. Recommend one, with the reason.
3. Choose the mode: the prototype track (below) for a large change, document review only for the rest. Tell the user which one and why.
4. Design review rounds (always, before asking the user to agree):
   - One round = at least 5 fresh agents, each with a different lens (correctness of the rule, bypass/attack, existing paths and compatibility, performance, error paths and resources, concurrency when relevant), at least one on a different model. Give them the design and the code, not your conclusion.
   - Add tools that fit the issue: TLA+ (below), other-DBMS comparison, a quick prototype or probe on a debug build.
   - A round passes when no agent finds a design flaw backed by SQL, a model counterexample or a code path. A real flaw: fix the design and reset the count to 0. Unreproduced suspicions and legacy defects are recorded and still count.
   - A design flaw is a finding that changes what the implementer does or what results come out: rules, steps or decisions that contradict each other or read two ways for one input; following the steps gives values or errors that differ from the stated rule; a possible overflow, out-of-bounds read, crash or leak; a change from develop (results or TC answers) that no rule, scope item or decision explains; a gap where the implementer would have to decide alone. Put this list in the round brief, and say that the example tables are samples, so a change that is missing from them but follows from the rules is not a flaw.
   - Doc fixes that leave the implementation unchanged are not flaws: a wrong example format, a missing or misdirected `5_verify.md` row, a wording fix. Fix them, record them in the round's row as "문서 보완", and count the round as passed. If you are unsure, ask whether the step text would make the code different. Yes means a flaw.
   - Done after 3 consecutive passing rounds. Record each round (agents, lenses, tools, findings) in `3_design.md`.
   - Run them like the step 5 rounds ("Keeping rounds running" and "Keeping token use down" in `steps/5_verify.md`): shared brief file with the same folder rules (builds and worktrees under `MD/<KEY>/tmp/`, code read only in the named worktrees), own folder per agent, self-cleanup without asking, non-interactive bounded commands, progress.log and DONE per agent, the watchdog script, disk and memory check per round, restart stalled agents, a `3 wip` line in `state.md` per round.
5. Use TLA+ when concurrency, resource ownership or state transitions are the core.
   - Run `~/.claude/skills/cubrid-issue/scripts/check_tools.sh design` first. If java or the jar is missing, tell the user and ask before downloading. Models in `tla/`.
   - One mutant per claim: plugging in the pre-fix behavior must violate it. If not, the model cannot see that claim.
6. Risk check: if the change touches storage, recovery, logging, locking, page/latch handling, or on-disk format, say so and agree with the user now on how to fix and how to verify it (extra tools, TLA+, fault injection, more agents or rounds, stop rule). Write the agreed plan in `3_design.md`; step 5 follows it.
7. Build the `5_verify.md` table; one row = one thing step 5 checks.

```
| # | 확인할 것 | 출처 | 방법 | 결과 |
|---|---|---|---|---|
| E1 | <Expected Result 하나> | jira | 재현 SQL, PR vs develop | |
| D1 | <설계 결정 하나의 불변식> | design | 차등 SQL / ASan / TLA+ | |
| R1 | <바뀌는 기존 경로의 동작 유지> | diff | 회귀 SQL, 기존 TC | |
```

   - E row per Expected Result, D row per design decision, R row per changed existing path.
   - Pick methods from the step 5 tool list that fit this issue.

## Prototype track (large changes)

Reading a design does not find what running it finds. Switch to this track when any of these holds:
- The change is large from the start: several modules, client and server together, or a spec change.
- The round count was reset to 0 by a real flaw 5 times.
- The design has not passed after one day of rounds.

1. Write the rules short: each rule, where it goes, and why. List as SQL the orders that must be blocked or fixed, and what works today and must keep working. When rewriting a design shorter, check it line by line against the old one and the decision table, so that nothing decided is lost.
2. Split the change into sections that can be built and tested alone (for example server, comparison, views and triggers). Agree the split with the user.
3. Build the prototype section by section in its own worktree, without commits. A section is done when it builds and its tests pass next to develop. Then start the next one. The agent brief carries the memory rules of step 5 ("Keeping rounds running").
4. When all sections are in, run every test again on the whole, plus request counts against develop. Read the prototype code against the rules yourself, and open the result files instead of trusting the report.
5. Run the design review rounds of item 4 on the design and the prototype together. The count starts here.
6. After 3 consecutive passing rounds, go to step 4 and implement on the latest upstream/develop. Then step 5 runs its own 3 rounds.

When a test or a round fails:
- Do not patch the prototype. Judge in the code whether it is a real flaw and which rule it belongs to. Fix that rule: change it, remove it or apply it to a missed place. A new rule comes last. Then reread the whole design.
- Only a slip in carrying a rule over to code (typo, compile error, a place that does not follow the written rule) is fixed in place, and recorded.
- Run the remaining tests on the old prototype first and collect every flaw. Then rebuild once, from the first section the changed rules touch. Earlier sections stay if their tests pass again.
- An agent's finding is a report and its fix is a suggestion. Decide both from the code.
- Ask the user, with SQL and a recommendation, when a result would differ from develop, the scope would change, or a decision of the user would be reversed.

Done when: `3_design.md` has options, the recommendation and 3 consecutive passing review rounds; `5_verify.md` table exists.
