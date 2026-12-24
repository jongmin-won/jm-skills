# Review

## Engine PR review (on request, proceed without asking)

1. Scope: `gh pr view/diff <PR>`, the Jira issue, and the PR's existing comments (bots and people) first, to avoid duplicates.
2. Baseline is the PR's merge-base, never an old fixed install. Worktrees for head and merge-base, each built with its own prefix (build rules).
3. Run agents per lens in parallel: a repro agent (real csql, own DB name and `CUBRID_DATABASES`), code review agents (behavior equivalence, error paths and resources, query/privilege semantics, TC answer changes), and a verdict on each bot finding (right / wrong / unreproduced).
4. Report `MD/review/<KEY>/engine-review/3_report.md`: (1) defects reproduced in SQL (2) code-level suspicions, "소스 분석, 미재현" (3) bot verdicts (4) legacy defects also on base.
5. Posting and approve only after user approval.

## Line comment format

One finding per comment. Review body empty or one line. Korean.

```
## [결함] <무엇이 잘못되는지 한 문장>

### 문제
<어떤 조건에서 어떤 결과가 나오는지 1~3문장>

### 재현
​```sql
-- PR: <PR 결과>
-- 기대: <기대 결과>
​```

### 원인
<함수 이름과 짧은 설명. 줄 번호 링크 없이. 걸 줄은 초안의 검토용 메모에만>
```

- Labels: `[결함]` reproduced in SQL only, `[제안]` unclear but worth changing, `[질문]` genuine questions only, `[코드 품질]` (2–3 lines), `[성능저하]` results are right but slower than base: only with a measurement table (release build, base and head hashes, data size, method: runs, warm-up dropped, median, repeats). Do not tag titles with jargon like "비차단". If it matters that the finding does not block the merge, say so in plain words in the body.
- Write drafts readably and with evidence: one sentence per line, repro parts labeled with SQL comments (데이터, 대조, 문제 1~n) and develop/PR output under each, every claim backed by output or a measurement.
- Review findings with the user one by one first. Post only the survivors, only when the user says "올려줘".
- Repro is copy-paste runnable from the csql connect line. Head and base hashes side by side, with build mode and conf.
- No numbered lists like `**[1]** ... **[10]**`.

## Replies when applying review

- "<커밋>에서 수정했습니다." + 1–2 lines on what changed. If fixed again: "다시 수정했습니다", with one parenthesized line on why the earlier fix fell short.
- Attach repro/result lists only when the reviewer asks or disputes.
- When declining a TC request, use `(중복 TC 방지)` only if another TC file has a similar case, and name that file.
- Keep existing issue tags in comments and intentional blank lines even if review flags them.

## TC review

- The yardstick is the TC repo rulebook, read from the TC PR base branch every review.
  - cubrid-testcases: `sql/rules/test-perspectives.md`, `sql/rules/writing-rules.md`, `medium/rules/*`
  - cubrid-testcases-private-ex: `shell/rules/test-perspectives.md`, `shell/rules/writing-rules.md`
- Run the TC on the pre-fix and post-fix engines to see which cases catch the bug: csql first, CTP if csql cannot settle it (`cubrid-tc-review/checks.md`).
- New TCs are the main focus: do they pass through the engine PR's changed path, and would they fail before the fix.
- Changed existing TCs: each answer change is explained by the engine change (spec, arithmetic) and is not a weakened check; grep the three TC repos for missing updates.

## Repeated rounds for risky engine changes

- `cubrid-issue` steps 3 and 5 always use rounds (at least 5 agents, done after 3 consecutive passes; see those step files). Large changes use the prototype track of step 3.
- Storage/recovery-level risky changes: the stricter rule below. Ask before using it for PR reviews elsewhere.
- One round = several fresh agents with different lenses (full static review, recovery/log/concurrency, random SQL vs develop, fault injection, TLA+, new-condition attacks). Round passes if none finds a problem.
- Done after 10 consecutive passes. A reproduced defect or regression vs develop resets to 0. Unreproduced suspicions, trivial cleanups and legacy defects also in develop are recorded and still count.

## CI failures (when the user gives a CI link or PR)

Answer: why it failed, is it my regression, do I need to merge develop, what to do to merge. Write to `MD/<KEY>/issue/ci.md`.

1. Pin the PR head SHA. Collect failures per suite (`gh run view <id> --log-failed`, result artifacts).
2. Baseline: does the same TC fail on the merge-base or a recent develop nightly?
3. Per failure, relation to the PR: direct (path or answer the PR changed) / possible / unrelated (fails on develop too, or another PR caused it: name it) / unknown (say what would decide it).
4. Confirm direct/possible by running just that TC locally (shell via the pkill-free CTP copy).
5. Actions:
   - If only a TC that develop already fixed fails, bring just that TC change into `tc/pr-<N>` and `/run rerun <run id>`. Never merge all of TC develop (answers for a newer engine come along and fail).
   - If a full sync is needed, bring the engine branch and both TC branches (cubrid-testcases, private-ex) to develop together and `/run all`.
   - Otherwise: engine fix or answer update. `/run` only after approval.

| TC | suite | 관계 | 근거 | 조치 |
