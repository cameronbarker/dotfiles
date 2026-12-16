
#!/bin/bash

section() {
    printf "\n========== %s ==========\n" "$1"
}

section "ACTIVE RUBY INSTALLATION"

which -a ruby gem bundle
ruby -v
gem env

section "RUBY VERSION MANAGERS"

for dir in \
    "$HOME/.rbenv" \
    "$HOME/.rvm" \
    "$HOME/.rubies" \
    "$HOME/.asdf/installs/ruby" \
    "$HOME/.local/share/mise/installs/ruby" \
    "$HOME/.local/share/rtx/installs/ruby" \
    "$HOME/.local/share/rv"
do
    if [ -d "$dir" ]; then
        dust -c -p -d 4 -n 30 "$dir"
    fi
done

section "RUBY GEMS AND CACHES"

for dir in \
    "$HOME/.gem" \
    "$HOME/.bundle" \
    "$HOME/.cache/bundle" \
    "$HOME/.local/share/gem" \
    "$HOME/Library/Caches/gem" \
    /opt/homebrew/lib/ruby \
    /opt/homebrew/Cellar/ruby* \
    /usr/local/lib/ruby \
    /usr/local/Cellar/ruby* \
    /Library/Ruby/Gems
do
    if [ -d "$dir" ]; then
        dust -c -p -d 3 -n 30 "$dir"
    fi
done

section "ACTIVE GEM STORAGE"

gem env gempath | tr ':' '\n' |
while IFS= read -r dir; do
    if [ -d "$dir" ]; then
        dust -c -p -d 3 -n 30 "$dir"
    fi
done

section "INSTALLED GEM VERSIONS"

gem list --local

section "PROJECT BUNDLER DEPENDENCIES"

fd --hidden --no-ignore --type d \
    --full-path --prune \
    'vendor/(bundle|cache)/?$' \
    "$HOME/Projects" -0 |
    xargs -0 du -sh 2>/dev/null |
    sort -hr

section "RAILS CACHE AND LOG DIRECTORIES"

fd --hidden --no-ignore --type d \
    --full-path --prune \
    '/(tmp/cache|log)/?$' \
    "$HOME/Projects" -0 |
    xargs -0 du -sh 2>/dev/null |
    sort -hr | head -30

section "HOMEBREW RUBY INSTALLATIONS"

brew list --versions | grep -E '^(ruby|rbenv|ruby-build|chruby|rbenv-|rvm|mise|asdf)'

section "AUDIT COMPLETE"

echo "No cleanup operations performed."

