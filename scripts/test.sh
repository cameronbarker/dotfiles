#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
cm=$(command -v "${CHEZMOI:-chezmoi}")
scratch=$(mktemp -d)
trap 'rm -rf "$scratch"' EXIT
trap 'echo "Failed: ${machine:-setup} at scripts/test.sh line $LINENO ($BASH_COMMAND)" >&2' ERR
unset PB_SCAFFOLDS_DIR PB_DOTFILES_DIR AI_CLI IDE
unset XDG_CONFIG_HOME XDG_CACHE_HOME XDG_DATA_HOME XDG_STATE_HOME ZDOTDIR
# Remove only external downloads from the disposable source copy.
cp -R home .chezmoiroot Brewfile "$scratch/"
mv "$scratch/home/.chezmoiexternal.toml.tmpl" "$scratch/externals"
mkdir "$scratch/.git"

check_headless() (
  local root='{"chezmoi":{"uid":"0"}}' user='{"chezmoi":{"uid":"1000"}}'
  local scripts=home/.chezmoiscripts bin="$scratch/bin"
  mkdir -p "$bin" "$HOME/.local/bin" "$HOME/.tmux/plugins/tpm/bin"
  for tool in bash env mkdir ln; do
    ln -s "$(command -v "$tool")" "$bin/$tool"
  done
  # A closed PATH keeps these checks offline and isolates all system commands.
  cat >"$bin/record" <<'EOF'
#!/usr/bin/env bash
echo "${0##*/} $*" >>"$HOME/calls"
EOF
  chmod +x "$bin/record"
  for tool in apt-get sudo chsh systemctl fdfind batcat; do
    ln -s record "$bin/$tool"
  done
  ln -s "$bin/record" "$HOME/.local/bin/mise"
  ln -s "$bin/record" "$HOME/.tmux/plugins/tpm/bin/install_plugins"

  PATH="$bin" "$cm" execute-template --override-data "$root" <"$scripts/run_onchange_before_10-install-apt.sh.tmpl" >"$scratch/apt"
  PATH="$bin" bash "$scratch/apt"
  grep -qx 'apt-get update' "$HOME/calls"
  grep -q '^apt-get install .* unattended-upgrades$' "$HOME/calls"
  "$cm" execute-template --override-data "$root" <"$scripts/run_once_after_50-account.sh.tmpl" >"$scratch/account"
  grep -q 'systemctl enable --now unattended-upgrades' "$scratch/account"
  if grep -q sudo "$scratch/apt" "$scratch/account"; then exit 1; fi

  : >"$HOME/calls"
  PATH="$bin" "$cm" execute-template --override-data "$user" <"$scratch/externals" >"$scratch/assets"
  if grep -q git-repo "$scratch/assets"; then exit 1; fi
  "$cm" execute-template --override-data "$user" <home/dot_config/mise/config.toml.tmpl >"$scratch/mise"
  grep -q '^ripgrep = ' "$scratch/mise"
  "$cm" execute-template --override-data "$root" <home/dot_config/mise/config.toml.tmpl >"$scratch/mise"
  if grep -q '^ripgrep = ' "$scratch/mise"; then exit 1; fi
  PATH="$bin" "$cm" apply --override-data "$user" -i scripts 2>"$scratch/warnings" || {
    cat "$scratch/warnings" >&2
    exit 1
  }
  grep -q 'Skipping zsh plugins' "$scratch/warnings"
  grep -q 'Skipping tmux plugins' "$scratch/warnings"
  test "$(cat "$HOME/calls")" = 'mise install --yes'
  test -d "$HOME/Projects"

  # A skipped plugin must be eligible to run once its dependencies appear.
  for tool in git zsh tmux; do ln -s record "$bin/$tool"; done
  PATH="$bin" "$cm" apply --override-data "$user" -i scripts
  grep -q '^zsh -f' "$HOME/calls"
  grep -q '^install_plugins ' "$HOME/calls"
  PATH="$bin" "$cm" apply --override-data "$user" -i scripts -n -v >"$scratch/repeat"
  test ! -s "$scratch/repeat"
)

for machine in personal-mac work-mac linux-desktop linux-headless; do
  echo "Checking $machine"
  export HOME="$scratch/$machine"
  mkdir "$HOME"
  "$cm" init -S "$scratch" --promptChoice "machine=$machine" --promptString name=Test,email=test@example.org
  "$cm" execute-template <"$scratch/externals" >"$scratch/assets"
  for script in home/.chezmoiscripts/*.tmpl; do
    "$cm" execute-template <"$script" >"$scratch/rendered"
    bash -n "$scratch/rendered"
  done
  "$cm" diff -x scripts >"$scratch/preview"
  "$cm" apply -nv >"$scratch/dry"
  "$cm" apply -x scripts
  "$cm" verify -x scripts
  "$cm" apply -x scripts -nv >"$scratch/repeat"
  test ! -s "$scratch/repeat"
  cmp home/dot_tweakcc/create_config.json "$HOME/.tweakcc/config.json"
  printf '%s\n' '{"settings":{"thinkingStyle":{"updateInterval":120}}}' >"$scratch/local-tweakcc.json"
  cp "$scratch/local-tweakcc.json" "$HOME/.tweakcc/config.json"
  "$cm" apply "$HOME/.tweakcc/config.json"
  cmp "$scratch/local-tweakcc.json" "$HOME/.tweakcc/config.json"
  test -f "$HOME/.claude/CLAUDE.md"
  test -x "$HOME/.config/tmux/sessionizer"
  test ! -e "$HOME/.screenrc"
  grep -q 'test@example.org' "$HOME/.gitconfig"
  if [[ $machine == work-mac ]]; then
    test ! -e "$HOME/.codex"
    test ! -e "$HOME/.claude/settings.json"
    grep -q AI_CLI=claude "$HOME/.zshrc"
  else
    test -f "$HOME/.codex/AGENTS.md"
    test -f "$HOME/.claude/settings.json"
    grep -q AI_CLI=codex "$HOME/.zshrc"
  fi
  case "$machine" in
  *-mac)
    python3 - "$HOME/Library/Application Support/iTerm2/DynamicProfiles/pb.json" <<'PY'
import json, sys
profile = json.load(open(sys.argv[1]))["Profiles"][0]
bg = profile["Background Color"]
assert profile["Use Separate Colors for Light and Dark Mode"] is False
assert bg["Red Component"] < 0.2 and bg["Green Component"] < 0.2 and bg["Blue Component"] < 0.3
assert "Ansi 15 Color" in profile and "Foreground Color" in profile
PY
    ;;
  linux-desktop)
    test -f "$HOME/.config/Code/User/settings.json"
    grep -q Meslo "$scratch/assets"
    "$cm" execute-template --override-data '{"chezmoi":{"uid":"1000"}}' <home/.chezmoiscripts/run_onchange_before_10-install-apt.sh.tmpl >"$scratch/apt"
    grep -qx 'sudo apt-get update' "$scratch/apt"
    ;;
  linux-headless)
    test ! -e "$HOME/Library"
    test ! -e "$HOME/.config/Code"
    if grep -q Meslo "$scratch/assets"; then
      echo "Unexpected font in $machine" >&2
      exit 1
    fi
    check_headless
    ;;
  esac
  zsh -fc '
    source ~/.zshrc
    for helper in pb ai scaffold ff; do
      whence "$helper" || { echo "Missing helper: $helper" >&2; exit 1; }
    done
    [[ $EDITOR == nvim ]] || { echo "Unexpected editor" >&2; exit 1; }
    [[ $PB_SCAFFOLDS_DIR == "$HOME/.config/pb/snippets/scaffolds" && -d $PB_SCAFFOLDS_DIR ]] ||
      { echo "Invalid scaffold directory" >&2; exit 1; }
    if extract unknown 2>/dev/null; then
      echo "extract accepted an unknown format" >&2
      exit 1
    fi
  '
done
echo "All four profiles passed."
