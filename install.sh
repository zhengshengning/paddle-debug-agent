#!/usr/bin/env bash
# Paddle Debug Agent (PDA) - One-click installer
# Usage: curl -fsSL https://raw.githubusercontent.com/your-repo/paddle-debug-agent/main/install.sh | bash
#
# Options (via environment variables):
#   PDA_DIR       - Installation directory (default: ./paddle-debug-agent)
#   PDA_BRANCH    - Git branch to clone (default: main)

set -euo pipefail

# ─── Colors ──────────────────────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'

info()    { printf "${BLUE}▶${RESET} %s\n" "$*"; }
success() { printf "${GREEN}✔${RESET} %s\n" "$*"; }
warn()    { printf "${YELLOW}⚠${RESET} %s\n" "$*"; }
error()   { printf "${RED}✘${RESET} %s\n" "$*" >&2; }
step()    { printf "\n${BOLD}${CYAN}── %s ──${RESET}\n" "$*"; }

# ─── Config ──────────────────────────────────────────────────────────────────
PDA_DIR="${PDA_DIR:-paddle-debug-agent}"
PDA_BRANCH="${PDA_BRANCH:-main}"
PDA_REPO="https://github.com/your-repo/paddle-debug-agent.git"

# ─── Banner ──────────────────────────────────────────────────────────────────
printf "${BOLD}${CYAN}"
cat << 'BANNER'

  ╔═══════════════════════════════════════════════════╗
  ║      Paddle Debug Agent (PDA) Installer           ║
  ║      Auto-debug Paddle Framework Bugs             ║
  ╚═══════════════════════════════════════════════════╝

BANNER
printf "${RESET}"

# ─── Helpers ─────────────────────────────────────────────────────────────────
has() { command -v "$1" &>/dev/null; }

ensure_curl_or_wget() {
    if has curl; then
        FETCH="curl -fsSL"
    elif has wget; then
        FETCH="wget -qO-"
    else
        error "Neither curl nor wget found. Please install one of them first."
        exit 1
    fi
}

# ─── Pre-flight ──────────────────────────────────────────────────────────────
step "Pre-flight checks"

ensure_curl_or_wget
success "HTTP client: $(has curl && echo curl || echo wget)"

if ! has git; then
    error "git is required but not found. Please install git first."
    exit 1
fi
success "git: $(git --version | head -1)"

OS="$(uname -s)"
ARCH="$(uname -m)"
info "Platform: ${OS}/${ARCH}"

# ─── Install just ────────────────────────────────────────────────────────────
step "Installing just"

if has just; then
    success "just already installed: $(just --version)"
else
    info "Installing just via official script..."
    $FETCH https://just.systems/install.sh | bash -s -- --to /usr/local/bin 2>/dev/null || \
    $FETCH https://just.systems/install.sh | bash -s -- --to "$HOME/.local/bin"
    [ -f "$HOME/.local/bin/just" ] && ! has just && export PATH="$HOME/.local/bin:$PATH"
    if has just; then
        success "just installed: $(just --version)"
    else
        error "Failed to install just. Please install it manually: https://just.systems"
        exit 1
    fi
fi

# ─── Clone the project ──────────────────────────────────────────────────────
step "Cloning paddle-debug-agent"

if [ -d "$PDA_DIR/.git" ]; then
    info "Directory $PDA_DIR already exists, pulling latest changes..."
    cd "$PDA_DIR"
    git pull origin "$PDA_BRANCH" || warn "Failed to pull, continuing with existing code"
else
    info "Cloning from $PDA_REPO (branch: $PDA_BRANCH)..."
    git clone --branch "$PDA_BRANCH" "$PDA_REPO" "$PDA_DIR"
    cd "$PDA_DIR"
fi
success "Project cloned to $(pwd)"

# ─── Setup environment via just ──────────────────────────────────────────────
step "Setting up environment"

read -rp "Run 'just setup' to install all dependencies? [Y/n] " ans
if [[ "${ans:-Y}" =~ ^[Yy]$ ]]; then
    just setup
else
    warn "Skipped. Run 'just setup' manually later."
fi

read -rp "Enter your GitHub username to clone Paddle repos (or press Enter to skip): " github_user
if [[ -n "$github_user" ]]; then
    just setup-repos "$github_user"
else
    warn "Skipped repo cloning. Run 'just setup-repos <username>' manually later."
fi

# ─── Done ────────────────────────────────────────────────────────────────────
printf "\n"
printf "${BOLD}${GREEN}"
cat << 'DONE'
  ╔═══════════════════════════════════════════════════╗
  ║            Installation complete!                  ║
  ╚═══════════════════════════════════════════════════╝
DONE
printf "${RESET}\n"

printf "${BOLD}Next steps:${RESET}\n"
printf "  ${CYAN}1.${RESET} cd %s\n" "$PDA_DIR"
printf "  ${CYAN}2.${RESET} gh auth login                             ${DIM}# Authenticate GitHub CLI${RESET}\n"
printf "  ${CYAN}3.${RESET} just debug-start \"<bug_desc>\" \"<repro>\"   ${DIM}# Start debugging${RESET}\n"
printf "\n"
printf "${DIM}Example:${RESET}\n"
printf "  just debug-start \"paddle.sum returns wrong result\" \"./repro.py\"\n"
printf "\n"