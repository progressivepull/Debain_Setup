
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# MongoDB Compass Installer
#
# Operating System : Debian 12 / Debian 13
# Architecture     : AMD64 / x86_64
# Application      : MongoDB Compass
# Download         : ~/Downloads
#
# Usage:
#   chmod +x install-mongodb-compass.sh
#   ./install-mongodb-compass.sh
# ==========================================================

# ==========================================================
# Color Configuration
# ==========================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'
RESET='\033[0m'

# ==========================================================
# Progress Configuration
# ==========================================================

TOTAL=14
STEP=0

# ==========================================================
# Message Methods
# ==========================================================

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
    say "${BLUE}[INFO]${NC} $1"
}

success() {
    say "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    say "${YELLOW}[WARNING]${NC} $1"
}

error() {
    say "${RED}[ERROR]${NC} $1" >&2
    exit 1
}

# ==========================================================
# Configuration
# ==========================================================

step "Configuration"

APP_NAME="MongoDB Compass"
DOWNLOAD_DIR="$HOME/Downloads"

DOWNLOAD_URL="https://downloads.mongodb.com/compass/mongodb-compass_1.53.3_amd64.deb"

PACKAGE_NAME="${DOWNLOAD_URL##*/}"
PACKAGE_PATH="$DOWNLOAD_DIR/$PACKAGE_NAME"

log "Application: $APP_NAME"
log "Download directory: $DOWNLOAD_DIR"
log "Package: $PACKAGE_NAME"

# ==========================================================
# Step 1 - Verify Message Methods
# ==========================================================

step "Verification of Message Methods"

say "Verify say Method"
ok "Verify Ok Method"
warn "Verify warn Method"
fail "Verify fail Method"
log "Verify log Method"
success "Verify success Method"
warning "Verify warning Method"

# ==========================================================
# Step 2 - Check Operating System
# ==========================================================

step "Checking Operating System"

if [[ ! -f /etc/debian_version ]]; then
    error "This installer requires Debian 12 or Debian 13."
fi

OS_VERSION=$(cat /etc/debian_version)

ok "Debian detected: $OS_VERSION"

# ==========================================================
# Step 3 - Check Architecture
# ==========================================================

step "Checking System Architecture"

ARCH=$(dpkg --print-architecture)

if [[ "$ARCH" != "amd64" ]]; then
    error "Unsupported architecture: $ARCH. AMD64 required."
fi

ok "Architecture: $ARCH"

# ==========================================================
# Step 4 - Check Sudo
# ==========================================================

step "Checking Sudo Permissions"

if ! command -v sudo >/dev/null 2>&1; then
    error "sudo is not installed."
fi

sudo -v

ok "Sudo permissions verified."

# ==========================================================
# Step 5 - Update APT
# ==========================================================

step "Updating APT Package Lists"

sudo apt update

ok "APT package lists updated."

# ==========================================================
# Step 6 - Install Dependencies
# ==========================================================

step "Installing Download Dependencies"

sudo apt install -y wget ca-certificates

ok "Download dependencies installed."

# ==========================================================
# Step 7 - Create Download Directory
# ==========================================================

step "Creating Download Directory"

mkdir -p "$DOWNLOAD_DIR"

ok "Download directory ready: $DOWNLOAD_DIR"

# ==========================================================
# Step 8 - Download MongoDB Compass
# ==========================================================

step "Downloading MongoDB Compass"

if [[ -s "$PACKAGE_PATH" ]]; then
    warn "Package already exists. Checking existing download."
else
    wget -c "$DOWNLOAD_URL" -O "$PACKAGE_PATH"
fi

if [[ ! -s "$PACKAGE_PATH" ]]; then
    error "MongoDB Compass download failed."
fi

ok "MongoDB Compass package downloaded."

# ==========================================================
# Step 9 - Verify Debian Package
# ==========================================================

step "Verifying Debian Package"

if ! dpkg-deb --info "$PACKAGE_PATH" >/dev/null 2>&1; then
    error "Invalid Debian package."
fi

ok "Debian package verified."

# ==========================================================
# Step 10 - Install MongoDB Compass
# ==========================================================

step "Installing MongoDB Compass"

sudo apt install -y "$PACKAGE_PATH"

ok "MongoDB Compass installed."

# ==========================================================
# Step 11 - Fix Dependencies
# ==========================================================

step "Checking Package Dependencies"

sudo apt-get install -f -y

ok "Package dependencies checked."

# ==========================================================
# Step 12 - Verify Installation
# ==========================================================

step "Verifying MongoDB Compass Installation"

if ! command -v mongodb-compass >/dev/null 2>&1; then
    error "MongoDB Compass executable not found."
fi

VERSION=$(mongodb-compass --version 2>/dev/null || true)

if [[ -n "$VERSION" ]]; then
    log "MongoDB Compass Version: $VERSION"
else
    warn "Unable to retrieve application version."
fi

ok "MongoDB Compass executable verified."

# ==========================================================
# Step 13 - Verify Desktop Entry
# ==========================================================

step "Checking Desktop Application Entry"

DESKTOP_ENTRY="/usr/share/applications/mongodb-compass.desktop"

if [[ -f "$DESKTOP_ENTRY" ]]; then
    ok "Desktop entry found."
else
    warn "Desktop entry not found at expected location."
    warn "Check your application menu for MongoDB Compass."
fi

# ==========================================================
# Step 14 - Installation Complete
# ==========================================================

step "Installation Complete"

say ""
say "${GREEN}==========================================================${RESET}"
say "${GREEN} MongoDB Compass Installation Successful${RESET}"
say "${GREEN}==========================================================${RESET}"

say "${CYAN}Application :${RESET} $APP_NAME"
say "${CYAN}Package     :${RESET} $PACKAGE_NAME"
say "${CYAN}Download    :${RESET} $PACKAGE_PATH"
say "${CYAN}Command     :${RESET} mongodb-compass"
say "${CYAN}Version     :${RESET} ${VERSION:-Unknown}"

say "${GREEN}==========================================================${RESET}"

success "All installation steps completed successfully!"

# ==========================================================
# Launch MongoDB Compass
# ==========================================================

read -r -p "Start MongoDB Compass now? (y/n): " ANSWER

if [[ "$ANSWER" =~ ^[Yy]$ ]]; then
    log "Starting MongoDB Compass..."
    mongodb-compass &
else
    log "You can start MongoDB Compass later using:"
    say "mongodb-compass"
fi

exit 0
