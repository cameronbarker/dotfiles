#!/usr/bin/env bash
set -euo pipefail
umask 077
backup=$(mktemp -d "$HOME/dotfiles-backup.XXXXXXXX")
echo "Creating private backup in $backup"
trap 'echo "Backup incomplete: $backup" >&2' ERR
: >"$backup/links.txt"
record_link() {
  local link=$1 target state=linked
  target=$(readlink "$link")
  if [[ ! -e "$link" ]]; then
    state=dangling
    printf 'Dangling link recorded: %s\n' "$link" >&2
  fi
  printf '%s\t%s\t%s\n' "$state" "$link" "$target" >>"$backup/links.txt"
}
for item in .zshrc .zshrc.local .tmux.conf .gitconfig .gitignore_global .zsh_plugins.txt .config/{pb,nvim,starship.toml,tmux,eza,gh-dash,lazygit,mise,chezmoi,Code/User/settings.json} .claude/{CLAUDE.md,rules,skills,agents,settings.json} .codex/{AGENTS.md,skills,rules,config.toml} "Library/Application Support/Code/User/settings.json" "Library/Application Support/iTerm2/DynamicProfiles/pb.json"; do
  if [[ -L "$HOME/$item" ]]; then record_link "$HOME/$item"; fi
  if [[ -e "$HOME/$item" ]]; then
    mkdir -p "$backup/$(dirname "$item")"
    # Copy a linked root's contents, but preserve nested links without following them.
    cp -RHp "$HOME/$item" "$backup/$item"
  fi
done
find "$backup" -type l -print0 >"$backup/links.tmp"
while IFS= read -r -d '' link; do
  record_link "$HOME/${link#"$backup"/}"
done <"$backup/links.tmp"
rm "$backup/links.tmp"
if command -v brew >/dev/null; then brew list --versions >"$backup/brew.txt"; fi
if command -v dpkg-query >/dev/null; then dpkg-query -W >"$backup/packages.txt"; fi
if command -v asdf >/dev/null; then asdf current >"$backup/runtimes.txt" || true; fi
for _ in 1 2 3 4 5; do
  /usr/bin/time -p zsh -ic exit >/dev/null 2>>"$backup/timing.txt"
done
echo "Backup complete: $backup"
