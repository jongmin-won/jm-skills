# 2 Jira draft

Output: `MD/<KEY>/issue/jira.txt`. The user registers it and fills the fields. Draft only.

Jira wiki markup, Korean, no `{{...}}` (rules/04-writing). Describe only what is wrong; no cause or fix (design may change it).

```
제목: <어떤 조건에서 무엇이 틀리는지 한 줄>

h3. Description
<증상 1~3문장>

h3. Test Build
<develop 커밋 해시, 빌드 모드>

h3. Repro
{code:sql}
<그대로 돌릴 수 있는 SQL>
{code}

h3. Expected Result
<기대 결과. 다른 DBMS 근거가 있으면 표>

h3. Actual Result
<실제 결과>
```

Field proposal (separate block at the end):

| Field | Proposed | Basis |
|---|---|---|
| Affects Version/s | first bad line (user picks the floor) | step 1 table |
| Planned Version(s) | lines to fix | agreed with user |
| Fix Version/s | empty until merged (step 10) | |

Attaching `3_design.md` / `5_verify.md` to Jira is the user's call. If asked, convert `3_design.md` and `5_verify.md` to Jira markup drafts.

Done when: `2_jira.txt` exists. Wait for the user to register it.
