# 7 Review request

Output: `MD/<KEY>/issue/7_review_request.txt`. The user posts it on Teams.

Long messages get the TC review skipped: links first (bare links, nothing after them; label each TC link sql-TC or shell-TC and drop the line of a repo with no TC change), summary 2–3 lines, one line on what to check in the TC.

```
코드 리뷰 부탁드립니다.
[CBRD-xxxxx] <이슈 제목 요약>

엔진: <PR 링크>
sql-TC: <cubrid-testcases TC PR 링크>
shell-TC: <cubrid-testcases-private-ex TC PR 링크>

<무엇이 문제였고 무엇을 고쳤는지 1~2줄>
<관련 이슈와의 차이 1줄, 필요할 때만>
TC 는 <무엇을 검사하는지 한 줄> 확인 부탁드립니다.
```

Done when: `7_review_request.txt` exists.
