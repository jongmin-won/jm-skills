# 7 Review request

Output: `MD/<KEY>/issue/review_request.txt`. The user posts it on Teams.

Long messages get the TC review skipped: links first, summary 2–3 lines, one line on what to check in the TC.

```
[리뷰 요청] CBRD-xxxxx <이슈 제목 요약>

엔진: <PR 링크> (커밋 N개, 묶음별로 나눔)
TC: <TC PR 링크> (<suite>, <case 수>, 실행 약 N분)

<무엇이 문제였고 무엇을 고쳤는지 1~2줄>
<관련 이슈와의 차이 1줄, 필요할 때만>
TC 는 <무엇을 검사하는지 한 줄> 확인 부탁드립니다.
```

Done when: `7_review_request.txt` exists.
