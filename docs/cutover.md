# Moving an existing machine to v2

Follow the [migration test guide](migration-test-guide.md) to record results and decide when to proceed. V2 uses tmux exclusively.

Migrate the personal Mac first, then Linux desktop, headless Linux and finally the work Mac. Keep the old checkout available until every machine is independent of its links.

## Before applying

1. Run `./scripts/baseline.sh` as the target user. Save its private backup path outside the checkout. The backup contains settings, package inventory and five shell timings. Keep an existing shell open.
2. Review `~/.zshrc` and copy personal exports and functions into `~/.zshrc.local`. Leave old setup blocks behind. Check Git identity, credential helpers, signing and private includes. SSH signing requires a machine-specific key and is left unconfigured.
3. Inspect links with `ls -ld ~/.tmux.conf ~/.config/starship.toml ~/.claude/{agents,rules,skills,settings.json,CLAUDE.md} ~/.codex/skills ~/.config/nvim`. Record their targets. Move old linked paths aside before applying so writes cannot follow a directory link into the checkout. Leave work-managed settings alone. Preserve any local skills separately.
4. Move an existing Neovim config aside as a unit to avoid mixing plugin managers. Existing Codex config is preserved on first apply. Review VS Code settings before accepting replacements. Close programs that rewrite settings.
5. Install chezmoi and run `chezmoi init --source "$PWD"` from this checkout. On Linux use `./scripts/linux-bootstrap.sh` without the apply flag. Ensure `~/.local/bin` is on PATH.

## Preview and apply

```sh
chezmoi doctor
chezmoi diff
chezmoi apply --dry-run -v
chezmoi apply
```

Read the preview locally. It can contain private configuration. Package scripts can install software and change system settings. The headless profile enables unattended upgrades on systemd. If an interactive login shell change was skipped, set zsh as your login shell when ready.

## Acceptance

Open a fresh terminal and compare startup with [baseline](baseline.md). Check Git identity, `pb`, `ai`, project runtime switching, session restore and split navigation. Open Java, TypeScript and GraphQL projects and check diagnostics, completion, definition jumps and save formatting. After the first plugin sync, review the generated lockfile and capture it with `chezmoi re-add ~/.config/nvim/lazy-lock.json`. Review changes to LazyVim metadata too. Run `./validation.sh` and repeat the dry run.

Remove obsolete shell hooks, links, history integrations and runtime directories only after their replacements work. Retire the root-level v1 installer and configuration after the last machine passes.

## Rollback

Stop applying v2. Move affected files aside and restore their matching backup copies or recorded symlinks. Restore the old shell startup file last. Reopen a terminal and check the original environment. Restore the previous login shell and system service preferences separately if changed. Package installation is independent of file rollback.
