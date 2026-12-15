# Dotfiles v2 parity audit

Source review of the v1 checkout, v2 under `home/`, and the local Mac's shell entry points. This compares declared behavior. It does not certify installation, plugin loading, startup performance or interactive behavior.

**Verdict** — The shared shell commands survived except for the planned Rails removals. The most important remaining risk is local configuration that was never in the repository. Read [the cutover guide](cutover.md) before applying to an existing account.

## Shell inventory

The v1 modules declare 136 distinct alias and function names, including 19 internal helpers. V2 retains 128, drops eight Rails aliases and adds `ce` and `ts`. Counts include conditionally defined commands. An unchanged name does not guarantee identical behavior.

| Source | V1 names | Disposition |
| --- | ---: | --- |
| aliases | 11 | All names retained. After the audit, `ls` switched to eza and `l` and `ll` became one- and two-level trees. Native listings remain as fallbacks. Added `ce`. |
| core | 4 | Clear, Vim and edit retained. `ide` is a function so local IDE overrides work after startup. |
| navigation | 9 | Directory shortcuts, reload, copy and cwd retained. Wayland clipboard takes precedence in a Wayland session. |
| bat | 2 | Both aliases retained, including Debian's batcat fallback. |
| Git | 16 | All shell aliases and the amend helper retained. |
| scaffold | 1 | Same command and scaffold content. Correct listing command is `scaffold --list`. |
| systemd | 4 | Service listing, journal and completion helpers retained. |
| tmux | 49 | All functions and 23 slash commands retained. Added `ts`. |
| UI | 15 | Help renderer retained. Removed Rails styling. |
| utilities | 17 | All names retained. See behavior changes below. |
| Rails | 8 | Retired `bi`, `rc`, `rs`, `rdb`, `rdbs`, `rlint`, `rails_secrets` and `kill_rails`. |

The remaining modules initialize state. The old capture-hook cleanup was specific to reloading v1. Start a fresh shell for v2. Prompt files and scaffold assets matched their originals.

### Changed behavior

- Zsh is the supported interactive shell. Native shared history replaces Atuin. Ctrl-R uses fzf. Zoxide replaces zsh-z and legacy z. Their databases and old history are not imported.
- `EDITOR` and `VISUAL` use Neovim. `IDE` defaults to `code` instead of `cursor`. Setting `IDE=cursor` changes the launcher and extension installer. Settings files target VS Code only.
- `PB_DOTFILES_DIR` follows the checkout. `PB_SCAFFOLDS_DIR` follows the installed PB toolkit. Local changes belong in `~/.zshrc.local`. Mise handles Java and Node. Project-specific tool versions and direnv approvals remain local.
- `ff` uses fd with case-sensitive, hidden and ignored paths included. `extract` adds tgz, zstd and 7z, and reports unknown formats as failures. RAR falls back to libarchive when unrar is absent. Some archives may still require unrar.
- `pb update` invokes chezmoi update. `pb install` uses npm for the AI CLIs and package managers for Tailscale. Legacy installer flags do not pass through. Linux Tailscale requires an available package repository.
- Starship keeps the original Git, directory, duration and prompt styling. Java, Node, Docker and Kubernetes can now render. Ruby was removed. Moor is preferred with less as fallback.

## Git and terminal

All 22 Git aliases were accounted for. Twenty retain their definitions, `brname` uses the current branch command and destructive `trim` was removed. Identity is prompted. Global ignores, delta, histogram diffs, zdiff3, rerere and automatic stashing were added. **Pull now rebases by default.** Signing, credential helpers and local include files need review because v1 only managed Git on request and v2 manages it by default.

V2 uses tmux exclusively. Existing Screen files remain unmanaged. Tmux keeps the prefix, mouse, pane numbering, working-directory splits, prefix h/j/k/l, S/V, N/Q/D and pane styling. Prefix H shows updated quick help, ? lists bindings, r reloads and f opens the project picker. The beginner status and welcome banner were retired. Ctrl-H/J/K/L replace Alt pane movement. Use prefix | or - for splits in place of the direct Alt bindings. TPM supplies restoration, navigation and yank. Select the PB iTerm2 profile manually.

## Editors

| V1 behavior | V2 disposition |
| --- | --- |
| Catppuccin, Fugitive, Git signs, status line, syntax, Telescope and LSP | Catppuccin and Fugitive explicitly restored. LazyVim supplies the remaining integrations and its completion stack. |
| Two spaces, column 100, scrolling margins, persistent undo, matching brackets and swap preferences | Explicit options. Neovim owns the undo location. LazyVim supplies common defaults such as relative numbers and last-position restoration. |
| Ctrl-arrow resize, Ctrl-H/J/K/L movement, Option word motions, Command line boundaries | Mapped. Terminal delivery of Option and Command keys depends on the client. |
| Visual J/K, indentation, centered scrolling and search, paste without yank, clipboard y/Y | Mapped. Normal-mode delete without yanking moved to Space x d to leave the debugger group available. Visual Space d is retained. |
| Space b n/p/l and b d | Next, previous and list restored. Buffer deletion uses LazyVim. Previous buffer takes precedence over LazyVim's buffer pin shortcut. |
| Space w/q/Q, e, ev/sv, Escape | Use Ctrl-S or :write, :quit and :qa! explicitly. LazyVim owns window, quit, explorer and search groups. Edit the source Lua files and restart instead of sourcing the whole plugin bootstrap. Escape handling is delegated to LazyVim. |
| Automatic insert, padding lines, global whitespace stripping | Intentionally removed. Formatting is filetype-specific. |
| VS Code fonts, theme, icons, Prettier and Git preferences | Restored with theme and icon extensions. Added Java, GraphQL, YAML and ESLint. Ruby and ERB removed. Cosmetic animations, explorer confirmation overrides and blanket whitespace trimming omitted. |

The Neovim lockfile contains only LazyVim and lazy.nvim. Capture the full resolved plugin set after a successful sync. Java, TypeScript, GraphQL, Mason and tmux integration still require live acceptance.

## Provisioning and agents

- Homebrew and APT replace installer switches. Linux desktop regains Wayland clipboard and libsecret packages. Both Linux profiles include rsync, gawk, Python, netcat and archive support. Headless skips graphical dependencies. The old opt-out switches, archive bootstrap and uninstall script have no direct v2 equivalent.
- Claude agents, instructions, rules, settings and six reusable skills are represented. Local settings and evaluation output are excluded. Work Mac skips settings and Codex. Personal profiles receive both clients' config. The AI binaries are optional installs.
- All seven Codex skill directories carry over, including executable review scripts. Codex settings are create-only. The original rules directory was empty. No machine-local execution policies or authentication data were imported.
- The prior setup linked files directly. V2 copies files. Editing a target requires re-adding plain files or editing the source template. The v1 files are available from [the recovery revision](cutover.md#recovering-v1-files).

## Local-only gap

The inspected Mac had 14 additional shell aliases outside the shared modules and explicit retirement list. Four referenced Rails. Review the other ten locally along with PATH additions and sourced files. Their definitions are deliberately absent from this repository. Two old toolkit source lines must not be carried into the new local override file. Preserve the old shell file and linked paths before applying.
