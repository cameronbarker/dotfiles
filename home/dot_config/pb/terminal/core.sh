alias c='clear'
alias vim='nvim'
export EDITOR=nvim VISUAL=nvim
alias edit='nvim'
export IDE="${IDE:-code}"
ide() { command "$IDE" "$@"; }

if command -v moor >/dev/null; then
  export PAGER=moor
else
  export PAGER=less
fi
export MANPAGER="$PAGER"
export BAT_PAGER="$PAGER"
