#!/usr/bin/env bash
set -euo pipefail

git rev-parse --show-toplevel >/dev/null
if ! command -v fzf >/dev/null; then
  printf 'git undo requires fzf.\n' >&2
  exit 1
fi

export FZF_DEFAULT_OPTS='--height=40% --layout=reverse --border'
export FZF_DEFAULT_OPTS_FILE=

pick_file() {
  git diff --name-only --no-renames -z "$@" -- |
    fzf --read0 --print0 --exit-0 --prompt='File > '
}

confirm() {
  local answer
  read -r -p "$1 [y/N] " answer </dev/tty && [[ $answer == [yY] ]]
}

discard='Discard unstaged changes in a file'
unstage='Unstage a file'
undo_commit='Undo the last commit (keep changes staged)'
action=$(printf '%s\n' "$discard" "$unstage" "$undo_commit" | fzf --prompt='Undo > ') || exit 0

case "$action" in
"$discard")
  IFS= read -r -d '' file < <(pick_file --diff-filter=DMT) || exit 0
  printf -v quoted_file '%q' "$file"
  confirm "Discard unstaged changes to $quoted_file?" || exit 0
  git --literal-pathspecs restore --worktree --no-recurse-submodules -- "$file"
  ;;
"$unstage")
  IFS= read -r -d '' file < <(pick_file --cached --diff-filter=ADMT) || exit 0
  git --literal-pathspecs reset -- "$file"
  ;;
"$undo_commit")
  if ! commit=$(git rev-parse --verify --quiet HEAD) || ! parent=$(git rev-parse --verify --quiet "$commit^"); then
    printf 'The last commit must have a parent to undo it.\n' >&2
    exit 1
  fi
  confirm "Undo commit ${commit:0:12} and keep its changes staged?" || exit 0
  if [[ $(git rev-parse --verify HEAD) != "$commit" ]]; then
    printf 'HEAD changed while the prompt was open. Run git undo again.\n' >&2
    exit 1
  fi
  git reset --soft "$parent"
  ;;
esac
