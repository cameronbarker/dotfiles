# Contributing

The v2 source root is `home/`. Use chezmoi names such as `dot_`, `executable_` and `.tmpl`. Keep shared shell behavior in `home/dot_config/pb/terminal/` and profile rules in `home/.chezmoiignore`. Keep managed files under the source root.

Use Bash with strict mode for standalone scripts and zsh-compatible code for sourced modules. Quote expansions, keep functions descriptive and avoid storing credentials, machine inventories or runtime data.

## Development

Install chezmoi, zsh, just, shfmt, ShellCheck, pre-commit and Gitleaks. Set up the local hooks in each clone.

- `pre-commit install` enables lint, end-of-file and merge-conflict checks at commit time.
- `just install-pre-push` installs [the Gitleaks hook](scripts/pre-push.sh) without replacing an existing hook. It scans outgoing commits for each branch or tag and skips deletions. For a new branch it excludes commits reachable from local tracking refs for that remote. A finding or scan failure blocks the push. Gitleaks redacts detected values.

## Checks

- `just fmt` formats the shell sources. `just lint` checks syntax, formatting and ShellCheck.
- `just test` renders the four profiles and checks file-only applies in temporary homes. It skips package installers and network downloads.
- `just docker-test` runs full headless installation in Debian 12 and Ubuntu 24.04 containers. The integration script changes the host if invoked outside a container or disposable runner.
- `just apply-dry` previews changes for the configured local profile. `just verify` checks an installed machine.
- `just bump` uses Python 3 to refresh GitHub release metadata. Review the URLs, versions and SHA-256 digests in `home/.chezmoidata/versions.json` before applying.

Use Conventional Commits with a short imperative subject. Include affected profiles, macOS and Linux impact, checks performed and remaining risks in each pull request.
