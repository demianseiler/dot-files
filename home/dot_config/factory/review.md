# Review: {{PR_REPO}} #{{PR}} — {{PR_TITLE}}

Review this pull request: {{PR_URL}}. You are reviewing someone else's work. The owner decides what happens next.

- Read the repository's `CLAUDE.md` / `AGENTS.md` first; their rules are part of the review.
- Get the diff with `gh pr diff {{PR}} --repo {{PR_REPO}}` and the ticket it closes with `gh pr view {{PR}} --repo {{PR_REPO}}`. The PR branch is checked out in `{{WORKTREE}}` if you need to read around the change or run tests.
- Check: does it do what the ticket asks; correctness bugs; missing tests; security (tenancy, permissions, injection); the repo's own rules (migrations registered, route prefixes, naming, no AI attribution).
- Report only findings you can point to: file, line, what goes wrong, and when. No style nits unless the repo's rules require them.

**Do not** change code, push, comment on the PR or approve it. Write your findings, most severe first, to `{{FINDINGS}}` (Markdown, one numbered section per finding: file and line, what goes wrong, a suggested fix). The PR's author will be handed that file. If there are no findings, write "No findings." to it. Then end your message here with exactly one line:

- `FACTORY: REVIEW <n> findings`
