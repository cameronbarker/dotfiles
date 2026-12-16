# Dotfiles v2

Chezmoi copies the files under [home/](home/) into your home directory. The same checkout configures macOS, Debian and Ubuntu. Zsh loads the PB toolkit, Antidote plugins and Starship. Mise manages Java and Node. Neovim uses LazyVim.

**Upgrading an existing machine?** Start with the [migration test guide](docs/migration-test-guide.md). See the [parity audit](docs/parity-audit.md) for changed behavior. The v1 files were retired. If your machine still links to this checkout, see [recovering v1 files](docs/cutover.md#recovering-v1-files) before opening a new shell. Make all v2 edits under `home/`.

## Choose a profile

| Profile | Packages and desktop | AI configuration | `ai` |
| --- | --- | --- | --- |
| `personal-mac` | Homebrew, iTerm2, Meslo, VS Code settings | Codex and Claude | Codex |
| `work-mac` | Same Mac tools | Claude instructions, skills, agents and rules only | Claude |
| `linux-desktop` | APT, Meslo and VS Code settings | Codex and Claude | Codex |
| `linux-headless` | CLI tools, unattended upgrades on systemd | Codex and Claude | Codex |

The work profile leaves existing Codex files and managed Claude settings alone. Profile exclusions do not delete files previously installed by another profile.

## Start from this checkout

Run these commands from the repository root. Use `~/.dotfiles` for a new checkout. Chezmoi records the actual path so an existing clone can stay where it is. Choose the machine, name and email at initialization. Run `chezmoi init --prompt` to change them.

### One-liner from main (mutable, not verified)

```sh
curl -fsSL https://raw.githubusercontent.com/cameronbarker/dotfiles/main/bootstrap.sh | bash
```

Same pattern as `curl -fsSL https://chatgpt.com/codex/install.sh | sh`: the script is piped in with no flags, so bootstrap assumes `--no-verify` and prints a warning. Use `bash`, not plain `sh` — this script needs Bash.

Proxmox / root: same command (bootstrap uses `apt-get` directly when uid 0).

During the v2 rollout, point at the branch until it is merged:

```sh
curl -fsSL https://raw.githubusercontent.com/cameronbarker/dotfiles/v2/bootstrap.sh | bash -s -- --ref v2
```

Pass profile prompts non-interactively when you already know them:

```sh
curl -fsSL https://raw.githubusercontent.com/cameronbarker/dotfiles/v2/bootstrap.sh | bash -s -- \
  --ref v2 --machine personal-mac --name "Your Name" --email you@example.com
```

After the shell helpers are installed, run the same update path through:

```sh
pb update
```

### Manual install from a clone

On a fresh Mac with Homebrew, run

```sh
brew install chezmoi
chezmoi init --source "$PWD" --apply
```

On a fresh Debian or Ubuntu machine with sudo access, run

```sh
sudo apt-get update
sudo apt-get install -y ca-certificates curl git jq
./scripts/linux-bootstrap.sh --apply
```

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

See [shortcuts](docs/cheatsheet.md), [contributing](CONTRIBUTING.md), the [Brewfile](Brewfile), [Linux packages](home/.chezmoiscripts/run_onchange_before_10-install-apt.sh.tmpl), and [release pins](home/.chezmoidata/versions.json).
