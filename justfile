lint:
    scripts/lint.sh
fmt:
    scripts/lint.sh -w
test:
    scripts/test.sh
install-pre-push:
    #!/usr/bin/env bash
    set -euo pipefail
    command -v gitleaks >/dev/null || { echo "Install Gitleaks first." >&2; exit 1; }
    if git config --get core.hooksPath >/dev/null; then
      echo "Custom hooks path in use. Integrate scripts/pre-push.sh with your existing hook." >&2
      exit 1
    fi
    hook=$(git rev-parse --git-path hooks/pre-push)
    if [[ -x "$hook" ]] && cmp -s scripts/pre-push.sh "$hook"; then exit 0; fi
    if [[ -e "$hook" || -L "$hook" ]]; then
      echo "An existing pre-push hook needs manual integration. Left it unchanged." >&2
      exit 1
    fi
    mkdir -p "$(dirname "$hook")"
    install -m 755 scripts/pre-push.sh "$hook"
docker-test:
    docker run --rm -v "$PWD:/repo:ro" -w /repo debian:12 bash scripts/integration.sh
    docker run --rm -v "$PWD:/repo:ro" -w /repo ubuntu:24.04 bash scripts/integration.sh
apply-dry:
    chezmoi --no-pager diff --source "$PWD"
    chezmoi --no-pager apply --source "$PWD" --dry-run --verbose
verify:
    ./validation.sh
bump:
    python3 scripts/pins.py
    scripts/test.sh
