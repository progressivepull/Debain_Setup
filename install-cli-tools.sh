
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Debian 12 / Debian 13 Development Tools Installer
#
# Software:
#   - Node.js 24 LTS
#   - npm
#   - Python 3, pip, venv
#   - Anaconda Distribution
#   - Angular CLI
#
# Target: AMD64 / x86_64
# User: Current logged-in user
#
# Usage:
#   chmod +x install-development-tools.sh
#   ./install-development-tools.sh
# ==========================================================

# ----------------------------------------------------------
# Verification of Message Methods
# ----------------------------------------------------------

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

CYAN='\033[0;36m'
RESET='\033[0m'

TOTAL=8
STEP=0

say() {
    printf '%b\n' "$*"
}

ok() {
    say "${GREEN}[OK]${RESET} $*"
}

warn() {
    say "${YELLOW}[WARN]${RESET} $*"
}

fail() {
    say "${RED}[ERROR]${RESET} $*" >&2
}

step() {
    STEP=$((STEP + 1))
    say ""
    say "${CYAN}[$STEP/$TOTAL] $1${RESET}"
}

log() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
    exit 1
}

step "Verification of Message Methods"
say "Verify say Method"
ok "Verify Ok Method"
warn "Verify warn Method"
fail "Verify Ok Method"
log "Verify log Method"
success "Verify success Method"
warning "Verify warning Method"

# -----------------------------
# Configuration
# -----------------------------

step "Configuration"

NODE_VERSION="24.x"
ANACONDA_VERSION="2026.07-1"

DOWNLOAD_DIR="$HOME/Downloads"
ANACONDA_DIR="$HOME/anaconda3"

ANACONDA_FILE="Anaconda3-${ANACONDA_VERSION}-Linux-x86_64.sh"
ANACONDA_URL="https://repo.anaconda.com/archive/${ANACONDA_FILE}"

# -----------------------------
# Check privileges
# -----------------------------

step "Check privileges"

if [[ "$EUID" -eq 0 ]]; then
    error "Do not run this script as root. Run it as your normal user."
fi

if ! command -v sudo >/dev/null 2>&1; then
    error "sudo is required. Install sudo and configure your user first."
fi

sudo -v

# -----------------------------
# Check operating system
# -----------------------------

step "Check operating system"

if [[ ! -f /etc/debian_version ]]; then
    error "This script supports Debian 12 and Debian 13."
fi

ARCH=$(dpkg --print-architecture)

if [[ "$ARCH" != "amd64" ]]; then
    error "Unsupported architecture: $ARCH. This script requires amd64."
fi

log "Operating system: Debian"
log "Architecture: $ARCH"
log "Installation user: $USER"

# -----------------------------
# Check available disk space
# -----------------------------

step "Check available disk space"

AVAILABLE_GB=$(df -BG "$HOME" | awk 'NR==2 {
    gsub("G", "", $4);
    print $4
}')

if (( AVAILABLE_GB < 8 )); then
    error "At least 8 GB of free disk space is recommended for Anaconda."
fi

# -----------------------------
# Create Downloads folder
# -----------------------------

step "Create Downloads folder"

mkdir -p "$DOWNLOAD_DIR"

# -----------------------------
# Install system packages
# -----------------------------

step "Install system packages"

log "Updating Debian packages..."

log "If you're running Debian 13 (Trixie), software-properties-common was removed from the Debian package repositories."

sudo apt-get update

log "Installing Python and dependencies..."

log "software-properties-common was removed from Debian 13 (Trixie), so sudo apt install software-properties-common will return an 'unable to locate package' error."

sudo apt-get install -y \
    ca-certificates \
    curl \
    wget \
    gnupg \
    build-essential \
    python3 \
    python3-pip \
    python3-venv \
    python3-dev \
    python3-full \
    python-is-python3 \
    git \
    unzip \
    bzip2 \
    xz-utils

success "Python and system dependencies installed."

# -----------------------------
# Install Node.js
# -----------------------------

step "Install Node.js"

if command -v node >/dev/null 2>&1 &&
   node -v | grep -qE '^v24\.'; then

    success "Node.js 24 is already installed."

else

    log "Configuring NodeSource Node.js ${NODE_VERSION}..."

    curl -fsSL \
        "https://deb.nodesource.com/setup_${NODE_VERSION}" \
        -o "$DOWNLOAD_DIR/nodesource_setup.sh"

    sudo -E bash "$DOWNLOAD_DIR/nodesource_setup.sh"

    log "Installing Node.js..."

    sudo apt-get install -y nodejs

fi

# -----------------------------
# Verify Node.js and npm
# -----------------------------

step "Verify Node.js and npm"

node --version
npm --version

success "Node.js and npm installed."

# -----------------------------
# Configure npm for current user
# -----------------------------

step "Configure npm for current user"

log "Configuring npm global package directory..."

mkdir -p "$HOME/.local"

npm config set prefix "$HOME/.local"

if ! grep -Fq 'export PATH="$HOME/.local/bin:$PATH"' "$HOME/.bashrc"; then
    echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
fi

export PATH="$HOME/.local/bin:$PATH"

# -----------------------------
# Install Angular CLI
# -----------------------------

step "Install Angular CLI"

log "Installing Angular CLI..."

npm install -g @angular/cli

success "Angular CLI installed."

# -----------------------------
# Install Anaconda
# -----------------------------

step "Install Anaconda"

if [[ -x "$ANACONDA_DIR/bin/conda" ]]; then

    success "Anaconda is already installed."

else

    log "Downloading Anaconda Distribution..."

    INSTALLER="$DOWNLOAD_DIR/$ANACONDA_FILE"

    if [[ -f "$INSTALLER" ]]; then
        log "Anaconda installer already exists. Skipping download."
    else
        curl -fL --retry 3 "$ANACONDA_URL" -o "$INSTALLER"
    fi

    log "Installing Anaconda into $ANACONDA_DIR..."

    bash "$INSTALLER" -b -p "$ANACONDA_DIR"

fi

# -----------------------------
# Initialize Conda
# -----------------------------

step "Initialize Conda"

if [[ -x "$ANACONDA_DIR/bin/conda" ]]; then

    "$ANACONDA_DIR/bin/conda" init bash

    success "Anaconda initialization completed."

else
    error "Anaconda installation could not be verified."
fi

# -----------------------------
# Verify installations
# -----------------------------

step "Verify installations"

echo
echo "=========================================================="
echo " INSTALLATION SUMMARY"
echo "=========================================================="

echo
echo "Node.js:"
node --version

echo
echo "npm:"
npm --version

echo
echo "Python:"
python3 --version

echo
echo "pip:"
python3 -m pip --version

echo
echo "Angular CLI:"
ng version --skip-confirmation

echo
echo "Anaconda:"
"$ANACONDA_DIR/bin/conda" --version

echo
echo "=========================================================="

success "Development tools installation completed!"

echo
warning "Close and reopen your terminal to activate Conda."
echo
echo "Useful commands:"
echo "  node --version"
echo "  npm --version"
echo "  python3 --version"
echo "  conda --version"
echo "  ng version"
echo
