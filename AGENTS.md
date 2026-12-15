# Dotfiles v2 repository guidelines

- Read [agent guidance](home/dot_codex/AGENTS.md.tmpl) for routing, inspection and Git permissions. Never change Git state without explicit approval. Keep credentials, personal settings, runtime state and private backup contents out of logs and commits.
- This is a chezmoi source repository. `.chezmoiroot` selects `home/`. Work on v2 there. The v1 installer and root configs have been retired.
- Inspect the affected templates, scripts and profile rules before editing. Preserve the work Mac exclusions and keep desktop tools off headless systems.
- Put shell modules in `home/dot_config/pb/terminal/`. Prefer standalone Bash scripts with `#!/usr/bin/env bash`, `set -euo pipefail`, quoted expansions and descriptive names. Use zsh syntax for the interactive shell.
- Keep scripts idempotent. Centralize release pins in `home/.chezmoidata/versions.json` and refresh via `scripts/pins.py`. Use package managers or verified downloads.
- See [CONTRIBUTING.md](CONTRIBUTING.md) for validation. Prefer isolated runs. Do not apply to the user's live home or run integration scripts on the host without authorization.
- Use Conventional Commits. PRs describe behavior, profile impact and exact checks performed.
