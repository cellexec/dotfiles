#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "$0")" && pwd)"
cd "$DOTFILES_DIR"

# ── Platform detection ──────────────────────────────────
detect_platform() {
  if grep -qi microsoft /proc/version 2>/dev/null; then
    echo "wsl"
  elif command -v omarchy >/dev/null 2>&1 || [ -d "$HOME/.omarchy" ]; then
    echo "omarchy"
  else
    echo "ubuntu"
  fi
}

PLATFORM="${1:-$(detect_platform)}"
echo "Platform detected: $PLATFORM"

# ── Ensure stow is installed ────────────────────────────
if ! command -v stow >/dev/null 2>&1; then
  echo "Installing stow..."
  sudo apt-get update && sudo apt-get install -y stow
fi

# ── Ensure zsh is installed and set as default shell ────
if ! command -v zsh >/dev/null 2>&1; then
  echo "Installing zsh..."
  sudo apt-get update && sudo apt-get install -y zsh
fi

CURRENT_SHELL=$(getent passwd "$(whoami)" | cut -d: -f7)
ZSH_PATH=$(command -v zsh)
if [ "$CURRENT_SHELL" != "$ZSH_PATH" ]; then
  echo "Setting zsh as default shell..."
  if sudo chsh -s "$ZSH_PATH" "$(whoami)" 2>/dev/null; then
    echo "Log out and back in to start using zsh."
  else
    echo "Could not change shell automatically. Run manually: chsh -s $ZSH_PATH"
  fi
fi

# ── Ensure TPM (Tmux Plugin Manager) is installed ──────
TPM_DIR="$HOME/.tmux/plugins/tpm"
if [ ! -d "$TPM_DIR" ]; then
  echo "Installing TPM..."
  git clone https://github.com/tmux-plugins/tpm "$TPM_DIR"
fi

# ── Create drop-in directory ────────────────────────────
mkdir -p "$HOME/.zshrc.d"

# ── Shared packages (all platforms) ─────────────────────
SHARED_PACKAGES=(zsh nvim tmux git)

# ── Platform-specific packages ──────────────────────────
PLATFORM_PACKAGES=()

case "$PLATFORM" in
  wsl)
    PLATFORM_PACKAGES=(wsl)
    ;;
  omarchy)
    PLATFORM_PACKAGES=(omarchy kitty)
    ;;
  ubuntu)
    # Ubuntu server — shared packages only by default
    ;;
esac

# ── Optional packages (stow if relevant tools exist) ───
OPTIONAL_PACKAGES=()

if command -v kubectl >/dev/null 2>&1 || [ -f /etc/rancher/k3s/k3s.yaml ]; then
  OPTIONAL_PACKAGES+=(k8s)
fi

if command -v k9s >/dev/null 2>&1 || [ -d "$DOTFILES_DIR/k9s" ]; then
  OPTIONAL_PACKAGES+=(k9s)
fi

# ── Stow everything ────────────────────────────────────
ALL_PACKAGES=("${SHARED_PACKAGES[@]}" "${PLATFORM_PACKAGES[@]}" "${OPTIONAL_PACKAGES[@]}")

echo ""
echo "Stowing packages: ${ALL_PACKAGES[*]}"
echo ""

for pkg in "${ALL_PACKAGES[@]}"; do
  if [ -d "$DOTFILES_DIR/$pkg" ]; then
    echo "  stow $pkg"
    stow -v -R -t "$HOME" "$pkg"
  else
    echo "  skip $pkg (not found)"
  fi
done

echo ""
echo "Done! Restart your shell or run: source ~/.zshrc"
