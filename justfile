lint:
    scripts/lint.sh
fmt:
    scripts/lint.sh -w
test:
    scripts/test.sh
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
