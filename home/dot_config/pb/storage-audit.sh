
#!/bin/bash

section() {
    printf "\n========== %s ==========\n" "$1"
}

section "DISK USAGE"
duf

section "APFS STORAGE"
diskutil apfs list

section "LARGEST DIRECTORIES AND FILES"
dust -c -p -x -d 8 -n 150 /System/Volumes/Data

section "HOME DIRECTORY"
dust -c -p -d 6 -n 100 "$HOME"

section "DEVELOPMENT DEPENDENCIES"
fd --hidden --no-ignore --prune --type d \
    '^(node_modules|\.venv|target|\.terraform)$' \
    "$HOME" -0 |
    xargs -0 du -sh 2>/dev/null |
    sort -hr | head -50

section "DATABASE STORAGE"
for dir in /opt/homebrew/var /usr/local/var; do
    if [ -d "$dir" ]; then
        dust -c -d 3 -n 40 "$dir"
    fi
done

section "HOMEBREW SERVICES"
HOMEBREW_NO_AUTO_UPDATE=1 brew services list

section "HOMEBREW PACKAGES"
brew list --versions

section "DOCKER STORAGE"
if command -v docker >/dev/null 2>&1; then
    docker system df -v
fi

section "LARGE FILES OVER 1GB"
fd --hidden --no-ignore --type f \
    --size +1g . "$HOME" -0 |
    xargs -0 du -h 2>/dev/null |
    sort -hr | head -50

section "TIME MACHINE SNAPSHOTS"
tmutil listlocalsnapshots /

section "APFS SNAPSHOTS"
diskutil apfs listSnapshots /System/Volumes/Data

section "AUDIT COMPLETE"
echo "No cleanup operations performed."

