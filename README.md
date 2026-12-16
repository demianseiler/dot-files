# dot-files

This repo is now a `chezmoi` source repo.

The actual `chezmoi` source root lives in [`home/`](./home) via [`.chezmoiroot`](./.chezmoiroot). That lets the repo keep normal project files like this README and bootstrap scripts at the top level without accidentally targeting `$HOME`.

## Install

Install `chezmoi` with your package manager:

- macOS: `brew install chezmoi`
- Arch: `sudo pacman -S chezmoi`
- Fedora: `sudo dnf install chezmoi`

Or use the helper script in this repo:

```bash
./scripts/bootstrap.sh
```

## Apply From This Checkout

From the repo root:

```bash
chezmoi -S "$PWD" diff
chezmoi -S "$PWD" apply
```

`-S "$PWD"` tells `chezmoi` to use this checkout as the source directory. `chezmoi` will then read [`.chezmoiroot`](./.chezmoiroot) and use `home/` as the managed source state.

## New Machine

After the repo is pushed, a new machine can be bootstrapped with:

```bash
chezmoi init --apply <repo-url>
```

Or by cloning this repo and running:

```bash
./scripts/bootstrap.sh
```

## Workflow

1. Edit files under `home/`.
2. Preview changes with `chezmoi -S "$PWD" diff`.
3. Apply changes with `chezmoi -S "$PWD" apply`.
4. Test the live config.
5. Commit and push.

This repo is the source of truth. Do not edit `~/.config/*` or `~/.tmux.conf` directly unless you are immediately bringing those changes back into `home/`.

## Notes

- Tmux plugins are no longer vendored in the repo. They are managed via [`.chezmoiexternal.toml`](./home/.chezmoiexternal.toml).
- The active managed targets are:
  - `~/.tmux.conf`
  - `~/.config/ghostty`
  - `~/.config/nvim`
  - `~/.config/starship.toml`
  - `~/.local/bin/factory` and `~/.config/factory` (see below)

## Template Data

This repo also defines normalized template data in [`.chezmoi.toml.tmpl`](./.chezmoi.toml.tmpl):

- `.platform.family`
  - `macos`
  - `linux`
- `.platform.variant`
  - `macos`
  - `arch`
  - `fedora`
  - fallback `linux`

This keeps templates readable. For example, the Ghostty config template uses:

```tmpl
{{ if eq .platform.family "macos" -}}
background-blur-radius = 15
{{ end -}}
```

And a distro-specific Linux template can use:

```tmpl
{{ if eq .platform.variant "arch" -}}
# Arch-only settings here
{{ else if eq .platform.variant "fedora" -}}
# Fedora-only settings here
{{ end -}}
```

To inspect the current resolved values on a machine, run:

```bash
chezmoi -S "$PWD" data
```

## factory

`factory` hands GitHub tickets to coding agents (Codex, Pi on the local model, Claude), each in its own herdr worktree, and tracks them until the PR is merged. Run it from a pane inside herdr.

```bash
factory health                                   # herdr, gh, agents, repos, local model
factory brief    station 2216 --agent pi         # print the brief, create nothing
factory dispatch station 2216 --agent pi         # worktree + install + agent + brief
factory dispatch station-bot 2218 --issue-repo station --agent claude   # ticket lives in another repo
factory review   station 2230 --agent codex      # a second agent reviews a PR, findings stay in its pane
factory status                                   # every job: agent state, progress, context, PR, last report
factory watch                                    # loop: PR → review by another agent → builder fixes → ready
factory clean    station-2216                    # after merge: remove worktree, branch and job
```

- Config: `~/.config/factory/config.sh` (repo paths, install and gate commands, agent arguments, local model URL). The brief and review templates sit beside it, plus `agent-<name>.md` for notes appended to one agent's briefs.
- Job state: `~/.local/state/factory/jobs/<job>/` (`job.json`, `brief.md`, `install.log`).
- Naming for new work in every repo: branch `feature/ISSUE-<n>`, conventional-commit PR title, body starting `Closes #<n>` (`Part of <owner/repo>#<n>` across repos).
- Pipeline: `factory watch` takes each job from PR to review (reviewer per `FACTORY_REVIEWER`: Pi and Codex are reviewed by Claude, Claude by Codex) to fixes, then stops and plays a sound when the PR is ready. The owner merges.
- Guards: one Pi job at a time (the local server has one slot), and an agent never reviews a PR it built. Agents never merge.
- Station e2e runs share one database, so the brief tells agents to run them under `flock /tmp/station-e2e.lock`.
