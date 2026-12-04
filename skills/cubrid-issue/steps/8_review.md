# 8 Apply review

Read `~/.claude/skills/cubrid-issue/PITFALLS.md` first.

1. Collect every comment on the engine and TC PRs (people and bots): `gh api repos/<repo>/pulls/<N>/comments`, review bodies.
2. Judge all before fixing any: correct (reproduced) / correct (by source) / wrong (with counter-evidence) / unclear. If anything is unclear, draft the question before fixing.
3. In `8_review.md`, per comment: verdict, planned change, reply draft.
4. After fixing, re-run the affected `5_verify.md` rows. If the reviewer found a defect class we missed, propose a `PITFALLS.md` line.
5. Reply format in the review rules (03-review, already in context): "<커밋>에서 수정했습니다." + 1–2 lines.
6. Keep existing issue tags and intentional blank lines even if a reviewer flags them.

Done when: every comment has a verdict and reply draft, and the fix diff was shown. On "반영": commit, push, update PR title/body if the change affects them. Post replies only after the user approves them.
