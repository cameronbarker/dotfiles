#!/usr/bin/env bash
# Bootstrap cameronbarker/dotfiles with chezmoi.
# Mutable curl|bash installs assume --no-verify and print a warning.
set -euo pipefail

readonly REPO="cameronbarker/dotfiles"
readonly DEFAULT_REF="main"
readonly DEFAULT_DEST="${HOME}/.dotfiles"

REF="${DEFAULT_REF}"
DEST="${DEFAULT_DEST}"
SHA256=""
NO_VERIFY=false
KEEP=false
APPLY=true
MACHINE=""
NAME=""
EMAIL=""

usage() {
  cat <<'EOF'
Usage: bootstrap.sh [OPTIONS] [-- CHEZMOI_ARGS...]

Install cameronbarker/dotfiles via chezmoi. Prefers a git clone at ~/.dotfiles
so `pb update` / `chezmoi update` work afterward. Falls back to a GitHub
archive when git is missing or --sha256 is used for verification.

Options:
  --ref REF         Branch, tag, or commit (default: main)
  --dest DIR        Checkout path (default: ~/.dotfiles)
  --sha256 HASH     Verify the GitHub archive against a SHA-256 digest
  --no-verify       Skip archive verification (required if --sha256 omitted)
  --keep            Keep the temporary download directory on exit
  --no-apply        Stop after ensuring the checkout and chezmoi binary
  --machine PROFILE personal-mac | work-mac | linux-desktop | linux-headless
  --name NAME       Git user.name prompt value
  --email EMAIL     Git user.email prompt value
  -h, --help        Show this help

Verification:
  Without --sha256 you must pass --no-verify (fail closed), except when
  piped from curl with no arguments (then --no-verify is assumed with a warning).

Examples:
  curl -fsSL https://raw.githubusercontent.com/cameronbarker/dotfiles/main/bootstrap.sh | bash
  curl -fsSL .../bootstrap.sh | bash -s -- --machine personal-mac
  curl -fsSL .../bootstrap.sh | bash -s -- --ref v1.2.3 --sha256 <hash>
EOF
}

die() {
  echo "bootstrap.sh: $*" >&2
  exit 1
}

is_commit_ref() {
  [[ "$1" =~ ^[0-9a-fA-F]{7,40}$ ]]
}

is_machine_profile() {
  case "$1" in
  personal-mac | work-mac | linux-desktop | linux-headless) return 0 ;;
  *) return 1 ;;
  esac
}

machine_from_choice() {
  case "$1" in
  1 | personal-mac) printf '%s\n' personal-mac ;;
  2 | work-mac) printf '%s\n' work-mac ;;
  3 | linux-desktop) printf '%s\n' linux-desktop ;;
  4 | linux-headless) printf '%s\n' linux-headless ;;
  *) return 1 ;;
  esac
}

machine_matches_os() {
  case "$(uname -s)" in
  Darwin) [[ "$1" == *-mac ]] ;;
  Linux) [[ "$1" == linux-* ]] ;;
  *) return 1 ;;
  esac
}

while [[ $# -gt 0 ]]; do
  case "$1" in
  --ref)
    [[ $# -ge 2 ]] || die "--ref requires a value"
    REF="$2"
    shift 2
    ;;
  --dest)
    [[ $# -ge 2 ]] || die "--dest requires a value"
    DEST="$2"
    shift 2
    ;;
  --sha256)
    [[ $# -ge 2 ]] || die "--sha256 requires a value"
    SHA256="$2"
    shift 2
    ;;
  --machine)
    [[ $# -ge 2 ]] || die "--machine requires a value"
    MACHINE="$2"
    shift 2
    ;;
  --name)
    [[ $# -ge 2 ]] || die "--name requires a value"
    NAME="$2"
    shift 2
    ;;
  --email)
    [[ $# -ge 2 ]] || die "--email requires a value"
    EMAIL="$2"
    shift 2
    ;;
  --no-verify)
    NO_VERIFY=true; shift
    ;;
  --keep)
    KEEP=true; shift
    ;;
  --no-apply)
    APPLY=false; shift
    ;;
  -h | --help)
    usage
    exit 0
    ;;
  --)
    shift
    break
    ;;
  -*)
    die "unknown option: $1 (try --help)"
    ;;
  *)
    die "unexpected argument: $1 (try --help)"
    ;;
  esac
done

CHEZMOI_ARGS=("$@")

# curl | bash one-liner: piped install with no flags (same UX as codex/install.sh).
if [[ ${#CHEZMOI_ARGS[@]} -eq 0 && ! -t 0 && -z "${SHA256}" && "${NO_VERIFY}" != true ]]; then
  NO_VERIFY=true
fi

if [[ -z "${SHA256}" && "${NO_VERIFY}" != true ]]; then
  die "refusing to install without verification: pass --sha256 HASH or --no-verify"
fi

if [[ "${NO_VERIFY}" == true && ("${REF}" == "main" || "${REF}" == "master" || "${REF}" == "v2") ]]; then
  cat >&2 <<'EOF'
WARNING: Installing from a mutable branch without --sha256.
The contents can change at any time; this is not reproducible.
Prefer a tagged release with an explicit --sha256 digest when you can.
EOF
fi

apt_install() {
  local -a priv=()
  if ((EUID != 0)); then
    [[ "$MACHINE" == linux-desktop ]] && command -v sudo >/dev/null 2>&1 || return 1
    priv=(sudo)
  fi

  "${priv[@]}" apt-get update -qq || return 1
  "${priv[@]}" env DEBIAN_FRONTEND=noninteractive apt-get install -y "$@"
}

ensure_minimal_deps() {
  local need_apt=()

  command -v curl >/dev/null 2>&1 || need_apt+=(curl)
  command -v tar >/dev/null 2>&1 || need_apt+=(tar)
  command -v git >/dev/null 2>&1 || need_apt+=(git)
  command -v jq >/dev/null 2>&1 || need_apt+=(jq)

  if [[ -f /etc/debian_version ]] && command -v apt-get >/dev/null 2>&1; then
    if [[ ! -f /etc/ssl/certs/ca-certificates.crt && ! -d /etc/ssl/certs ]] || ((${#need_apt[@]})); then
      need_apt+=(ca-certificates)
    fi
    # Move the usual profile choice ahead of chezmoi only when an interactive
    # first install needs to decide whether it may use sudo.
    if ((EUID != 0 && ${#need_apt[@]})) && [[ -z "$MACHINE" && "$APPLY" == true &&
      ! -f "${XDG_CONFIG_HOME:-$HOME/.config}/chezmoi/chezmoi.toml" ]]; then
      prompt_machine
    fi
    if ((${#need_apt[@]})) && [[ "$EUID" == 0 || "$MACHINE" == linux-desktop ]]; then
      echo "Installing missing packages: ${need_apt[*]}"
      apt_install "${need_apt[@]}" || die "failed to install: ${need_apt[*]}"
    elif ! command -v chezmoi >/dev/null && ! command -v jq >/dev/null; then
      die "need jq to verify the pinned installer or an existing chezmoi on PATH. For desktop APT setup, pass --machine linux-desktop."
    fi
  fi

  command -v curl >/dev/null 2>&1 || die "curl is required"
  command -v tar >/dev/null 2>&1 || die "tar is required"
}

macos_clt_ready() {
  xcode-select -p >/dev/null 2>&1
}

load_macos_brew() {
  local prefix

  if command -v brew >/dev/null 2>&1; then
    return 0
  fi

  for prefix in /opt/homebrew /usr/local; do
    if [[ -x "${prefix}/bin/brew" ]]; then
      PATH="${prefix}/bin:${prefix}/sbin:${PATH}"
      export PATH
      return 0
    fi
  done
  return 1
}

have_tty() {
  [[ -e /dev/tty ]] && { : </dev/tty; } 2>/dev/null
}

prompt_machine() {
  local choice="" selected=""

  [[ -n "$MACHINE" ]] && return 0
  have_tty || return 0

  while true; do
    cat >&2 <<'EOF'
Choose a machine profile:
  1) personal-mac     Personal Mac. Homebrew, iTerm2, Meslo, VS Code. Codex and Claude.
  2) work-mac         Work Mac. Same Mac tools. Claude only.
  3) linux-desktop    Linux desktop. APT, Meslo, VS Code. Codex and Claude.
  4) linux-headless   Linux server. CLI tools. No desktop apps.
EOF
    read -r -p "Enter 1-4: " choice </dev/tty || die "machine selection cancelled"
    selected="$(machine_from_choice "${choice}" || true)"
    if [[ -z "${selected}" ]]; then
      echo "Enter 1, 2, 3, 4, or a profile name." >&2
      continue
    fi
    if ! machine_matches_os "${selected}"; then
      echo "${selected} does not match this $(uname -s) machine." >&2
      continue
    fi
    MACHINE="${selected}"
    echo "Using profile: ${MACHINE}" >&2
    return 0
  done
}

ensure_macos_clt() {
  local waited=0

  macos_clt_ready && return 0

  echo "Installing Xcode Command Line Tools" >&2
  echo "Accept the macOS dialog and leave this window open." >&2
  xcode-select --install >/dev/null 2>&1 || true

  until macos_clt_ready; do
    if ((waited >= 3600)); then
      die "Command Line Tools are still missing. Finish the installer, then re-run bootstrap.sh"
    fi
    sleep 5
    waited=$((waited + 5))
  done
}

ensure_macos_homebrew() {
  local installer=""

  load_macos_brew && return 0
  ((EUID != 0)) || die "run bootstrap as a normal user so Homebrew can install"
  have_tty || die "Homebrew install needs a terminal for the password prompt"

  echo "Installing Homebrew" >&2
  installer="$(mktemp)"
  if ! curl --fail --location --retry 3 --connect-timeout 30 \
    --proto '=https' --tlsv1.2 \
    -o "${installer}" \
    "https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh"; then
    rm -f "${installer}"
    die "failed to download the Homebrew installer"
  fi

  # curl|bash leaves stdin as a pipe; Homebrew needs a TTY to ask for sudo.
  if ! /bin/bash "${installer}" </dev/tty; then
    rm -f "${installer}"
    die "Homebrew installation failed"
  fi
  rm -f "${installer}"
  load_macos_brew || die "Homebrew is not on PATH after install"
}

ensure_macos_prereqs() {
  [[ "$(uname -s)" == Darwin ]] || return 0
  ensure_macos_clt
  command -v git >/dev/null 2>&1 || die "git is required after installing Command Line Tools"
  ensure_macos_homebrew
}

archive_url_for_ref() {
  local ref="$1"
  printf 'https://github.com/%s/archive/%s.tar.gz' "${REPO}" "${ref}"
}

verify_archive_sha256() {
  local file="$1"
  local expected="$2"
  local actual=""

  expected="$(printf '%s' "${expected}" | tr '[:upper:]' '[:lower:]')"
  if [[ ! "${expected}" =~ ^[0-9a-f]{64}$ ]]; then
    die "--sha256 must be a 64-character hex digest"
  fi

  if command -v sha256sum >/dev/null 2>&1; then
    actual="$(sha256sum "${file}" | awk '{print $1}')"
  elif command -v shasum >/dev/null 2>&1; then
    actual="$(shasum -a 256 "${file}" | awk '{print $1}')"
  else
    die "no SHA-256 tool found (need sha256sum or shasum -a 256)"
  fi

  if [[ "${actual}" != "${expected}" ]]; then
    die "SHA-256 mismatch (expected ${expected}, got ${actual})"
  fi
  echo "SHA-256 verified: ${actual}"
}

TEMP_DIR=""
CLEANED_UP=false

on_exit() {
  if [[ "${CLEANED_UP}" == true ]]; then
    return 0
  fi
  CLEANED_UP=true

  if [[ "${KEEP}" == true && -n "${TEMP_DIR}" && -d "${TEMP_DIR}" ]]; then
    echo "Kept temporary directory: ${TEMP_DIR}" >&2
    return 0
  fi
  if [[ -n "${TEMP_DIR}" && -d "${TEMP_DIR}" ]]; then
    rm -rf "${TEMP_DIR}"
    TEMP_DIR=""
  fi
}

trap on_exit EXIT
trap 'on_exit; exit 130' INT
trap 'on_exit; exit 143' TERM

update_existing_checkout() {
  echo "Updating existing checkout at ${DEST}"

  if [[ "${REF}" != "${DEFAULT_REF}" ]]; then
    git -C "${DEST}" fetch --tags origin "${REF}"
    git -C "${DEST}" switch --detach FETCH_HEAD
    return
  fi

  local upstream="origin/${DEFAULT_REF}"
  git -C "${DEST}" fetch origin "refs/heads/${DEFAULT_REF}:refs/remotes/${upstream}"

  # Earlier bootstrap installs used shallow clones that only fetched v2.
  if [[ "$(git -C "${DEST}" config --get-all remote.origin.fetch)" == "+refs/heads/v2:refs/remotes/origin/v2" ]]; then
    git -C "${DEST}" remote set-branches origin "${DEFAULT_REF}"
  fi

  if git -C "${DEST}" show-ref --verify --quiet "refs/heads/${DEFAULT_REF}"; then
    git -C "${DEST}" switch "${DEFAULT_REF}"
    git -C "${DEST}" merge --ff-only "${upstream}"
    git -C "${DEST}" branch --set-upstream-to="${upstream}"
  else
    git -C "${DEST}" switch --track "${upstream}"
  fi
}

materialize_checkout() {
  local url staging

  if [[ -e "${DEST}/.git" ]]; then
    update_existing_checkout
    return 0
  fi

  if [[ -e "${DEST}" ]]; then
    die "${DEST} exists and is not a git checkout; move it aside or pass --dest"
  fi

  # Prefer git when no archive digest was requested.
  if [[ -z "${SHA256}" ]] && command -v git >/dev/null 2>&1 && ! is_commit_ref "${REF}"; then
    echo "Cloning ${REPO}@${REF} into ${DEST}"
    git clone --depth 1 --branch "${REF}" "https://github.com/${REPO}.git" "${DEST}"
    return 0
  fi

  TEMP_DIR="$(mktemp -d)"
  staging="${TEMP_DIR}/extract"
  mkdir -p "${staging}"
  url="$(archive_url_for_ref "${REF}")"
  echo "Downloading ${url}"
  curl --fail --location --retry 3 --connect-timeout 30 \
    --proto '=https' --tlsv1.2 \
    -o "${TEMP_DIR}/dotfiles.tar.gz" "${url}" || die "download failed for ref ${REF}"

  if [[ -n "${SHA256}" ]]; then
    verify_archive_sha256 "${TEMP_DIR}/dotfiles.tar.gz" "${SHA256}"
  fi

  echo "Extracting archive to ${DEST}"
  tar -xzf "${TEMP_DIR}/dotfiles.tar.gz" -C "${staging}" --strip-components=1 ||
    die "failed to extract archive"
  mkdir -p "$(dirname "${DEST}")"
  mv "${staging}" "${DEST}"

  if command -v git >/dev/null 2>&1 && ! is_commit_ref "${REF}"; then
    echo "Replacing archive tree with a git clone for updates"
    staging="$(mktemp -d)"
    if git clone --depth 1 --branch "${REF}" "https://github.com/${REPO}.git" "${staging}/repo"; then
      rm -rf "${DEST}"
      mv "${staging}/repo" "${DEST}"
      rm -rf "${staging}"
    else
      rm -rf "${staging}"
      echo "Warning: git clone failed; leaving non-git tree at ${DEST}" >&2
    fi
  fi
}

install_chezmoi_linux_pin() {
  local arch url sha tmp
  command -v jq >/dev/null 2>&1 || die "jq is required to install the pinned chezmoi binary"
  arch="$(dpkg --print-architecture 2>/dev/null || true)"
  case "${arch}" in
  amd64 | arm64) ;;
  *) die "unsupported Linux architecture for pinned chezmoi: ${arch:-unknown}" ;;
  esac
  url="$(jq -er --arg arch "${arch}" '.bootstrap[$arch].url' "${DEST}/home/.chezmoidata/versions.json")"
  sha="$(jq -er --arg arch "${arch}" '.bootstrap[$arch].sha256' "${DEST}/home/.chezmoidata/versions.json")"
  tmp="$(mktemp -d)"
  curl -fsSL "${url}" -o "${tmp}/chezmoi.tar.gz"
  if command -v sha256sum >/dev/null 2>&1; then
    echo "${sha}  ${tmp}/chezmoi.tar.gz" | sha256sum --check
  else
    verify_archive_sha256 "${tmp}/chezmoi.tar.gz" "${sha}"
  fi
  mkdir -p "${HOME}/.local/bin"
  tar -C "${HOME}/.local/bin" -xzf "${tmp}/chezmoi.tar.gz" chezmoi
  rm -rf "${tmp}"
}

ensure_chezmoi() {
  if command -v chezmoi >/dev/null 2>&1; then
    return 0
  fi

  case "$(uname -s)" in
  Darwin)
    load_macos_brew || die "Homebrew is required on macOS"
    echo "Installing chezmoi with Homebrew"
    brew install chezmoi
    ;;
  Linux)
    if [[ -f /etc/debian_version ]]; then
      echo "Installing pinned chezmoi into ~/.local/bin"
      install_chezmoi_linux_pin
    else
      die "install chezmoi manually, then re-run bootstrap.sh"
    fi
    ;;
  *)
    die "unsupported OS: $(uname -s)"
    ;;
  esac

  command -v chezmoi >/dev/null 2>&1 || die "chezmoi is not on PATH after install"
}

build_chezmoi_args() {
  local -a args=()
  if [[ -n "${MACHINE}" ]]; then
    args+=(--promptChoice "machine=${MACHINE}")
  fi
  if [[ -n "${NAME}" ]]; then
    args+=(--promptString "name=${NAME}")
  fi
  if [[ -n "${EMAIL}" ]]; then
    args+=(--promptString "email=${EMAIL}")
  fi
  # macOS /bin/bash 3.2 treats "${empty[@]}" as unbound under set -u.
  if ((${#CHEZMOI_ARGS[@]})); then
    args+=("${CHEZMOI_ARGS[@]}")
  fi
  CHEZMOI_ARGS=()
  if ((${#args[@]})); then
    CHEZMOI_ARGS=("${args[@]}")
  fi
}

run_chezmoi() {
  local config="${XDG_CONFIG_HOME:-${HOME}/.config}/chezmoi/chezmoi.toml"

  if [[ "${APPLY}" != true ]]; then
    echo "Checkout ready at ${DEST}; skipped apply (--no-apply)"
    return 0
  fi

  if [[ -f "${config}" ]]; then
    echo "Chezmoi already configured; applying from ${DEST}"
    if ((${#CHEZMOI_ARGS[@]})); then
      chezmoi apply --source "${DEST}" "${CHEZMOI_ARGS[@]}"
    else
      chezmoi apply --source "${DEST}"
    fi
    return 0
  fi

  echo "Initializing chezmoi from ${DEST}"
  prompt_machine
  build_chezmoi_args
  if ((${#CHEZMOI_ARGS[@]})); then
    chezmoi init --source "${DEST}" --apply "${CHEZMOI_ARGS[@]}"
  else
    chezmoi init --source "${DEST}" --apply
  fi
}

if [[ -n "${MACHINE}" ]] && ! is_machine_profile "${MACHINE}"; then
  die "invalid --machine: ${MACHINE} (personal-mac | work-mac | linux-desktop | linux-headless)"
fi

export PATH="${HOME}/.local/bin:$PATH"
ensure_minimal_deps
ensure_macos_prereqs
materialize_checkout
[[ -f "${DEST}/.chezmoiroot" || -d "${DEST}/home" ]] || die "checkout at ${DEST} does not look like this repo"
ensure_chezmoi
run_chezmoi

if command -v zsh >/dev/null; then
  echo "Done. Open a new zsh session, then run: pb install \"\$AI_CLI\""
else
  echo "Done. The PB shell helpers require zsh."
fi
