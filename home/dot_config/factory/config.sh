# factory configuration: sourced by ~/.local/bin/factory (bash).

# ── Repositories ─────────────────────────────────────────────────────────────
# Short name → checkout path. The short name is what you type: `factory dispatch station 2216`.
declare -gA FACTORY_REPO_PATH=(
  [station]="$HOME/Documents/projects/development/station"
  [station-bot]="$HOME/Documents/projects/development/station-bot"
)

# Dependency install, run in a fresh worktree before the agent starts.
declare -gA FACTORY_REPO_INSTALL=(
  [station]="pnpm install --frozen-lockfile"
  [station-bot]="npm ci"
)

# The gate: what must pass before a PR is opened. Goes into the brief verbatim.
declare -gA FACTORY_REPO_GATE=(
  [station]="pnpm lint && pnpm typecheck && pnpm test"
  [station-bot]="npm run lint && npm run typecheck && npm test"
)

# Extra gate guidance, shown under the gate in the brief.
declare -gA FACTORY_REPO_GATE_NOTES=(
  [station]="If you touch backend endpoints, entities or migrations, also run the e2e suite. It shares one database with every other worktree, so always run it under the lock: \`flock /tmp/station-e2e.lock pnpm --filter backend test:e2e\` (needs \`docker compose up -d database redis\` from the main checkout; if either is down, say so instead of treating its failures as yours)."
  [station-bot]="If you touch database code or migrations, also run \`flock /tmp/station-bot-integration.lock npm run test:integration\`."
)

# Untracked files copied from the main checkout into each worktree (relative paths).
declare -gA FACTORY_REPO_COPY=(
  [station]="backend/.env"
  [station-bot]=".env"
)

# Naming is the same in every repo (station's convention):
# branch feature/ISSUE-<n>, conventional-commit PR title, body starting "Closes #<n>".
FACTORY_BRANCH_PATTERN="feature/ISSUE-{n}"

# Project board per repo, as owner/number: dispatch moves the ticket to In Progress and its
# PR to In Review. Leave a repo out to skip it.
declare -gA FACTORY_BOARD=(
  [station]="Presstronic/6"
  [station-bot]="Presstronic/1"
)

# ── Agents ───────────────────────────────────────────────────────────────────
# Arguments passed to each agent's CLI when it starts in its pane.
declare -gA FACTORY_AGENT_ARGS=(
  # The sandbox is the guardrail (owner's decisions, 2026-12-16): writes confined to the
  # worktree, network on so tests (sockets, Redis, Postgres), git push and gh work, and
  # Codex never asks; anything the sandbox blocks fails and Codex works around it or
  # reports BLOCKED. The pnpm package store is writable too, so dependency changes install.
  [codex]="--sandbox workspace-write --ask-for-approval never -c sandbox_workspace_write.network_access=true -c check_for_update_on_startup=false -c sandbox_workspace_write.writable_roots=[\"$HOME/.local/share/pnpm/store\"]"
  # Thinking low (owner, 2026-12-16): at ~18 tok/s, medium thinking spent most of a
  # 4-hour job reasoning, and filled the context so it compacted every ~20 minutes.
  [pi]="--model local-llama/qwen3.8-27b --thinking low"
  [claude]="--permission-mode auto"
)

# Token use (owner, 2026-12-17). Claude builders run on Sonnet; use --model opus for
# cross-repo, security and design work. Reviewers keep their CLI's default model.
FACTORY_CLAUDE_BUILD_MODEL="sonnet"
# Claude builders at work at once (building or fixing, not paused); 0 = no limit.
FACTORY_MAX_CLAUDE_BUILDERS=2

# Who reviews whose PR (never the builder itself). `factory watch` starts the review
# when the builder reports its PR, hands the findings back to the builder, and stops
# once the builder reports READY. The owner merges.
declare -gA FACTORY_REVIEWER=(
  [codex]=claude
  [pi]=claude
  [claude]=codex
)

# Played with the "PR ready to merge" popup, so it stands apart from herdr's own sounds.
FACTORY_READY_SOUND="/usr/share/sounds/freedesktop/stereo/complete.oga"
# Played when a job needs the owner (blocked, a question, stuck), whether or not herdr shows its popup.
FACTORY_ATTENTION_SOUND="/usr/share/sounds/freedesktop/stereo/dialog-warning.oga"

# Minutes a builder may go without a new commit before `factory watch` alerts the owner
# (attention sound, STALLED in status). 0 turns it off.
FACTORY_STALL_MINUTES=60

# The local model behind Pi. Checked before every Pi dispatch.
FACTORY_LOCAL_LLM_URL="http://192.168.86.20:18080"
