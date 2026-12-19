#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
missing=()
for tool in zsh shfmt shellcheck; do
  if ! command -v "$tool" >/dev/null; then missing+=("$tool"); fi
done
if ((${#missing[@]})); then
  echo "Missing lint tools: ${missing[*]}" >&2
  echo "Install with brew install ${missing[*]} or sudo apt-get install ${missing[*]}" >&2
  exit 127
fi
modules=(home/dot_config/pb/init.sh home/dot_config/pb/terminal/*.sh)
shopt -s nullglob
scripts=(bootstrap.sh scripts/*.sh validation.sh home/.chezmoiscripts/*.sh home/dot_config/tmux/executable_sessionizer)
for file in "${modules[@]}"; do zsh -n "$file"; done
for file in "${scripts[@]}"; do bash -n "$file"; done
shfmt -ln bash -i 2 "${1:--d}" "${modules[@]}" "${scripts[@]}"
shellcheck -s bash "${modules[@]}" "${scripts[@]}"
