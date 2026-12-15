export STARSHIP_CONFIG="$HOME/.config/starship.toml"
if [[ -o zle ]] && command -v starship >/dev/null; then
  eval "$(starship init zsh)"
fi
