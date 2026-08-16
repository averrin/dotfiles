#!/usr/bin/env bash
# Bootstrap Averrin portable terminal stack (chezmoi + mise + agent-manager nav).
# Safe to re-run.
set -euo pipefail

DOTFILES_REPO="${DOTFILES_REPO:-git@github.com:averrin/dotfiles.git}"
AM_REPO="${AM_REPO:-git@github.com:averrin/agent-manager.git}"
AM_SRC="${AM_SRC:-$HOME/Projects/agent-manager}"
CHEZMOI_SRC="${CHEZMOI_SRC:-$HOME/.local/share/chezmoi}"

log() { printf '==> %s\n' "$*"; }
have() { command -v "$1" >/dev/null 2>&1; }

os="$(uname -s)"
case "$os" in
  Darwin) os=darwin ;;
  Linux) os=linux ;;
  *)
    echo "unsupported OS: $os" >&2
    exit 1
    ;;
esac

ensure_path() {
  export PATH="$HOME/.local/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"
}

install_chezmoi() {
  if have chezmoi; then
    return
  fi
  log "installing chezmoi"
  if [[ "$os" == darwin ]] && have brew; then
    brew install chezmoi
  else
    curl -fsSL https://get.chezmoi.io | sh -s -- -b "$HOME/.local/bin"
  fi
}

install_mise() {
  if have mise; then
    return
  fi
  log "installing mise"
  if [[ "$os" == darwin ]] && have brew; then
    brew install mise
  else
    curl -fsSL https://mise.run | sh
  fi
}

ensure_homebrew() {
  [[ "$os" == darwin ]] || return 0
  if have brew; then
    return
  fi
  log "installing Homebrew"
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  [[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"
  [[ -x /usr/local/bin/brew ]] && eval "$(/usr/local/bin/brew shellenv)"
}

brew_pkgs_darwin() {
  [[ "$os" == darwin ]] || return 0
  log "installing Homebrew packages"
  brew install \
    git gh tmux neovim fzf zoxide starship ghostty \
    zsh-autosuggestions zsh-syntax-highlighting zsh-history-substring-search \
    || true
}

ensure_oh_my_zsh() {
  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    return
  fi
  log "installing Oh My Zsh"
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
}

ensure_lazyvim_base() {
  if [[ -f "$HOME/.config/nvim/init.lua" ]]; then
    return
  fi
  log "installing LazyVim starter (nvim base)"
  git clone --depth 1 https://github.com/LazyVim/starter "$HOME/.config/nvim"
  rm -rf "$HOME/.config/nvim/.git"
}

apply_chezmoi() {
  install_chezmoi
  ensure_path
  if [[ -d "$CHEZMOI_SRC/.git" ]]; then
    log "updating chezmoi source"
    git -C "$CHEZMOI_SRC" pull --ff-only || true
    chezmoi apply --force
  else
    log "chezmoi init --apply $DOTFILES_REPO"
    chezmoi init --apply "$DOTFILES_REPO"
  fi
}

apply_mise() {
  install_mise
  ensure_path
  if have mise; then
    log "mise install"
    # Activate for this shell so shims resolve during build steps.
    eval "$(mise activate bash)"
    mise install
  fi
}

apply_agent_manager() {
  ensure_path
  mkdir -p "$(dirname "$AM_SRC")"
  if [[ -d "$AM_SRC/.git" ]]; then
    log "updating agent-manager ($AM_SRC)"
    git -C "$AM_SRC" fetch origin
    git -C "$AM_SRC" checkout nav
    git -C "$AM_SRC" pull --ff-only origin nav || true
  else
    log "cloning agent-manager nav -> $AM_SRC"
    git clone -b nav --single-branch "$AM_REPO" "$AM_SRC"
  fi

  if [[ -x "$HOME/.local/bin/am-build-nav" ]]; then
    log "building agent-manager 0.29.1-nav"
    "$HOME/.local/bin/am-build-nav"
  else
    log "am-build-nav missing; skip AM rebuild (re-run after chezmoi apply)"
  fi
}

linux_hints() {
  [[ "$os" == linux ]] || return 0
  if have omarchy-install-terminal; then
    if ! have ghostty; then
      log "Ghostty not installed — run: omarchy-install-terminal ghostty"
    fi
  fi
  if have omarchy; then
    log "theme: omarchy theme set carbonfox  (if not already)"
  fi
}

main() {
  ensure_path
  log "bootstrap ($os)"

  if [[ "$os" == darwin ]]; then
    ensure_homebrew
    brew_pkgs_darwin
  fi

  ensure_oh_my_zsh
  ensure_lazyvim_base
  apply_chezmoi
  apply_mise
  apply_agent_manager
  linux_hints

  log "done. Open a new shell (or Ghostty). Verify with:"
  echo "  chezmoi --version && mise --version && agent-manager --version && tmux -V"
}

main "$@"
