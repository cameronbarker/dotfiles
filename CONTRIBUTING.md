# Contributing

The v2 source root is `home/`. Use chezmoi names such as `dot_`, `executable_` and `.tmpl`. Keep shared shell behavior in `home/dot_config/pb/terminal/` and profile rules in `home/.chezmoiignore`. Avoid changes to the original root configs during cutover.

Use Bash with strict mode for standalone scripts and zsh-compatible code for sourced modules. Quote expansions, keep functions descriptive and avoid storing credentials, machine inventories or runtime data.

## Development

Install chezmoi, zsh, just, shfmt, ShellCheck, pre-commit and gitleaks. Run `pre-commit install` if you want local hooks.

- `just fmt` formats the shell sources. `just lint` checks syntax, formatting and ShellCheck.
- `just test` renders the four profiles and checks file-only applies in temporary homes. It skips package installers and network downloads.
- `just docker-test` runs full headless installation in Debian 12 and Ubuntu 24.04 containers. The integration script changes the host if invoked outside a container or disposable runner.
- `just apply-dry` previews changes for the configured local profile. `just verify` checks an installed machine.
- `just bump` uses Python 3 to refresh GitHub release metadata. Review the URLs, versions and SHA-256 digests in `home/.chezmoidata/versions.json` before applying.

Use Conventional Commits with a short imperative subject. Include affected profiles, macOS and Linux impact, checks performed and remaining risks in each pull request.
