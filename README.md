# Dotfiles v2

Chezmoi copies the files under [home/](home/) into your home directory. The same checkout configures macOS, Debian and Ubuntu. Zsh loads the PB toolkit, Antidote plugins and Starship. Mise manages Java and Node. Neovim uses LazyVim.

**Upgrading an existing machine?** Start with the [migration test guide](docs/migration-test-guide.md). See the [parity audit](docs/parity-audit.md) for changed behavior. The v1 files were retired. If your machine still links to this checkout, see [recovering v1 files](docs/cutover.md#recovering-v1-files) before opening a new shell. Make all v2 edits under `home/`.

## Choose a profile

| Profile | Packages and desktop | AI configuration | `ai` |
| --- | --- | --- | --- |
| `personal-mac` | Homebrew, iTerm2, Meslo, VS Code settings | Codex and Claude | Codex |
| `work-mac` | Same Mac tools | Claude instructions, skills, agents and rules only | Claude |
| `linux-desktop` | APT, Meslo and VS Code settings | Codex and Claude | Codex |
| `linux-headless` | CLI tools for all users. Root also installs APT packages and enables unattended upgrades on systemd. | Codex and Claude | Codex |

The work profile leaves existing Codex files and managed Claude settings alone. Profile exclusions do not delete files previously installed by another profile.

## Start from this checkout

Run these commands from the repository root. Use `~/.dotfiles` for a new checkout. Chezmoi records the actual path so an existing clone can stay where it is. Bootstrap lists the four profiles and asks for a number. Name and email default to `Cameron Barker` and `barker.cameron@gmail.com` for Git commits; press Enter to keep them or type a replacement. Run `chezmoi init --prompt` to change them.

### One-liner from `main` (mutable, not verified)

```sh
curl -fsSL https://raw.githubusercontent.com/cameronbarker/dotfiles/main/bootstrap.sh | bash
```

Bootstrap defaults to `main`. When piped into Bash without `--sha256`, it assumes `--no-verify` and prints a warning. If your Chezmoi checkout still tracks the `v2` branch, [switch it to `main`](docs/cutover.md#switch-an-existing-chezmoi-checkout-to-main).

On a fresh Mac, bootstrap installs the Xcode Command Line Tools and Homebrew when they are missing. Accept the Apple dialog, enter your password if Homebrew asks, and leave the terminal open until it finishes.

For a headless Debian or Ubuntu host, use the same command as root or as a regular user. Choose `4` or `linux-headless` when prompted, or replace `bash` with `bash -s -- --machine linux-headless`. Run it as the account whose home you want to configure.

- **Root** installs packages directly with APT, enables unattended upgrades on systemd and can change the login shell in an interactive session.
- **Regular users** never invoke sudo during headless setup, even when it is installed. Mise provides tools such as ripgrep, fd, bat and fzf in your home directory. Setup leaves system packages, services and the login shell alone.

For a restricted account, have trusted CA certificates, curl, tar and either jq or chezmoi available before starting. Git enables checkout updates and plugin downloads. If Git, zsh or tmux is missing, setup reports which plugins it skipped. Run `chezmoi apply` once the tools are available. If Mise reports a failed download, retry with `mise install --yes`.

Pass profile prompts non-interactively when you already know them:

```sh
curl -fsSL https://raw.githubusercontent.com/cameronbarker/dotfiles/main/bootstrap.sh | bash -s -- \
  --machine personal-mac --name "Your Name" --email you@example.com
```

After the shell helpers are installed, `pb update` pulls and applies changes from the branch your Chezmoi checkout tracks.

```sh
pb update
```

### Manual install from a clone

Run the install commands below from a checkout of `main`. To create a new checkout, run

```sh
git clone --branch main https://github.com/cameronbarker/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

On a Mac that already has Homebrew, run

```sh
brew install chezmoi
chezmoi init --source "$PWD" --apply
```

On a fresh Debian or Ubuntu desktop with sudo access, run

```sh
sudo apt-get update
sudo apt-get install -y ca-certificates curl git jq
./scripts/linux-bootstrap.sh --apply
```

For a headless checkout with curl, tar, CA certificates and jq installed, run `./scripts/linux-bootstrap.sh --promptChoice machine=linux-headless --apply`. With chezmoi already installed, use `chezmoi init --source "$PWD" --promptChoice machine=linux-headless --apply`.

The Linux helper verifies the pinned chezmoi archive on amd64 or arm64. Run the helper as the target user. Only package and system setup need elevated privileges. The upstream `get.chezmoi.io` installer is another option if you trust executing downloaded code directly. Prefer a tagged release with `--sha256` when you need a reproducible bootstrap.

The first apply installs packages, fetches plugins, creates `~/Projects`, and offers a login shell change in interactive terminals. On macOS select **PB** in iTerm2. Open a fresh zsh session, then run

```sh
pb install "$AI_CLI"
pb install extensions  # optional, requires the editor CLI
nvim
```

Allow plugin installation to finish. Run `:Mason` and `:checkhealth`. For GraphQL, supply the project's schema and document globs in its GraphQL configuration. Authenticate GitHub and AI clients separately. Keep credentials outside the checkout.

## Daily use

| Task | Command |
| --- | --- |
| Review pending changes | `chezmoi diff` and `chezmoi apply --dry-run -v` |
| Edit and apply a managed file | `chezmoi edit --apply ~/.tmux.conf` or `ce ~/.tmux.conf` |
| Capture local edits to a plain file | `chezmoi re-add ~/.tmux.conf` |
| Update the checkout and apply | `pb update` |
| Inspect drift and missing tools | `./validation.sh` |
| List PB functions and aliases | `pb` and `pb aliases` |

Edit templates in the checkout to preserve profile logic. Keep machine-only additions in `~/.zshrc.local`. VS Code is the default secondary editor. Set `IDE=cursor` in that local file to use Cursor for extension installs.

Chezmoi seeds `~/.tweakcc/config.json` on install or update and preserves existing tweakcc config files. Install tweakcc separately if you use it.

See [shortcuts](docs/cheatsheet.md), [contributing](CONTRIBUTING.md), the [Brewfile](Brewfile), [Linux packages](home/.chezmoiscripts/run_onchange_before_10-install-apt.sh.tmpl), and [release pins](home/.chezmoidata/versions.json).
