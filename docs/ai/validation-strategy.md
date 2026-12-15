# Validation strategy

1. Run `just lint` to check shell syntax and formatting.
2. Run `just test` to render profile data and apply managed files twice in isolation. Review work exclusions and desktop paths.
3. Run `just docker-test` for Linux package or external changes. Use a disposable Mac for Homebrew changes.
4. Review `chezmoi diff` and `chezmoi apply --dry-run -v` on each target before applying. Check the installed environment with `just verify`.

Never share raw diffs containing local identity, credentials or application state.
