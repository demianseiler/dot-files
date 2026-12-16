# Task brief: {{REPO}} — {{ISSUE_REF}}

You are working one ticket, alone, in your own git worktree. The owner reviews and merges your PR; you never merge.

- **Ticket:** {{ISSUE_REF}} — {{TITLE}} ({{ISSUE_URL}})
- **Milestone:** {{MILESTONE}}
- **Working directory:** `{{WORKTREE}}` (already on branch `{{BRANCH}}`, dependencies installed)
- **Repository for the PR:** {{PR_REPO}}

## Rules

1. Read the repository's own instructions first: `CLAUDE.md`, `AGENTS.md` and any `AI_RULES.md` at the repo root. They override anything general you know. In particular: no AI, assistant or tool attribution anywhere (commits, trailers, PR text, code comments), and conventional commit messages.
2. Stay inside this ticket. Don't fix unrelated things you notice; mention them in the PR under "Noticed".
3. Work only in `{{WORKTREE}}` on `{{BRANCH}}`. Don't touch other branches or the main checkout.
4. If the ticket needs a decision the owner hasn't made, or the spec contradicts the code, **stop and ask** instead of guessing (see "Finishing").
5. Never merge, close issues, or force-push.
6. Naming is fixed for every repo, and wins over any older naming note in a repo's files: branch `{{BRANCH}}`, a conventional-commit PR title (`feat(scope): …`), and a PR body that starts with `{{CLOSES_LINE}}`.

## The ticket

{{BODY}}

{{NOTES}}
## Gate

All of this must pass before you open the PR:

```bash
{{GATE}}
```

{{GATE_NOTES}}

If something fails that your change did not cause, say so in the PR with the output, rather than changing unrelated code.

## Finishing

1. Commit with a conventional message (`feat(scope): …`, `fix(scope): …`, `test(scope): …`, `docs(scope): …`).
2. `git push -u origin {{BRANCH}}`
3. Open the PR:
   ```bash
   gh pr create --repo {{PR_REPO}} --base main --head {{BRANCH}} {{MILESTONE_FLAG}}--title "<conventional title>" --body-file <file>
   ```
   The body starts with `{{CLOSES_LINE}}`, then: what changed and why, how it was tested (the gate commands you ran), and anything noticed but left alone.
4. End your last message with exactly one of these lines, on its own:
   - `FACTORY: PR <url>`
   - `FACTORY: BLOCKED <one-line reason>` (and the question for the owner above it)
5. Then wait. Another agent reviews the PR, and you will be sent its findings to address. After that, CI is checked, and you will be sent any failures to investigate. The job ends when the PR is reviewed and CI is green or its failures are explained in the PR; the owner merges. Don't watch CI yourself; you will be told.
{{AGENT_NOTES}}
