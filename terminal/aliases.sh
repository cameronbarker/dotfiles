# -----------------------------------------------------------------------------
# File listing
# -----------------------------------------------------------------------------
alias ll='ls -CF --color=auto'
alias la='ls -A --color=auto'
alias l='ls -la --color=auto'
alias lt='ls -lAht --color=auto'  # sort by modified time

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
alias tsfiles='ls -lAht /var/lib/tailscale/files/'
