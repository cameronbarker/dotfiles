# -----------------------------------------------------------------------------
# Utilities
# -----------------------------------------------------------------------------

export AI_CLI="${AI_CLI:-codex}"
PB_DOTFILES_DIR="${PB_DOTFILES_DIR:-$HOME/.dotfiles}"
# shellcheck disable=SC2034
PB_DESC_ai="run the configured AI CLI"
ai() { command "${AI_CLI}" "$@"; }

unalias size 2>/dev/null || true
# shellcheck disable=SC2034
PB_DESC_size="show sizes, largest first (-r recursive, --total folder total)"
size() (
  set -o pipefail
  local mode="children" item

  case "${1:-}" in
  -h | --help)
    printf '%s\n' 'Usage: pb size [--recursive | --total] [--] [path ...]' \
      'List sizes of files and immediate folder contents (default path: .).' \
      '  -r, --recursive   Include all nested files and folders.' \
      '  -s, --total       Show one total per supplied path.'
    return 0
    ;;
  -r | --recursive)
    mode="recursive"; shift
    ;;
  -s | --total)
    mode="total"; shift
    ;;
  esac

  if [ "${1:-}" = "--" ]; then
    shift
  fi
  if [ "$#" -eq 0 ]; then
    set -- .
  fi

  {
    local result=0
    for item in "$@"; do
      case "${item}" in
      -* | '!' | '(') item="./${item}" ;;
      esac
      if [ "${mode}" = "recursive" ]; then
        command du -ak -- "${item}" || result=1
      elif [ "${mode}" = "children" ] && [ -d "${item}" ] && [ ! -L "${item}" ]; then
        command find "${item}" -mindepth 1 -maxdepth 1 -exec du -sk -- {} + || result=1
      else
        command du -sk -- "${item}" || result=1
      fi
    done
    exit "${result}"
  } | LC_ALL=C command sort -nr | LC_ALL=C command awk '
    BEGIN { split("K M G T P E", units, " ") }
    {
      separator = index($0, "\t")
      if (!separator) { print; next }
      amount = substr($0, 1, separator - 1) + 0
      unit = 1
      while (amount >= 1024 && unit < 6) {
        amount /= 1024
        unit++
      }
      printf "%.1f%s\t%s\n", amount, units[unit], substr($0, separator + 1)
    }
  '
)

_pb_function_ignored() {
  local name ignored
  name="$1"

  for ignored in \
    tmux_split_v tmux_split_h tmux_kill_pane tmux_zoom_pane \
    tmux_new_window tmux_rename_window \
    tmux_focus_left tmux_focus_right tmux_focus_up tmux_focus_down \
    tmux_resize_left tmux_resize_right tmux_resize_up tmux_resize_down \
    tmux_list tmux_sessions_pick_or_list tmux_detach \
    tmux_run_split tmux_test_split tmux_logs_split \
    tmux_sync_toggle tmux_capture tmux_ctx
  do
    [ "${name}" = "${ignored}" ] && return 0
  done

  return 1
}

_pb_help_records() {
  local category description name

  printf "%s\t%s\t%s\n" "PB Toolkit" "pb update" "${PB_DESC_pb_update:-update and apply dotfiles with chezmoi}"
  printf "%s\t%s\t%s\n" "PB Toolkit" "pb install" "${PB_DESC_pb_install:-install known tools by name}"
  printf "%s\t%s\t%s\n" "PB Toolkit" "pb aliases" "${PB_DESC_pb_aliases:-list installed shell aliases}"
  printf "%s\t%s\t%s\n" "PB Toolkit" "pb rm_screenshots" "delete screenshots from the Desktop"

  for name in \
    pb \
    ai \
    size mkcd extract ff scaffold \
    serve port scl scj \
    gca \
    tmux_split_v tmux_split_h tmux_kill_pane tmux_zoom_pane \
    tmux_new_window tmux_rename_window \
    tmux_focus_left tmux_focus_right tmux_focus_up tmux_focus_down \
    tmux_resize_left tmux_resize_right tmux_resize_up tmux_resize_down \
    tmux_list tmux_sessions_pick_or_list tmux_detach \
    tmux_run_split tmux_test_split tmux_logs_split \
    tmux_sync_toggle tmux_capture tmux_ctx
  do
    _pb_function_ignored "${name}" && continue
    type "${name}" >/dev/null 2>&1 || continue
    case "${name}" in
    pb) category="PB Toolkit" ;;
    ai) category="AI" ;;
    size | mkcd | extract | ff | scaffold) category="Files & Directories" ;;
    serve | port | scl | scj) category="Network & Services" ;;
    gca) category="Git" ;;
    *) category="Other" ;;
    esac
    eval "description=\${PB_DESC_${name}:-}"
    if [ "${name}" = "size" ]; then
      name="pb size"
    fi
    printf "%s\t%s\t%s\n" "${category}" "${name}" "${description}"
  done
}

_pb_alias_record() {
  local category name description
  category="$1"
  name="$2"
  description="$3"

  alias "${name}" >/dev/null 2>&1 || typeset -f "${name}" >/dev/null 2>&1 || return 0
  printf "%s\t%s\t%s\n" "${category}" "${name}" "${description}"
}

_pb_alias_records() {
  _pb_alias_record "Terminal" "c" "clear"
  _pb_alias_record "Terminal" "ce" "edit and apply a chezmoi file"
  _pb_alias_record "Terminal" "ts" "select a project for tmux"
  _pb_alias_record "Terminal" "src" "reload the active shell rc file"

  _pb_alias_record "Editor" "vim" "nvim"
  _pb_alias_record "Editor" "edit" "${EDITOR:-vim}"
  _pb_alias_record "Editor" "ide" "${IDE:-code}"

  if command -v eza >/dev/null; then
    _pb_alias_record "Files & Directories" "ls" "list files with eza"
    _pb_alias_record "Files & Directories" "l" "one-level tree with hidden files and Git status"
    _pb_alias_record "Files & Directories" "ll" "two-level tree with hidden files and Git status"
  else
    _pb_alias_record "Files & Directories" "l" "long listing including hidden files"
    _pb_alias_record "Files & Directories" "ll" "list files in columns with type indicators"
  fi
  _pb_alias_record "Files & Directories" "la" "include hidden files"
  _pb_alias_record "Files & Directories" "lt" "long listing by modification time"
  _pb_alias_record "Files & Directories" "cat" "bat-powered cat when bat is available"
  _pb_alias_record "Files & Directories" "bat" "batcat on Debian-style systems"
  _pb_alias_record "Files & Directories" "hosts" "less /etc/hosts"
  _pb_alias_record "Files & Directories" "ehosts" "edit /etc/hosts"

  _pb_alias_record "Search" "grep" "grep --color=auto"
  _pb_alias_record "Search" "fgrep" "fgrep --color=auto"
  _pb_alias_record "Search" "egrep" "egrep --color=auto"

  _pb_alias_record "Navigation" ".." "cd ../"
  _pb_alias_record "Navigation" "..." "cd ../../"
  _pb_alias_record "Navigation" "...." "cd ../../../"
  _pb_alias_record "Navigation" "~" "cd ~"
  _pb_alias_record "Navigation" "-" "cd -"
  _pb_alias_record "Navigation" "copy" "copy piped input or arguments to the clipboard"
  _pb_alias_record "Navigation" "cwd" "copy the current path to the clipboard"

  _pb_alias_record "Git" "ga" "git add --all"
  _pb_alias_record "Git" "gb" "git branch"
  _pb_alias_record "Git" "gc" "git commit -m"
  _pb_alias_record "Git" "gco" "git checkout"
  _pb_alias_record "Git" "gcb" "git checkout -b"
  _pb_alias_record "Git" "gd" "git diff"
  _pb_alias_record "Git" "gf" "git pull"
  _pb_alias_record "Git" "gl" "git log --oneline --graph --decorate"
  _pb_alias_record "Git" "gr" "git remote -v"
  _pb_alias_record "Git" "gs" "git status"
  _pb_alias_record "Git" "gt" "git push"
  _pb_alias_record "Git" "gst" "git stash"
  _pb_alias_record "Git" "gstp" "git stash pop"
  _pb_alias_record "Git" "pfo" "git pull origin <current-branch>"
  _pb_alias_record "Git" "pto" "git push origin <current-branch>"

  _pb_alias_record "Network & Services" "sc" "systemctl"

}

_pb_filter_help_records() {
  local query
  query="${1:-}"

  if [ -n "${query}" ]; then
    grep -i -- "${query}" || true
  else
    cat
  fi
}

_pb_render_aliases() {
  local accent muted reset warn query records
  query="${1:-}"
  records="$(_pb_alias_records | _pb_filter_help_records "${query}")"

  if [ -z "${records}" ] && [ -n "${query}" ]; then
    warn="$(ui_style warn)"
    accent="$(ui_style accent)"
    muted="$(ui_style muted)"
    reset="$(ui_style reset)"
    printf "%spb aliases:%s no aliases match %s'%s'%s.\n" "${warn}" "${reset}" "${accent}" "${query}" "${reset}" >&2
    printf "%sRun %spb aliases%s to list installed aliases.%s\n" "${muted}" "${accent}" "${muted}" "${reset}" >&2
    return 1
  fi

  printf '%s\n' "${records}" |
    ui_help_table \
      "PB" \
      "Installed Aliases" \
      "Shell shortcuts loaded by these dotfiles" \
      "Tip: \`alias <name>\` shows the exact alias expansion" \
      "ALIAS" \
      "alias" \
      "aliases"
}

_pb_render_help() {
  local accent muted reset warn query records
  query="${1:-}"
  records="$(_pb_help_records | _pb_filter_help_records "${query}")"

  if [ -z "${records}" ] && [ -n "${query}" ]; then
    warn="$(ui_style warn)"
    accent="$(ui_style accent)"
    muted="$(ui_style muted)"
    reset="$(ui_style reset)"
    printf "%spb:%s %s'%s'%s is not available.\n" "${warn}" "${reset}" "${accent}" "${query}" "${reset}" >&2
    printf "%sRun %spb%s to list available commands.%s\n" "${muted}" "${accent}" "${muted}" "${reset}" >&2
    return 1
  fi

  if type ui_help_table >/dev/null 2>&1; then
    printf '%s\n' "${records}" |
      ui_help_table \
        "PB" \
        "Dotfiles Toolkit" \
        "Manage, search, and automate your dotfiles" \
        "Tip: \`pb <command> --help\` for command-specific help"
  else
    printf '%s\n' "${records}" |
      while IFS="$(printf '\t')" read -r _category name description; do
        [ -n "${name}" ] || continue
        if [ -n "${description}" ]; then
          printf "%-18s %s\n" "${name}" "${description}"
        else
          printf "%s\n" "${name}"
        fi
      done
  fi
}

# shellcheck disable=SC2034
PB_DESC_pb="list public dotfiles functions"
pb() {
  local query
  query="${1:-}"

  case "${query}" in
  size)
    shift
    size "$@"
    return
    ;;
  scaffold)
    if ! type scaffold >/dev/null 2>&1; then
      echo "pb: scaffold function is not loaded" >&2
      return 1
    fi

    shift
    if [ "$#" -eq 0 ]; then
      echo "Available scaffolds:"
      scaffold --list
    else
      scaffold "$@"
    fi
    return
    ;;
  scaffolds)
    if ! type scaffold >/dev/null 2>&1; then
      echo "pb: scaffold function is not loaded" >&2
      return 1
    fi

    scaffold --list
    return
    ;;
  aliases)
    shift
    _pb_render_aliases "${1:-}"
    return
    ;;
  update)
    shift
    pb_update "$@"
    return
    ;;
  install)
    shift
    pb_install "$@"
    return
    ;;
  rm_screenshots)
    shift
    _pb_rm_screenshots "$@"
    return
    ;;
  esac

  _pb_render_help "${query}"
}

PB_DESC_pb_update="update and apply dotfiles with chezmoi"
pb_update() { chezmoi update "$@"; }

PB_DESC_pb_install="install claude, codex, extensions or tailscale"
pb_install() {
  local extension
  case "${1:-}" in
  claude) npm install -g @anthropic-ai/claude-code ;;
  codex) npm install -g @openai/codex ;;
  extensions)
    while read -r extension; do
      "${IDE:-code}" --install-extension "$extension" || return 1
    done <"$HOME/.config/pb/extensions.txt"
    ;;
  tailscale)
    if command -v brew >/dev/null; then
      brew install tailscale
    else sudo apt-get install tailscale; fi
    ;;
  *)
    echo "Usage: pb install {claude|codex|extensions|tailscale}"; return 1
    ;;
  esac
}

# make a directory and cd into it
# shellcheck disable=SC2034
PB_DESC_mkcd="make a directory and cd into it"
mkcd() { mkdir -p "$1" && cd "$1" || return; }

# extract common archive formats
# shellcheck disable=SC2034
PB_DESC_extract="extract common archive formats"
extract() {
  case "$1" in
  *.tar.bz2) tar xjf "$1" ;;
  *.tgz | *.tar.gz) tar xzf "$1" ;;
  *.tar.xz) tar xJf "$1" ;;
  *.7z)
    if command -v 7zz >/dev/null; then
      7zz x "$1"
    else
      7z x "$1"
    fi
    ;;
  *.tar.zst) (
    set -o pipefail
    zstd -dc -- "$1" | tar -xf -
  ) ;;
  *.zip) unzip "$1" ;;
  *.gz) gunzip "$1" ;;
  *.bz2) bunzip2 "$1" ;;
  *.rar)
    if command -v unrar >/dev/null; then
      unrar x "$1"
    elif command -v bsdtar >/dev/null; then
      bsdtar -xf "$1"
    else
      tar -xf "$1"
    fi
    ;;
  *)
    echo "Unknown format: $1" >&2; return 1
    ;;
  esac
}

# quick HTTP server in current dir
# shellcheck disable=SC2034
PB_DESC_serve="start a Python HTTP server in the current directory"
serve() { python3 -m http.server "${1:-8000}"; }

_pb_rm_screenshots() {
  local desktop count
  desktop="${HOME}/Desktop"

  if [ ! -d "${desktop}" ]; then
    echo "pb rm_screenshots: ${desktop} does not exist" >&2
    return 1
  fi

  count="$(
    find "${desktop}" -maxdepth 1 -type f \
      \( -name 'Screenshot *' -o -name 'Screen Shot *' \) |
      wc -l
  )"
  count="${count##*[!0-9]}"

  find "${desktop}" -maxdepth 1 -type f \
    \( -name 'Screenshot *' -o -name 'Screen Shot *' \) \
    -exec rm -f {} +

  echo "Deleted ${count:-0} screenshot(s) from ${desktop}."
}

# find file by name
# shellcheck disable=SC2034
PB_DESC_ff="find files by name under the current directory"
ff() { fd --hidden --no-ignore --case-sensitive -F -- "$1"; }

# check whether a TCP port is reachable on a host
# shellcheck disable=SC2034
PB_DESC_port="check whether a TCP port is open on a host"
port() {
  local host="$1" port_num="$2"

  if [ -z "${host}" ] || [ -z "${port_num}" ]; then
    echo "Usage: port <host> <port>" >&2
    return 1
  fi

  if ! command -v nc >/dev/null 2>&1; then
    echo "port: nc (netcat) is required" >&2
    return 1
  fi

  case "$(uname -s)" in
  Darwin) nc -zv -G 3 "${host}" "${port_num}" ;;
  *) nc -zv -w 3 "${host}" "${port_num}" ;;
  esac
}
