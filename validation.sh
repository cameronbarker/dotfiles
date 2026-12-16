#!/usr/bin/env bash
set -euo pipefail
failed=0
for tool in chezmoi tmux git gh delta lazygit zsh nvim fd rg fzf mise direnv java node starship; do
  command -v "$tool" >/dev/null || {
    echo "Missing $tool" >&2
    failed=1
  }
done
chezmoi verify || failed=1
if command -v nvim >/dev/null; then
  # checkhealth fills its buffer asynchronously; print too early yields E749.
  nvim --headless -c 'checkhealth' -c 'sleep 2' -c '%p' -c 'qa!' \
    || echo 'Review :checkhealth in Neovim' >&2
fi
exit "$failed"
