#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
export PATH="$HOME/.local/bin:$PATH"
if [[ $(uname) == Darwin ]]; then
  brew install chezmoi
  init=(chezmoi init --source "$PWD" --promptChoice machine=personal-mac)
else
  apt-get update
  apt-get install -y ca-certificates curl git jq
  init=(bash scripts/linux-bootstrap.sh --promptChoice machine=linux-headless)
fi
"${init[@]}" --promptString name=CI,email=ci@example.org --apply
chezmoi verify
chezmoi apply --dry-run --verbose >"$HOME/repeat.log"
test ! -s "$HOME/repeat.log"
zsh -ic 'whence pb && mise exec -- node --version && nvim --version'
