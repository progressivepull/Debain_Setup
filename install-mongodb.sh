
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Debian 12 / Debian 13 MongoDB Installer
#
# Software:
#   - MongoDB Community Server 9.0
#   - MongoDB Shell (mongosh)
#   - MongoDB Database Tools
#
# Target: AMD64 / x86_64
# User: Current logged-in user
#
# Installation:
#   /usr/bin/mongod
#   /usr/bin/mongosh
#   /etc/mongod.conf
#   /var/lib/mongodb
#   /var/log/mongodb
#
# Usage:
#   chmod +x install-mongodb.sh
#   ./install-mongodb.sh
# ==========================================================

# ----------------------------------------------------------
# Message Methods
# ----------------------------------------------------------

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

TOTAL=11
STEP=0

say() {
    printf '%b\n' "$*"
}

ok() {
    say "${GREEN}[OK]${NC} $*"
}

warn() {
    say "${YELLOW}[WARN]${NC} $*"
}

fail() {
    say "${RED}[ERROR]${NC} $*" >&2
}

log() {
    say "${BLUE}[INFO]${NC} $*"
}

success() {
    say "${GREEN}[SUCCESS]${NC} $*"
}

warning() {
    say "${YELLOW}[WARNING]${NC} $*"
}

error() {
    say "${RED}[ERROR]${NC} $*" >&2
    exit 1
}

step() {
    STEP=$((STEP + 1))
    say ""
    say "${CYAN}[$STEP/$TOTAL] $1${NC}"
    say "----------------------------------------------------------"
}

# ----------------------------------------------------------
# Configuration
# ----------------------------------------------------------

step "Configuration"

MONGO_VERSION="9.0"
MONGO_KEY_URL="https://pgp.mongodb.com/server-9.asc"

MONGO_KEYRING="/usr/share/keyrings/mongodb-server-9.gpg"
MONGO_REPO="/etc/apt/sources.list.d/mongodb-org-9.0.list"

MONGO_REPO_URL="https://repo.mongodb.org/apt/debian"

DOWNLOAD_DIR="$HOME/Downloads"

log "MongoDB Version: $MONGO_VERSION"
log "Installation User: $USER"
log "Download Directory: $DOWNLOAD_DIR"

# ----------------------------------------------------------
# Check privileges
# ----------------------------------------------------------

step "Check privileges"

if [[ "$EUID" -eq 0 ]]; then
    error "Do not run this script as root."
    error "Run it as your normal user."
fi

if ! command -v sudo >/dev/null 2>&1; then
    error "sudo is required. Install and configure sudo first."
fi

sudo -v

ok "Sudo privileges verified."

# ----------------------------------------------------------
# Check operating system
# ----------------------------------------------------------

step "Check operating system"

if [[ ! -f /etc/debian_version ]]; then
    error "This script supports Debian 12 and Debian 13 only."
fi

source /etc/os-release

case "$VERSION_ID" in
    12*)
        DEBIAN_CODENAME="bookworm"
        ;;
    13*)
        DEBIAN_CODENAME="trixie"
        ;;
    *)
        error "Unsupported Debian version: $VERSION_ID"
        ;;
esac

ARCH=$(dpkg --print-architecture)

if [[ "$ARCH" != "amd64" ]]; then
    error "Unsupported architecture: $ARCH"
    error "This script requires AMD64 / x86_64."
fi

log "Operating System: Debian $VERSION_ID"
log "Codename: $DEBIAN_CODENAME"
log "Architecture: $ARCH"

ok "Operating system verified."

# ----------------------------------------------------------
# Check available disk space
# ----------------------------------------------------------

step "Check available disk space"

AVAILABLE_GB=$(df -BG "$HOME" | awk 'NR==2 {
    gsub("G", "", $4);
    print $4
}')

if (( AVAILABLE_GB < 3 )); then
    error "At least 3 GB of free disk space is recommended."
fi

log "Available Disk Space: ${AVAILABLE_GB} GB"

ok "Disk space verified."

# ----------------------------------------------------------
# Create Downloads directory
# ----------------------------------------------------------

step "Create Downloads directory"

mkdir -p "$DOWNLOAD_DIR"

ok "Downloads directory created: $DOWNLOAD_DIR"

# ----------------------------------------------------------
# Install required dependencies
# ----------------------------------------------------------

step "Install required dependencies"

sudo apt-get update

sudo apt-get install -y \
    curl \
    gnupg \
    ca-certificates \
    apt-transport-https

ok "Required dependencies installed."

# ----------------------------------------------------------
# Import MongoDB GPG key
# ----------------------------------------------------------

step "Import MongoDB GPG key"

sudo install -d -m 0755 /usr/share/keyrings

curl -fsSL "$MONGO_KEY_URL" | \
    sudo gpg --dearmor --yes -o "$MONGO_KEYRING"

sudo chmod 0644 "$MONGO_KEYRING"

if [[ ! -s "$MONGO_KEYRING" ]]; then
    error "MongoDB GPG key installation failed."
fi

ok "MongoDB GPG key imported successfully."

# ----------------------------------------------------------
# Add MongoDB APT repository
# ----------------------------------------------------------

step "Configure MongoDB repository"

echo "deb [arch=amd64 signed-by=$MONGO_KEYRING] $MONGO_REPO_URL $DEBIAN_CODENAME/mongodb-org/$MONGO_VERSION main" | \
    sudo tee "$MONGO_REPO" >/dev/null

ok "MongoDB repository configured."

log "Repository: $MONGO_REPO_URL"
log "Debian: $DEBIAN_CODENAME"
log "MongoDB: $MONGO_VERSION"

# ----------------------------------------------------------
# Update package repositories
# ----------------------------------------------------------

step "Update package repositories"

sudo apt-get update

ok "APT repositories updated."

# ----------------------------------------------------------
# Install MongoDB
# ----------------------------------------------------------

step "Install MongoDB Community Server"

sudo apt-get install -y mongodb-org

ok "MongoDB packages installed."

# ----------------------------------------------------------
# Enable and start MongoDB service
# ----------------------------------------------------------

step "Configure MongoDB service"

sudo systemctl daemon-reload

sudo systemctl enable mongod

sudo systemctl start mongod

if ! sudo systemctl is-active --quiet mongod; then
    sudo systemctl status mongod --no-pager || true
    error "MongoDB service failed to start."
fi

ok "MongoDB service is running."

# ----------------------------------------------------------
# Verify MongoDB installation
# ----------------------------------------------------------

step "Verify MongoDB installation"

say ""
log "MongoDB Server Version:"

mongod --version | head -n 1

say ""
log "MongoDB Shell Version:"

mongosh --version

say ""
log "MongoDB Service Status:"

sudo systemctl status mongod --no-pager --lines=5

say ""
log "MongoDB Connection Test:"

mongosh --quiet --eval 'db.adminCommand({ ping: 1 })'

ok "MongoDB connection test completed."

# ----------------------------------------------------------
# Installation summary
# ----------------------------------------------------------

step "Installation Summary"

say ""
success "MongoDB installation completed successfully."

say ""
say "MongoDB Information:"
say "----------------------------------------------------------"
say "Debian Version : $VERSION_ID ($DEBIAN_CODENAME)"
say "Architecture   : $ARCH"
say "MongoDB        : $(mongod --version | head -n 1)"
say "MongoDB Shell  : $(mongosh --version)"
say "Service        : mongod"
say "Port           : 27017"
say "Database Path  : /var/lib/mongodb"
say "Configuration  : /etc/mongod.conf"
say "Log File       : /var/log/mongodb/mongod.log"
say "----------------------------------------------------------"

say ""
say "Useful MongoDB Commands:"
say "----------------------------------------------------------"
say "Start MongoDB  : sudo systemctl start mongod"
say "Stop MongoDB   : sudo systemctl stop mongod"
say "Restart        : sudo systemctl restart mongod"
say "Status         : sudo systemctl status mongod"
say "Enable Boot    : sudo systemctl enable mongod"
say "Connect        : mongosh"
say "----------------------------------------------------------"

say ""
success "MongoDB is ready to use!"
