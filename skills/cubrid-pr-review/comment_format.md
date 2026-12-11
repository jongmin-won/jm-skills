# Line comment format

One finding per line comment. Review body empty or one line. Korean. No numbered lists like `**[1]** ... **[10]**`.

```
## [결함] <무엇이 잘못되는지 한 문장>

### 문제
<어떤 조건에서 어떤 결과가 나오는지 1~3문장>

### 재현
​```sql
<최소 SQL>
-- PR: <실제 출력>
-- 기대: <기대 출력>
​```

### 원인
<함수 이름과 짧은 설명. 줄 번호 링크는 넣지 않는다 (라인 코멘트가 이미 그 줄에 붙음). 코멘트를 걸 줄은 초안 위 검토용 메모에만 적는다>
```

Draft writing (model: `example_perf.md`):
- One sentence per line. Break the line after every `.`, and put a blank line between paragraphs. Use `-` bullets for parallel cases (develop vs PR, case 1~3).
- 문제 opens with the verdict in one line ("결과는 맞습니다." / "결과가 틀립니다."), then the condition, then develop vs PR as bullets.
- 재현 header line: base hash, head hash, build mode, conf, connect command. Inside the SQL block, mark each part with a comment line: `-- 데이터:`, `-- 대조:` (same query that behaves the same), `-- 문제 1:`, `-- 문제 2:`. Under each statement put `-- develop:` and `-- PR:` results as actually printed.
- Every claim has evidence in the comment: printed output, a plan line, or a measurement table. If something is inferred and not run, say "추론" in plain words.
- 원인: first what the PR intends and why it is right, then what that change also breaks. Function names only.
- 제안: one concrete change, phrased as a question ("…하면 어떨까요?"), plus the goal it should reach ("위 문제 1~3 이 대조와 같이 …"). If leaving it is acceptable, say what to add to the PR body instead.
- Plain words. No internal shorthand ("접힌다", "비차단", "tier"); describe what happens instead.
- Draft file `MD/<KEY>/engine-review/4_comments.md`: a 검토용 메모 block on top (line to attach each comment, raw measurement location), then one comment per `---`.

Labels:
- `[결함]`: reproduced in SQL on the PR head (base output beside it). Nothing else is a defect.
- `[제안]`: not reproducible or not clearly wrong, but worth changing (risk, unclear code, message, design). Say why and what to change.
- `[질문]`: a genuine question only, when you cannot tell the intent. Never a disguised defect or suggestion.
- `[코드 품질]`: duplication, comment mismatch, unused value. 2–3 lines, "사소하지만".
- `[성능저하]`: results are the same as base but the plan or time is worse. Required: `### 성능 측정` table (base vs head) measured on release builds, plus one line on the method (data size, runs, first run dropped, median, repeats). Without a measurement it is not `[성능저하]`.
- Do not tag titles with jargon like "비차단". If it matters that the finding does not block the merge, say so in plain words in the body.

Repro must be copy-paste runnable from the csql connect line: per-terminal steps, `--no-auto-commit`, conditions in one line. For an unfamiliar feature add a manual link and a 3–4 line summary.
Do not post unreproducible comment nitpicks or general DB behavior (upgrade deadlocks, locks kept on partial rollback).
