#!/usr/bin/env bash
set -euo pipefail
umask 077
backup=$(mktemp -d "$HOME/dotfiles-backup.XXXXXXXX")
echo "Private backup in $backup"
for item in .zshrc .tmux.conf .gitconfig .gitignore_global .zsh_plugins.txt .config/{pb,nvim,starship.toml,tmux,eza,gh-dash,lazygit,mise,chezmoi,Code/User/settings.json} .claude/{CLAUDE.md,rules,skills,agents,settings.json} .codex/{AGENTS.md,skills,rules,config.toml} "Library/Application Support/Code/User/settings.json" "Library/Application Support/iTerm2/DynamicProfiles/pb.json"; do
  if [[ -e "$HOME/$item" ]]; then
    mkdir -p "$backup/$(dirname "$item")"
    cp -RLp "$HOME/$item" "$backup/$item"
  fi
done
if command -v brew >/dev/null; then brew list --versions >"$backup/brew.txt"; fi
if command -v dpkg-query >/dev/null; then dpkg-query -W >"$backup/packages.txt"; fi
if command -v asdf >/dev/null; then asdf current >"$backup/runtimes.txt" || true; fi
for _ in 1 2 3 4 5; do
  /usr/bin/time -p zsh -ic exit >/dev/null 2>>"$backup/timing.txt"
done
