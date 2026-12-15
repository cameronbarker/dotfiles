# -----------------------------------------------------------------------------
# File listing
# -----------------------------------------------------------------------------
if command -v eza >/dev/null; then
  alias ls='eza'
  alias l='eza --level 1 --icons --hyperlink --git --git-repos --group-directories-first --ignore-glob=.git --no-permissions --no-user --time-style=relative -Tla'
  alias ll='eza --level 2 --icons --hyperlink --git --git-repos --group-directories-first --ignore-glob=.git --no-permissions --no-user --time-style=relative -Tla'
  alias la='eza -a'
  alias lt='eza -la --sort=modified --reverse'
elif [[ "${OSTYPE:-}" == darwin* ]]; then
  alias ll='ls -CFG'
  alias la='ls -AG'
  alias l='ls -laG'
  alias lt='ls -lAhtG'
else
  alias ll='ls -CF --color=auto'
  alias la='ls -A --color=auto'
  alias l='ls -la --color=auto'
  alias lt='ls -lAht --color=auto'
fi

# -----------------------------------------------------------------------------
# Search
# -----------------------------------------------------------------------------
alias grep='grep --color=auto'
alias fgrep='fgrep --color=auto'
alias egrep='egrep --color=auto'

alias hosts='less /etc/hosts'
alias ehosts='edit /etc/hosts'

# Shell aliases only match the command name, so handle the subcommand here.
podman() {
  if [[ "${1:-}" == compose ]] && command -v podman-compose >/dev/null 2>&1; then
    shift
    command podman-compose "$@"
  else
    command podman "$@"
  fi
}

# -----------------------------------------------------------------------------
# Tailscale
# -----------------------------------------------------------------------------
alias tsfiles='command ls -lAht /var/lib/tailscale/files/'

alias ce='chezmoi edit --apply'
