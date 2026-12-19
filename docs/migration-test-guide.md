# Dotfiles v2 migration test guide

Start on the **personal Mac**. Repeat on Linux desktop, Linux headless, then the work Mac. If you used the old installer, [check for broken links and recover v1 files](cutover.md#recovering-v1-files) before taking a baseline. Use this guide alongside the [cutover procedure](cutover.md) and [parity audit](parity-audit.md).

**Stop before step 4 for a rehearsal.** Steps 1–3 leave the active shell files in place. Installing prerequisites, creating a backup and initializing chezmoi do write to disk. Step 4 changes your home directory and may install packages or change the login shell.

## 1. Check the checkout

Use a terminal outside tmux. Keep this window open throughout the migration. On the original Mac, start here. On other machines use the path to the v2 checkout.

```sh
cd ~/Projects/com.parkerbarker/Dotfiles
pwd
cat .chezmoiroot
command -v zsh
command -v chezmoi
```

- [ ] The path is the intended v2 checkout and the source root is `home`.
- [ ] Zsh is available. On Debian or Ubuntu, ensure curl, jq, git, ca-certificates and the time package are installed before the baseline.
- [ ] On macOS, install the prerequisites with `brew install chezmoi just shfmt shellcheck`. On Linux the helper in step 3 can install it.
- [ ] If another checkout already manages this account through chezmoi, stop and review its configuration before initializing v2.

## 2. Preserve the current experience

```sh
./scripts/baseline.sh
command ls -ld ~/.zshrc ~/.tmux.conf ~/.config/starship.toml ~/.config/nvim ~/.gitconfig
command ls -ld ~/.claude/{CLAUDE.md,settings.json,agents,rules,skills} ~/.codex/skills
tmux list-sessions
```

Missing optional paths or no running tmux server are fine. A failed backup is a blocker.

- [ ] Wait for `Backup complete` and record that path privately. Disregard any earlier incomplete backup. Check that its `.zshrc`, `timing.txt` and copies of your existing managed files are present. Review `links.txt` privately. Valid top-level links are copied by value. Nested links are preserved. Dangling links are recorded without backing up their missing targets.
- [ ] If you use `~/.zshrc.local`, check its backup too. Identify custom PATH entries, exports and aliases to keep. Exclude the old `.terminal` sources and duplicate prompt or runtime hooks.
- [ ] Check for a local `ls` alias that could override eza. Note Git signing, includes and credential helpers that need to survive the migration.
- [ ] Save work in active tmux sessions. Do not kill the server to test restoration.

## 3. Initialize and preview

Choose **one** initialization command from the checkout root. Omit `--apply`.

**macOS or existing chezmoi**

```sh
chezmoi init --source "$PWD"
```

**Linux without chezmoi**

```sh
./scripts/linux-bootstrap.sh
export PATH="$HOME/.local/bin:$PATH"
```

Choose the matching machine, name and email. Then run the following locally. Diffs can contain private information. Previews may download external archives.

```sh
chezmoi source-path
chezmoi execute-template '{{ .machine }} / {{ .aiCli }}'
chezmoi doctor
./scripts/test.sh
chezmoi managed
chezmoi --no-pager diff
chezmoi --no-pager apply --dry-run -v
```

The profile script uses temporary homes and skips downloads and install scripts. It cannot confirm real package installation. Look for `All four profiles passed.` and run `just lint`. If shfmt prints a formatting diff, review it, run `just fmt`, then repeat `just lint`.

| Profile | Expected AI default | Expected preview |
| --- | --- | --- |
| personal-mac | codex | Homebrew, iTerm2 PB profile, Mac VS Code settings, both AI configs |
| linux-desktop | codex | APT, Linux Neovim, fonts, clipboard tools, Linux VS Code, both AI configs |
| linux-headless | codex | No GUI settings or fonts. Root gets APT and unattended upgrades on systemd. Regular users get local CLI tools without sudo or login shell changes. |
| work-mac | claude | Mac tools and Claude guidance, no Codex targets or Claude settings.json |

- [ ] The source path points into this checkout. Profile output matches the table. Resolve relevant doctor errors and any failed profile checks.
- [ ] The preview includes `.tmux.conf` and `.config/tmux/sessionizer`. V2 does not manage `.screenrc` or install GNU Screen. Existing copies may remain.
- [ ] Review file replacements, symlink changes, package lists and account scripts. Stop for an unexpected deletion, a work-policy conflict or a missing backup.

For a long preview use `chezmoi --no-pager diff | less` and press q to exit. An empty preview on a new migration warrants investigation.

**Rehearsal ends here.** Continue only when ready to change this machine.

## 4. Apply and open a new terminal

Follow [Before applying](cutover.md#before-applying) for local overrides, linked directories and the existing Neovim configuration. Skip the backup and initialization already completed. Close editors and AI clients that rewrite managed settings. Preserve original links and directories in a separate location from the baseline copies.

```sh
chezmoi --no-pager diff
chezmoi --no-pager apply --dry-run -v
```

Review the updated preview after moving links. If it matches your expectations, run separately:

```sh
chezmoi apply
```

On a failure, note the failing script and stop before moving to another machine. An apply can partially succeed. Keep the original terminal open. On a Mac choose the **PB** profile in a new iTerm2 window. For a remote system open a second SSH session.

## 5. Check the new shell

```sh
printf '%s\n' "$PB_DOTFILES_DIR" "$EDITOR" "$VISUAL" "$AI_CLI"
cd "$PB_DOTFILES_DIR"
whence -v pb ai ts ls l ll
pb aliases
scaffold --list
mise current
node --version
java -version
git config --get user.name
git config --get user.email
git config --get pull.rebase
```

- [ ] The new window opens without errors or duplicate prompts. The checkout path is correct, both editors are `nvim` and the AI default matches step 3.
- [ ] PB help and aliases render. The scaffold list includes `static-html`. Personal shortcuts still work. Try Tab completion, autosuggestions, Ctrl-R history and Ctrl-T file search.
- [ ] In a trusted project with different runtime pins, compare `mise current` before entering, inside and after leaving. Confirm Node and Java follow the project.
- [ ] Git identity and local includes are correct. Pull rebase is enabled. Inspect a local diff with delta. No commit, pull or push is needed.
- [ ] Run `ls`, `l` and `ll` at the checkout root. Expect eza, one and two tree levels, folders first, icons, clickable links and relative times. Hidden files like `.chezmoiroot` appear, while `.git`, permissions and owner columns stay hidden. Compare Git indicators with known changes. Try `l ~/Projects` for repository indicators and `command ls` for native output.
- [ ] On Linux desktop, copy harmless text with `copy migration-check` and paste it into a scratch buffer. On headless hosts, skip desktop clipboard and font checks.
- [ ] If the selected AI client is installed, run `ai --version`. Otherwise record it as pending. Installing it with `pb install "$AI_CLI"` is optional. On work Mac confirm managed settings were untouched.

## 6. Test tmux and Neovim together

Use a disposable project under `~/Projects`. If an existing server still runs v1, use a separate test socket with `tmux -L pb-v2-test -f "$HOME/.tmux.conf" new-session -s check`. Run the picker from inside that session so the main server stays separate.

- [ ] Run `ts`, pick the project and check `pwd`. Press Ctrl-B then f and choose it again. The same session should be reused.
- [ ] Ctrl-B then S and V split in the current directory. Ctrl-B then H shows help and r reloads. The status line shows the session and the branch inside a Git checkout.
- [ ] Open `nvim`, let plugins finish installing, then run `:checkhealth` and `:Mason`. Open a vertical split with `:vsplit`. Ctrl-H/J/K/L should cross both editor and tmux splits.
- [ ] Ctrl-B then D detaches. Reattach with `tmux attach` or `tmux -L pb-v2-test attach` for the separate server. Detach tests persistence only.
- [ ] Test actual restoration on a disposable account without valuable sessions or saved snapshots. Save with Ctrl-B then Ctrl-S, restart that account's tmux server and check automatic restoration. Try Ctrl-B then Ctrl-R for manual recovery. Record this check as pending if skipped.

Use scratch files inside trusted, configured projects. Avoid changing tracked files. For each row, check completion, an intentional diagnostic, `gd` on a known symbol and formatting after saving. Undo the temporary error before checking formatting.

| Project | Fixture | Completion | Diagnostic | Definition | Format |
| --- | --- | --- | --- | --- | --- |
| Java | Imported class in a Maven or Gradle project | ☐ | ☐ | ☐ | ☐ |
| TypeScript | Imported function in a project with tsconfig | ☐ | ☐ | ☐ | ☐ |
| GraphQL | Query in a project with a configured schema | ☐ | ☐ | ☐ | ☐ |

If a language fails, inspect `:LspInfo`, `:Mason` and `:ConformInfo` in that buffer. For the secondary editor, check the theme, terminal font and format-on-save if used.

## 7. Check startup time and repeatability

Run once to warm caches, then record five real times. Compare the median, the middle value after sorting.

```sh
zsh -ic exit
for i in 1 2 3 4 5; do /usr/bin/time -p zsh -ic exit; done
cd "$PB_DOTFILES_DIR"
./validation.sh
chezmoi --no-pager diff
chezmoi --no-pager apply --dry-run -v
```

- [ ] Median is within 150 ms of this machine's baseline. The [original Mac target](baseline.md) is 390 ms or less.
- [ ] Review any drift locally. LazyVim may update its lockfile and metadata. Review those changes before adopting them. Avoid blanket re-adds of personal settings.
- [ ] After resolving drift, `chezmoi verify` succeeds and a second dry run proposes no unexpected writes or package installs. Review Neovim health separately because the validation script treats it as advisory.

## 8. Record the decision

Copy this table into private notes. Mark each item pass, fail, pending or not applicable. Record a short reason for skipped checks.

| Machine | Backup | Preview | Shell and Git | tmux | Editors | AI | Median | Drift | Decision |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| personal-mac | | | | | | | | | |
| linux-desktop | | | | | | | | | |
| linux-headless | | | | | | | | | |
| work-mac | | | | | | | | | |

**Proceed** when the applicable workflows pass and the new login works independently. **Hold** for unresolved failures or untested required workflows. **Roll back** if the new shell is unusable, important settings are lost or managed files were affected. Use the original terminal and follow [rollback](cutover.md#rollback). If needed, `/bin/zsh -f` starts a rescue shell without your user startup files. Restore the old startup file last. Keep the backup and any recovered v1 files until all four profiles are accepted.
