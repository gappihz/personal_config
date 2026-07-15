#!/usr/bin/env bash
set -euo pipefail

# ============================================================================
# Personal Config Installer for Fedora
# Neovim + NvChad + WezTerm + OpenCode (cyberdream theme)
# ============================================================================

REPO_URL="https://github.com/gappihz/personal_config.git"
BACKUP_DIR="$HOME/.config/backups/$(date +%Y%m%d_%H%M%S)"
TEMP_DIR="/tmp/personal_config_install"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
NC='\033[0m'

info()    { echo -e "${CYAN}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[OK]${NC} $1"; }
warn()    { echo -e "${YELLOW}[WARN]${NC} $1"; }
error()   { echo -e "${RED}[ERROR]${NC} $1"; exit 1; }

# ---------- Pre-flight ----------
[[ $EUID -eq 0 ]] && error "Do not run as root. Use a user with sudo access."
command -v dnf >/dev/null || error "dnf not found. This script is for Fedora."

echo ""
echo -e "${CYAN}============================================${NC}"
echo -e "${CYAN}   Personal Config Installer - Fedora      ${NC}"
echo -e "${CYAN}   Neovim | WezTerm | OpenCode             ${NC}"
echo -e "${CYAN}   Theme: cyberdream                       ${NC}"
echo -e "${CYAN}============================================${NC}"
echo ""

# ---------- Backup existing configs ----------
info "Backing up existing configs..."
mkdir -p "$BACKUP_DIR"

for cfg in nvim wezterm opencode; do
    if [[ -d "$HOME/.config/$cfg" ]]; then
        cp -r "$HOME/.config/$cfg" "$BACKUP_DIR/$cfg"
        success "Backed up ~/.config/$cfg"
    fi
done

if [[ -d "$BACKUP_DIR" ]] && [[ "$(ls -A "$BACKUP_DIR" 2>/dev/null)" ]]; then
    success "Backups saved to: $BACKUP_DIR"
else
    warn "No existing configs found to backup."
fi

# ---------- Install dependencies ----------
info "Installing dependencies..."

sudo dnf install -y \
    git \
    curl \
    wget \
    neovim \
    nodejs \
    npm \
    2>/dev/null

# WezTerm - add Copr repo if not present
if ! command -v wezterm &>/dev/null; then
    info "Installing WezTerm..."
    sudo dnf copr -y enable wezfurlong/wezterm-nightly 2>/dev/null || true
    sudo dnf install -y wezterm 2>/dev/null || {
        warn "WezTerm DNF install failed. Trying Flatpak..."
        flatpak install -y flathub org.wezfurlong.wezterm 2>/dev/null || {
            warn "Could not install WezTerm automatically."
            warn "Install manually: https://wezfurlong.org/wezterm/install.html"
        }
    }
fi

success "Dependencies installed."

# ---------- Install OpenCode ----------
info "Installing OpenCode..."
if ! command -v opencode &>/dev/null; then
    sudo npm install -g opencode 2>/dev/null || {
        warn "OpenCode npm install failed. Trying alternative..."
        curl -fsSL https://opencode.ai/install | bash 2>/dev/null || {
            warn "Could not install OpenCode automatically."
            warn "Install manually: https://opencode.ai"
        }
    }
fi
success "OpenCode ready."

# ---------- Install JetBrainsMono Nerd Font ----------
info "Installing JetBrainsMono Nerd Font..."
FONT_DIR="$HOME/.local/share/fonts"
mkdir -p "$FONT_DIR"

if [[ ! -f "$FONT_DIR/JetBrainsMonoNerdFont-Regular.ttf" ]]; then
    FONT_URL="https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz"
    TEMP_FONT="/tmp/jetbrainsmono.tar.xz"
    curl -fSL "$FONT_URL" -o "$TEMP_FONT"
    tar -xf "$TEMP_FONT" -C "$FONT_DIR" --strip-components=1 "*/fonts/JetBrainsMono*"
    rm -f "$TEMP_FONT"
    fc-cache -fv >/dev/null 2>&1
    success "JetBrainsMono Nerd Font installed."
else
    success "JetBrainsMono Nerd Font already installed."
fi

# ---------- Clone repo ----------
info "Cloning personal_config repo..."
rm -rf "$TEMP_DIR"
git clone --depth 1 "$REPO_URL" "$TEMP_DIR" 2>/dev/null || {
    # If repo is empty or doesn't exist, use current script location
    SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
    if [[ -d "$SCRIPT_DIR/nvim" ]]; then
        warn "Using local config from $SCRIPT_DIR"
        cp -r "$SCRIPT_DIR" "$TEMP_DIR"
    else
        error "Could not clone repo and no local configs found."
    fi
}

# ---------- Deploy configs ----------
info "Deploying configs..."

# Neovim
rm -rf "$HOME/.config/nvim"
cp -r "$TEMP_DIR/nvim" "$HOME/.config/nvim"
success "Neovim config deployed."

# WezTerm
rm -rf "$HOME/.config/wezterm"
cp -r "$TEMP_DIR/wezterm" "$HOME/.config/wezterm"
success "WezTerm config deployed."

# OpenCode
mkdir -p "$HOME/.config/opencode"
cp -r "$TEMP_DIR/opencode/"* "$HOME/.config/opencode/"
success "OpenCode config deployed."

# ---------- Prompt for API key ----------
echo ""
info "OpenCode needs a Context7 API key."
read -rp "Enter your Context7 API key (or press Enter to skip): " API_KEY

if [[ -n "$API_KEY" ]]; then
    sed -i "s/YOUR_CONTEXT7_API_KEY/$API_KEY/g" "$HOME/.config/opencode/opencode.json"
    success "API key configured."
else
    warn "Skipped API key. Edit ~/.config/opencode/opencode.json later."
fi

# ---------- Clean up ----------
rm -rf "$TEMP_DIR"
success "Cleaned up temp files."

# ---------- Final summary ----------
echo ""
echo -e "${GREEN}============================================${NC}"
echo -e "${GREEN}   Installation Complete!                   ${NC}"
echo -e "${GREEN}============================================${NC}"
echo ""
echo "  Backups:     $BACKUP_DIR"
echo "  Nvim config: ~/.config/nvim/"
echo "  WezTerm:     ~/.config/wezterm/"
echo "  OpenCode:    ~/.config/opencode/"
echo ""
echo "  Next steps:"
echo "    1. Open Neovim - plugins will auto-install"
echo "    2. Open WezTerm - cyberdream theme ready"
echo "    3. Run 'opencode' to start"
echo ""
echo "  Theme: cyberdream (applied to all three)"
echo ""
