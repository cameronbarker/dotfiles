# Chezmoi Migration Plan

Single source of truth for rebuilding this dotfiles repo around chezmoi, mise, Antidote and LazyVim. This file replaces `PLAN.md`, which should be treated as obsolete.

Goal: a fast, consistent, low-maintenance dev environment on every machine I use, tuned for Java, Node and GraphQL work, with Neovim as the primary editor.

## 1. Decisions (final)

| Area | Decision | Replaces |
|---|---|---|
| Dotfile manager | chezmoi, copy mode, source dir `~/.dotfiles` with `.chezmoiroot` = `home` | `install.sh` symlinks, marker editing, `bootstrap.sh`, `uninstall.sh` |
| Runtime manager | mise (+ direnv) | asdf |
| Shell history | Native zsh history | Atuin (removed entirely) |
| Zsh plugins | Antidote with a static bundle | oh-my-zsh (not used), hand-sourced plugins |
| Prompt | Starship (kept) | none |
| Primary editor | Neovim on LazyVim | vim-plug `.vimrc` |
| Rails | Dropped | `rails.sh`, Rails aliases, Ruby VSCode settings, Starship Ruby segment |
| Terminal | iTerm2 on every machine | none |
| Projects root | `~/Projects` | none |
| AI tools | Codex on personal machines, Claude Code on work Mac | single `AI_CLI=codex` default |
| Git | Out of scope for this effort. No git commands are run as part of the plan | none |

### Machine profiles

| Profile | OS | Notes |
|---|---|---|
| `work-mac` | macOS | Homebrew and github.com reachable. Managed Claude settings exist at the system level |
| `personal-mac` | macOS | Full control |
| `linux-desktop` | Debian/Ubuntu | GUI available |
| `linux-headless` | Debian/Ubuntu | Proxmox, LXC and servers. Minimal package set, no fonts, no GUI tools |

`chezmoi init` prompts once (via `promptStringOnce` and `promptChoiceOnce`) for:

- `machine`: one of the four profiles above
- `name` and `email`
- derived values: `isWork`, `isMac`, `isHeadless`, `aiCli` (`claude` on work-mac, `codex` elsewhere)

### Assumptions to confirm

1. On `work-mac`, apply user-level Claude config (`CLAUDE.md`, `rules/`, `skills/`, `agents/`) but never `settings.json`, since managed settings own it. Skip Codex config there.
2. On personal machines, apply both Claude and Codex config.
3. Config content for tmux, starship, shell modules and git aliases stays as-is unless a phase says otherwise.

## 2. Target repo layout

```
~/.dotfiles/
  .chezmoiroot                 # contains home
  .chezmoiexternal.toml         # at repo root of source state, see phase 4
  home/
    .chezmoi.toml.tmpl          # machine prompts and derived data
    .chezmoiignore             # OS and profile based excludes
    .chezmoiexternal.toml.tmpl  # antidote, tpm, nvim, moor, checksums
    .chezmoiscripts/            # run_onchange_ and run_once_ scripts
    dot_zshrc.tmpl
    dot_zsh_plugins.txt
    dot_tmux.conf
    dot_screenrc
    dot_gitconfig.tmpl
    dot_gitignore_global
    dot_config/
      pb/                      # shell toolkit (was .terminal + terminal/)
        init.sh
        terminal/*.sh
        snippets/
        prompts/
      starship.toml
      eza/theme.yml
      mise/config.toml.tmpl
      nvim/                    # LazyVim
      lazygit/config.yml
      gh-dash/config.yml
      tmux/                    # helper scripts such as sessionizer
    dot_claude/                # per profile via .chezmoiignore
    dot_codex/
  Brewfile                     # referenced by the brew script
  docs/
  README.md CHANGELOG.md AGENTS.md CONTRIBUTING.md
  .github/workflows/ci.yml
  .pre-commit-config.yaml justfile .editorconfig .shellcheckrc
```

Path fix required: `_PB_TERMINAL_DIR`, `_PB_SCAFFOLDS_DIR` and `PB_DOTFILES_DIR` currently assume the repo root. They must point at `~/.config/pb` (and `PB_DOTFILES_DIR` at the chezmoi source dir).

## 3. File mapping

| Today | Target |
|---|---|
| `.terminal` | `home/dot_config/pb/init.sh` |
| `terminal/*.sh` | `home/dot_config/pb/terminal/*.sh` |
| `snippets/`, `prompts/` | `home/dot_config/pb/snippets/`, `.../prompts/` |
| `.tmux.conf` | `home/dot_tmux.conf` |
| `.screenrc` | `home/dot_screenrc` |
| `.gitconfig` | `home/dot_gitconfig.tmpl` |
| `starship.toml` | `home/dot_config/starship.toml` |
| `eza/theme.yml` | `home/dot_config/eza/theme.yml` |
| `.vimrc` | retired, replaced by `home/dot_config/nvim/` (LazyVim) |
| `.claude/` | `home/dot_claude/` (runtime dirs excluded in `.chezmoiignore`) |
| `.codex/` | `home/dot_codex/` |
| `vscode.jsonc` | trimmed secondary-editor template, OS specific target path |
| `install.sh`, `bootstrap.sh`, `uninstall.sh` | deleted at the end, replaced by chezmoi |
| `validation.sh` | reduced to a tool-presence check, plus `chezmoi verify` |
| `terminal/atuin.sh`, `terminal/rails.sh` | deleted |

## 4. Phases

Each phase is independently verifiable. After every phase run `chezmoi diff` and `chezmoi apply --dry-run -v` before a real apply. Propose commits at the end of each phase for my approval.

### Phase 0: Baseline

- Record shell startup time: `for i in 1 2 3 4 5; do /usr/bin/time zsh -i -c exit; done`. Save to `docs/baseline.md`.
- Inventory what is installed today per machine (`brew list`, `apt list --installed`, `asdf current`).
- Copy the old installer outputs aside so rollback is possible: `~/.zshrc`, `~/.tmux.conf`, `~/.gitconfig`, `~/.config/nvim`, `~/.claude` (non-runtime parts).

Done when: baseline numbers and a per-machine inventory exist.

### Phase 1: Chezmoi scaffold

- Install chezmoi via Homebrew on macOS and via release binary with checksum (or `apt` where available) on Linux.
- Add `.chezmoiroot` (`home`), set `sourceDir = "~/.dotfiles"` in the chezmoi config.
- Write `home/.chezmoi.toml.tmpl` with the prompts and derived values from section 1.
- Write `home/.chezmoiignore` with profile logic:
  - ignore `dot_codex` on `work-mac`
  - ignore `dot_claude/settings.json` on `work-mac`
  - ignore GUI-only files on `linux-headless`
  - ignore macOS-only files on Linux
- Run `chezmoi doctor` and `chezmoi apply --dry-run -v` on a throwaway user or container first.

Done when: `chezmoi doctor` is clean and a dry run on an empty home produces the expected file list.

### Phase 2: Port existing files unchanged

Goal: parity first, improvements later.

- Move files per the mapping table without editing their content, except for the path fixes below.
- Update `_PB_TERMINAL_DIR`, `_PB_SCAFFOLDS_DIR` and `PB_DOTFILES_DIR` for the new location. Update `pb update` to run `chezmoi update`.
- Create `dot_zshrc.tmpl`: sources `~/.config/pb/init.sh` and a `~/.zshrc.local` for machine-specific additions. This removes the marker-based rc editing (`strip_rc_blocks`, `ensure_zshrc`, nvim PATH marker).
- Make `dot_gitconfig.tmpl` use `{{ .name }}` and `{{ .email }}` instead of the hardcoded values.
- Remove `core.compression = 9`, rename or remove the destructive `trim` alias, and add the missing `dot_gitignore_global`.

Done when: a fresh apply on the personal Mac gives a shell and tools that behave exactly like today (check against the Phase 0 baseline).

### Phase 3: Package installation

- Write `Brewfile` with these groups, annotated by comment:
  - core: `chezmoi`, `git`, `gh`, `jq`, `yq`, `ripgrep`, `fd`, `fzf`, `bat`, `eza`, `zoxide`, `starship`, `tmux`, `neovim`, `mise`, `direnv`, `git-delta`, `lazygit`, `gh-dash` (as extension), `just`, `pre-commit`, `shellcheck`, `shfmt`, `gitleaks`
  - extras: `btop`, `dust`, `xh`, `hyperfine`, `tldr`, `lazydocker`
  - casks: `iterm2`, `font-meslo-lg-nerd-font`
- Add `home/.chezmoiscripts/run_onchange_before_10-install-brew.sh.tmpl` on macOS. The script embeds a hash of the Brewfile so it re-runs only when the Brewfile changes.
- Add `run_onchange_before_10-install-apt.sh.tmpl` for Debian and Ubuntu with two package lists (desktop and headless). Include `build-essential` and `git` because LazyVim needs a compiler for treesitter.
- Add `run_once_after_` scripts: set zsh as login shell, enable unattended-upgrades (Linux only, skipped on `linux-desktop` if unwanted).
- Install tools missing from apt (`delta`, `lazygit`, `mise`, `starship`, `gh-dash`) through `.chezmoiexternal.toml` archives with checksums or through mise.

Done when: a new macOS user and a new Debian container each reach the expected tool set with a single `chezmoi init --apply`.

### Phase 4: Externals

`.chezmoiexternal.toml.tmpl` entries:

| Item | Type | Notes |
|---|---|---|
| Antidote | git-repo | `~/.antidote`, shallow clone, weekly refresh |
| TPM | git-repo | `~/.tmux/plugins/tpm` |
| moor (Linux) | archive/file | pinned version, SHA-256 |
| Neovim (Linux) | archive | release tarball, pinned, SHA-256. Distro nvim is too old for LazyVim |
| fonts (Linux desktop) | archive | Meslo Nerd Font to `~/.local/share/fonts` |

Pins live in one `versions` data file so upgrades are a one-line change.

Done when: re-running `chezmoi apply` is a no-op and a version bump changes exactly one file.

### Phase 5: Shell experience

- **History** in `terminal/history.sh`: `HISTSIZE=100000`, `SAVEHIST=100000`, `setopt share_history hist_ignore_all_dups hist_reduce_blanks inc_append_history`.
- **Antidote**: `home/dot_zsh_plugins.txt` in this order:
  1. `zsh-users/zsh-completions`
  2. `Aloxaf/fzf-tab`
  3. `zsh-users/zsh-autosuggestions`
  4. `zsh-users/zsh-syntax-highlighting` (last)

  Add a `run_onchange_` script that regenerates the static bundle when the plugin list changes. The `.zshrc` template sources the bundle.
- **Completions**: `compinit` with a once-a-day dump check, `setopt auto_cd auto_pushd`.
- **fzf**: set `FZF_DEFAULT_COMMAND`, `FZF_CTRL_T_COMMAND`, `FZF_ALT_C_COMMAND` to use `fd` with `--hidden --follow --exclude .git`.
- **mise and direnv**: new `terminal/runtimes.sh` with guarded `mise activate zsh` and `direnv hook zsh`. Add `home/dot_config/mise/config.toml.tmpl` with global tools (Node LTS, Java LTS). Existing `.tool-versions` files keep working. Remove asdf references from docs and PATH.
- **Starship**: fix `format` so language modules actually render. Add `$nodejs$java$docker_context$kubernetes`, remove the Ruby section, keep AWS disabled.
- **Helpers**: `extract()` handles `.tgz`, `.tar.zst`, `.7z` and returns non-zero on unknown formats, and `ff` uses `fd`.
- **Removals**: delete `terminal/atuin.sh`, `terminal/rails.sh`, and every Atuin, asdf and Rails reference (README, `validation.sh`, alias records in `utilities.sh`, `_ui_help_category_style`).
- **Startup budget**: at most 150 ms added over the Phase 0 baseline. If exceeded, defer plugins with `romkatv/zsh-defer` and cache `eval` output.

Done when: autosuggestions, fzf-tab and highlighting work in iTerm2, `cd` into a project with `.tool-versions` or `mise.toml` switches versions, and startup is within budget.

### Phase 6: Git

`dot_gitconfig.tmpl` additions:

```ini
[core]
    pager = delta
    excludesfile = ~/.gitignore_global
[interactive]
    diffFilter = delta --color-only
[delta]
    navigate = true
    side-by-side = true
[diff]
    algorithm = histogram
    colorMoved = default
[merge]
    conflictstyle = zdiff3
[rerere]
    enabled = true
[rebase]
    autoStash = true
    autoSquash = true
[pull]
    rebase = true
[fetch]
    all = true
[branch]
    sort = -committerdate
[commit]
    verbose = true
[help]
    autocorrect = prompt
[push]
    followTags = true
```

- Identity comes from the chezmoi data (`name`, `email`), so no `includeIf` is needed.
- Replace `brname` with `branch --show-current`.
- SSH commit signing (`gpg.format = ssh`) once a key location is chosen per machine type.
- Add `dot_config/lazygit/config.yml` using delta, and a minimal `gh-dash` config.
- Keep the `gca`, `ga`, `gt`, `gf` shell aliases for now, review for collisions with `gc` conventions.

Done when: `git diff` renders through delta, repeated rebase conflicts resolve through rerere, and `git config user.email` is correct on each profile.

### Phase 7: tmux and iTerm2

- Replace the beginner status line with session, window list and git branch.
- Add TPM plugins: `tmux-resurrect`, `tmux-continuum`, `vim-tmux-navigator`, `tmux-yank`. A `run_once_after_` script runs TPM install.
- Add `bind r source-file ~/.tmux.conf` and `set -g allow-passthrough on`.
- Add `~/.config/tmux/sessionizer`: `fd` over `~/Projects`, pick with fzf, create or switch to a named session. Bind to `prefix + f` and alias as `ts` in `terminal/tmux.sh`.
- Resolve the `M-h/j/k/l` and `M-\` bindings. Prefer `C-h/j/k/l` through vim-tmux-navigator. If keeping Alt bindings, set iTerm2 Left Option to Esc+ via a dynamic profile (macOS only, `~/Library/Application Support/iTerm2/DynamicProfiles/`).
- Ship an iTerm2 dynamic profile with the Meslo Nerd Font and Option-as-Meta.

Done when: killing and relaunching tmux restores sessions and `C-h/j/k/l` crosses Neovim and tmux splits.

### Phase 8: Neovim (LazyVim)

- Start from the LazyVim starter in `home/dot_config/nvim/`. Commit `lazy-lock.json`.
- Requirements: Neovim 0.11 or newer (pinned release on Linux), `git`, a C compiler, `ripgrep`, `fd`, a Nerd Font, `lazygit`.
- Enable LazyVim extras: `lang.java`, `lang.typescript`, `lang.json`, `lang.yaml`, `lang.docker`, `lang.markdown`, `lang.toml`, `formatting.prettier`, `linting.eslint`, `editor.telescope` (or picker), `util.dot`. Add GraphQL via Mason (`graphql-language-service-cli`).
- Port personal preferences from the old `.vimrc` into `lua/config/options.lua` and `keymaps.lua`:
  - `<Space>` leader, window navigation, line-move in visual mode, centered scrolling, paste-without-yank, `<leader>y`
  - macOS Option/Cmd navigation mappings, if still wanted
  - keep 2-space indent and `colorcolumn=100`
- Do **not** port: `startinsert` on open, the padding-blank-line hack, the global trailing-whitespace strip (use conform.nvim and a Markdown-safe rule instead).
- Add a soft `:checkhealth` check to the validation script.

Done when: Java, TypeScript and `.graphql` files each give diagnostics, completion, go-to-definition and format-on-save.

### Phase 9: Secondary editor configs

- Keep a trimmed `vscode.jsonc` (formatting, fonts, theme, git) for occasional use. Remove Ruby, Rails and ERB settings and Rails extensions.
- Add Java, GraphQL, YAML and ESLint sections and an extensions list, with a `pb install extensions` helper.
- Set `IDE` to a value that matches how it is actually used (Cursor, VS Code, or unset), and make `EDITOR` and `VISUAL` point at `nvim` directly instead of the `vim` alias.

Done when: opening a project in the secondary editor needs no manual setup.

### Phase 10: AI tooling per machine

- `dot_claude` and `dot_codex` are applied per profile through `.chezmoiignore`, following the assumptions in section 1.
- Template `AI_CLI` from `aiCli` (`claude` on work-mac, `codex` elsewhere). `ai()` keeps working unchanged.
- Update `pb install` to support `claude` and `codex` (use package managers or documented installers, verifying checksums where the vendor provides them).
- Deduplicate shared rules between `.claude/rules` and `.codex/AGENTS.md`, or generate one from the other.
- Update `AGENTS.md` and `.claude/` skills that describe the old layout (`install.sh`, symlinks, `master` vs `main`).

Done when: both CLIs pick up their config on the right machines and `ai` launches the correct one.

### Phase 11: Quality gates and CI

- `.pre-commit-config.yaml`: shellcheck, shfmt, gitleaks, end-of-file-fixer, check-merge-conflict.
- `.shellcheckrc`, `.editorconfig`, and a `justfile` with `lint`, `fmt`, `test`, `docker-test`, `apply-dry`.
- `.github/workflows/ci.yml`:
  - lint job: shellcheck and shfmt over `home/dot_config/pb/**` and scripts
  - template job: `chezmoi execute-template` over every `*.tmpl` for each profile's data
  - install matrix: `debian:12` and `ubuntu:24.04` containers running `chezmoi init --apply --source` for `linux-headless`
  - macOS runner running the same for `personal-mac`
- Keep a small `validation.sh` (or `just verify`) that checks tools are on PATH and `chezmoi verify` passes.

Done when: a PR containing a broken template or a failing script fails CI.

### Phase 12: Cutover and retirement of the old installer

Cutover order: personal Mac, then Linux desktop, then headless Linux, then work Mac last.

For each machine:

1. Run Phase 0 backups.
2. `chezmoi init --apply` with `--dry-run` first, review `chezmoi diff`.
3. Open a new shell, check startup time and the core workflows (git, tmux, Neovim, mise).
4. Remove leftovers from the old installer: marker lines in `~/.zshrc`, stale symlinks, `~/.vim/plugged`, `~/.atuin`, `~/.asdf` once mise is confirmed.

After the last machine is verified:

- Delete `install.sh`, `bootstrap.sh`, `uninstall.sh`, `.vimrc`, `.terminal`, `terminal/atuin.sh`, `terminal/rails.sh`, and the old `PLAN.md`.
- Keep a short documented bootstrap command: `brew install chezmoi && chezmoi init --apply <repo>`, with the `get.chezmoi.io` one-liner as a fallback for machines without a package manager (flag the trust tradeoff in the README).
- `pb update` becomes `chezmoi update`.

Rollback: nothing destructive runs until `apply`, backups from Phase 0 exist, and the old installer stays in place until every machine is verified.

### Phase 13: Docs and cleanup

- Rewrite `README.md` for the chezmoi workflow: bootstrap, daily edit loop (`chezmoi edit --apply`), `chezmoi re-add` for drift, machine profiles, tool list.
- Add `docs/cheatsheet.md` covering tmux, lazygit, Neovim, fzf-tab and mise.
- Update `CHANGELOG.md`, `CONTRIBUTING.md`, `AGENTS.md` and `docs/ai/*` to the new layout.
- Decide whether to simplify `terminal/ui.sh` (about 1000 lines for help rendering) in favor of an fzf or gum picker.
- Update `~/CLAUDE.md` to drop the oh-my-zsh and asdf mentions (this file lives outside the repo).

## 5. Bugs from the review and where they land

| Issue | Resolution |
|---|---|
| `ln -sf` nests links on re-run | Obsolete once chezmoi replaces symlinking |
| Starship modules hidden by `format` | Phase 5 |
| Atuin half-removed, docs and validation drift | Phase 5 (removed everywhere) |
| Stale install flags and CHANGELOG entries | Phase 12 and 13 |
| Neovim plugins installed but unconfigured, missing undodir | Obsolete, replaced by LazyVim in Phase 8 |
| `startinsert`, whitespace strip, padding-line hack | Phase 8 (not ported) |
| Risky and slow git settings, missing `.gitignore_global` | Phase 2 and 6 |
| `curl \| sh` and unverified binaries | Phases 3 and 4 (package managers and checksummed externals) |
| No CI | Phase 11 |
| Rails and Ruby leftovers | Phase 5 and 9 |

## 6. Suggested order and effort

| Order | Phase | Effort | Risk |
|---|---|---|---|
| 1 | 0 Baseline | 0.5 hr | Low |
| 2 | 1 Chezmoi scaffold | 2 hrs | Low |
| 3 | 2 Port existing files | 3 hrs | Medium (path assumptions) |
| 4 | 3 Packages | 3 hrs | Low |
| 5 | 4 Externals | 2 hrs | Medium (checksum upkeep) |
| 6 | 11 Quality gates and CI | 3 hrs | Low |
| 7 | 5 Shell experience | 3 hrs | Medium (startup time) |
| 8 | 6 Git | 2 hrs | Low |
| 9 | 7 tmux and iTerm2 | 2 hrs | Low |
| 10 | 10 AI tooling | 2 hrs | Low |
| 11 | 8 Neovim (LazyVim) | 4 to 6 hrs | Medium |
| 12 | 9 Secondary editor | 1 hr | Low |
| 13 | 12 Cutover | 3 hrs | Medium |
| 14 | 13 Docs and cleanup | 2 hrs | Low |

CI moves up to position 6 so later phases are covered by tests.

## 7. Risks

- **Startup time regression** from Antidote plugins, mise and direnv. Mitigation: baseline, 150 ms budget, deferral and cached `eval`.
- **Tools that write into managed files** (Claude Code rewrites `settings.json`, installers append to `.zshrc`). Mitigation: `.zshrc.local`, `chezmoi re-add`, and ignoring `settings.json` on `work-mac`.
- **Copy-mode edit flow** is less immediate than symlinks. Mitigation: `chezmoi edit --apply`, and a shell alias for the edit-and-apply loop.
- **LazyVim upgrades** can change defaults. Mitigation: commit `lazy-lock.json` and pin Neovim.
- **Checksum maintenance** for pinned externals. Mitigation: one versions data file and a `just bump` helper.
- **Work Mac policy drift** (managed settings, proxies). Mitigation: profile-aware ignores and testing the work profile last.
- **Template mistakes** break a machine at apply time. Mitigation: `chezmoi execute-template` in CI for every profile, and mandatory dry runs.

## 8. Definition of done

- One command bootstraps any of the four profiles from a clean machine.
- Re-running `chezmoi apply` changes nothing.
- Shell startup is within 150 ms of the Phase 0 baseline.
- Java, TypeScript and GraphQL files work end to end in Neovim.
- CI passes on Debian, Ubuntu and macOS.
- No references to Atuin, asdf, Rails, vim-plug or the old installer remain in the repo or docs.
