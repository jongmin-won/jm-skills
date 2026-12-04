# 10 Close

Output: Jira change list and `MD/<KEY>/issue/qa_comment.txt`. The user applies them.

1. Get the merge commit hashes per repo.
2. Jira change list (the user applies it by hand): Fix Version/s = merged version. Status and other Planned lines (backports) are the user's call; do not propose them.
3. QA comment draft.

Full form:

```
develop 에 머지했습니다.

||구분||PR||커밋||
|엔진|CUBRID/cubrid#<N>|<hash>|
|sql|CUBRID/cubrid-testcases#<N>|<hash>|
|shell|CUBRID/cubrid-testcases-private-ex#<N>|<hash>|

<예외: 여전히 NOK 인 TC, 이 이슈와 무관하게 develop 에서 이미 실패하던 TC 와 그 원인 PR>
```

Short form (no exceptions): `develop 에 머지했습니다. sql TC 를 추가했습니다.`

4. List this issue's worktrees, installs and test DBs with `du -sh` and ask which to delete. Delete pure temp files without asking.

Done when: Jira change list and `10_qa_comment.txt` exist and leftovers were reported.
