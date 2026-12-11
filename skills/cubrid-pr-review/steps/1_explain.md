# 1 Explain

Output: `MD/<KEY>/engine-review/1_explain.md`, plus `MD/<KEY>/engine-review/1_explain.html` when a picture helps. Never post either to GitHub or Jira.
Goal: the user, who has many issues and finds AI-written issue text hard to read, can say in their own words what this PR does.

1. Read the Jira issue (REST), the PR body, the diff file list, and existing review comments.
   - Show the PR in the user's tool: in the main clone, check for uncommitted changes (report them, do not stash silently), note the current branch in `state.md`, then `git switch --detach <merge-base>` and `git diff <merge-base> pr<N> | git apply`. The PR now shows as local changes. Never commit there. When the review ends, `git checkout . && git clean -fd` on those paths only and switch back to the noted branch.
2. Write `1_explain.md` in plain Korean, short sentences, in this order:

```
## 한 줄 요약        무엇이 문제였고 무엇을 바꾸는지
## 전과 후            SQL 예시 하나 이상: develop 결과 vs PR 결과 (실행해서 확인한 값이면 표시, 아니면 "예상")
## 어떻게 동작하나    구조 그림 (mermaid sequence 또는 flowchart): 누가 누구를 부르고 어디서 판정하는지
## 바뀐 코드          파일 묶음별 한 줄 (판정, 경로, 정리, TC)
## PR 이 주장하는 것   본문의 약속을 하나씩 (2단계 2_verify.md 의 행이 된다)
## 용어               처음 보는 말만
## 아직 모르는 것      읽어서 확인 못 한 것
```

3. Picture: if the flow has more than one process, a state change, or more than ~5 decision points, also make an eli5-style HTML page (big pictures, few words) at `1_explain.html`, following the `/eli5` skill's style. Publish it as a private claude.ai artifact (artifact publish tool, from the file) and give the user the link; a `localhost` or file path does not open on the user's side. On a later change republish to the same artifact so the link stays. Record the link in `state.md`.
4. Mark ①②③ on the diagram where the design has limits or risks and list them under the diagram, as reviewers do (these feed step 2).

Done when: `1_explain.md` exists. Tell the user in 3 lines what the PR does, point to the file, and wait for questions. Start phase 2 only when the user says so.
