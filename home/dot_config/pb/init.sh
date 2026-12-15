_PB_TERMINAL_DIR="$HOME/.config/pb"
for module in path history core ui navigation tmux aliases git systemd utilities scaffold runtimes fzf directory-jump bat starship; do
  source "$_PB_TERMINAL_DIR/terminal/$module.sh"
done
unset module _PB_TERMINAL_DIR
