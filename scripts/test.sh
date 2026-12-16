#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
cm=${CHEZMOI:-chezmoi}
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
trap 'echo "Failed: ${machine:-setup} at scripts/test.sh line $LINENO ($BASH_COMMAND)" >&2' ERR
unset PB_SCAFFOLDS_DIR PB_DOTFILES_DIR AI_CLI IDE
unset XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME ZDOTDIR
# Remove only external downloads from the disposable source copy.
cp -R home .chezmoiroot Brewfile "$scratch/"
mv "$scratch/home/.chezmoiexternal.toml.tmpl" "$scratch/externals"
mkdir "$scratch/.git"
for machine in personal-mac work-mac linux-desktop linux-headless; do
  echo "Checking $machine"
  export HOME="$scratch/$machine"
  mkdir "$HOME"
  "$cm" init -S "$scratch" --promptChoice "machine=$machine" --promptString name=Test,email=test@example.org
  "$cm" execute-template <"$scratch/externals" >"$scratch/assets"
  for script in home/.chezmoiscripts/*.tmpl; do
    "$cm" execute-template <"$script" >"$scratch/rendered"
    bash -n "$scratch/rendered"
  done
  "$cm" diff -x scripts >"$scratch/preview"
  "$cm" apply -nv >"$scratch/dry"
  "$cm" apply -x scripts
  "$cm" verify -x scripts
  "$cm" apply -x scripts -nv >"$scratch/repeat"
  test ! -s "$scratch/repeat"
  test -f "$HOME/.claude/CLAUDE.md"
  test -x "$HOME/.config/tmux/sessionizer"
  test ! -e "$HOME/.screenrc"
  grep -q 'test@example.org' "$HOME/.gitconfig"
  if [[ $machine == work-mac ]]; then
    test ! -e "$HOME/.codex"
    test ! -e "$HOME/.claude/settings.json"
    grep -q AI_CLI=claude "$HOME/.zshrc"
  else
    test -f "$HOME/.codex/AGENTS.md"
    test -f "$HOME/.claude/settings.json"
    grep -q AI_CLI=codex "$HOME/.zshrc"
  fi
  case "$machine" in
  *-mac) test -f "$HOME/Library/Application Support/iTerm2/DynamicProfiles/pb.json" ;;
  linux-desktop)
    test -f "$HOME/.config/Code/User/settings.json"
    grep -q Meslo "$scratch/assets"
    ;;
  linux-headless)
    test ! -e "$HOME/Library"
    test ! -e "$HOME/.config/Code"
    if grep -q Meslo "$scratch/assets"; then
      echo "Unexpected font in $machine" >&2
      exit 1
    fi
    ;;
  esac
  zsh -fc '
    source ~/.zshrc
    for helper in pb ai scaffold ff; do
      whence "$helper" || { echo "Missing helper: $helper" >&2; exit 1; }
    done
    [[ $EDITOR == nvim ]] || { echo "Unexpected editor" >&2; exit 1; }
    [[ $PB_SCAFFOLDS_DIR == "$HOME/.config/pb/snippets/scaffolds" && -d $PB_SCAFFOLDS_DIR ]] ||
      { echo "Invalid scaffold directory" >&2; exit 1; }
    if extract unknown 2>/dev/null; then
      echo "extract accepted an unknown format" >&2
      exit 1
    fi
  '
done
echo "All four profiles passed."
