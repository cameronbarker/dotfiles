---
name: tmux-workflow
description: Configure tmux bindings, troubleshoot navigation and review changes to the chezmoi tmux configuration.
---

# Tmux workflow

Inspect `home/dot_tmux.conf`, `home/dot_config/tmux/executable_sessionizer` and the PB tmux module. Compare with the installed file using `chezmoi diff ~/.tmux.conf`. Keep split working directories and the existing prefix unless the request changes them.

For pane navigation, review vim-tmux-navigator on both sides and the Neovim keymaps. Check `tmux list-keys -T root` and `tmux list-keys -T prefix` for conflicting bindings. Check that TPM plugins are installed and the active server uses the expected config.

Validate experimental changes on a separate socket. Preserve active sessions. Explain the binding changes and reload with prefix then r after applying the approved configuration.
