#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
arch=$(dpkg --print-architecture)
pins=home/.chezmoidata/versions.json
url=$(jq -er --arg arch "$arch" '.bootstrap[$arch].url' "$pins")
sha=$(jq -er --arg arch "$arch" '.bootstrap[$arch].sha256' "$pins")
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
curl -fsSL "$url" -o "$tmp/chezmoi.tar.gz"
echo "$sha  $tmp/chezmoi.tar.gz" | sha256sum --check
mkdir -p "$HOME/.local/bin"
tar -C "$HOME/.local/bin" -xzf "$tmp/chezmoi.tar.gz" chezmoi
"$HOME/.local/bin/chezmoi" init --source "$PWD" "$@"
