#!/usr/bin/env bash
set -euo pipefail

# Git supplies one line for every proposed ref update, including deletions.
remote=${1:-}
while read -r _ local_oid _ remote_oid; do
  [[ "$local_oid" =~ ^0+$ ]] && continue
  if ! command -v gitleaks >/dev/null; then
    echo "Push blocked. Install Gitleaks before pushing." >&2
    exit 1
  fi

  tip=$(git rev-parse --verify --quiet "${local_oid}^{commit}") || {
    echo "Push blocked. Cannot scan a ref that does not resolve to a commit." >&2
    exit 1
  }
  if [[ ! "$remote_oid" =~ ^0+$ ]] && base=$(git rev-parse --verify --quiet "${remote_oid}^{commit}"); then
    revisions="$base..$tip"
  elif [[ "$remote" =~ ^[a-zA-Z0-9._-]+$ ]]; then
    # New ref or unknown remote tip. Exclude history already on this remote.
    revisions="$tip --not --remotes=$remote"
  else
    # A push directly to a URL may have no remote-tracking refs.
    revisions="$tip"
  fi

  gitleaks git --redact --no-banner --log-opts="--diff-merges=first-parent $revisions" </dev/null
done
