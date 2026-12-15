#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
modules=(home/dot_config/pb/init.sh home/dot_config/pb/terminal/*.sh)
scripts=(scripts/*.sh validation.sh home/.chezmoiscripts/*.sh home/dot_config/tmux/executable_sessionizer)
for file in "${modules[@]}"; do zsh -n "$file"; done
for file in "${scripts[@]}"; do bash -n "$file"; done
shfmt -ln bash -i 2 "${1:--d}" "${modules[@]}" "${scripts[@]}"
shellcheck -s bash "${modules[@]}" "${scripts[@]}"
