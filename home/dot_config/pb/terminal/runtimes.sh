if command -v mise >/dev/null; then
  eval "$(mise activate zsh)"
fi
if command -v direnv >/dev/null; then
  eval "$(direnv hook zsh)"
fi
