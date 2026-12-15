# Daily shortcuts

| Tool | Action |
| --- | --- |
| eza | `ls` runs eza. `l` and `ll` show one- and two-level trees with hidden files, icons, links and Git status for files and repositories. Directories come first. Times are relative. Both hide the .git entry and omit owner and permission columns. `la` includes hidden files and `lt` lists newest first. Use `command ls` for native flags. |
| PB | `pb` lists helpers, `pb aliases` lists aliases, `scaffold --list` lists templates |
| zsh | Tab completes with fzf-tab. Ctrl-R searches history, Ctrl-T inserts files, Alt-C selects a directory. |
| Files | `ff text` searches filenames, `extract archive.tgz` unpacks, `z project` jumps to a frequent directory |
| tmux | `ts` selects a project. Ctrl-B then f opens the same picker. Ctrl-B then S or V splits, r reloads and D detaches. |
| Navigation | Ctrl-H/J/K/L moves between Neovim and tmux panes. Ctrl-B then Ctrl-S saves tmux sessions and Ctrl-B then Ctrl-R restores them. |
| Neovim | Space opens leader bindings. Space f f finds files, gd jumps to a definition, K opens documentation and Space y copies to the clipboard. |
| Editing | Visual J/K moves lines. Visual Space p pastes without replacing the register. Ctrl-D/U scrolls and recenters. |
| LazyGit | Run `lazygit`. Space stages a selection, Tab changes panels and ? shows bindings. |
| GitHub | `gh dash` opens the review dashboard after authentication. |
| mise | `mise current` shows active tools. `mise install` installs project versions. Inspect a project's config before `mise trust` or `direnv allow`. |
| Maintenance | `ce ~/.tmux.conf` edits and applies. `chezmoi verify` reports differences. |

## Shortcuts changed since v1

- **Tmux** — Ctrl-B then H shows quick help. Ctrl-B then ? lists bindings.
- **Neovim** — Space b n and Space b p cycle buffers, Space b l lists them. Ctrl-arrows resize splits. Space x d deletes without yanking in normal mode. Use Ctrl-S to save and `:q` to quit.
- **Editor** — Set `export IDE=cursor` in `~/.zshrc.local` to keep the previous launcher.
