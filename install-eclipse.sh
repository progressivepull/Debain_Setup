#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Eclipse IDE Installer for Debian 12 / Debian 13
#
# Target user: john
# Install location: /opt/eclipse
# Download location: ~/Downloads
#
# Usage:
#   chmod +x install-eclipse.sh
#   ./install-eclipse.sh
# ==========================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

step "Verification of Message Methods"
say "Verify say Method"
ok "Verify Ok Method"
warn "Verify warn Method"
fail "Verify Ok Method"

TARGET_USER="${SUDO_USER:-$USER}"
USER_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"

DOWNLOAD_DIR="$USER_HOME/Downloads"
INSTALL_DIR="/opt/eclipse"
DESKTOP_FILE="$USER_HOME/.local/share/applications/eclipse.desktop"

ARCHIVE="$DOWNLOAD_DIR/eclipse-inst-jre-linux64.tar.gz"

# Official Eclipse Installer download
DOWNLOAD_URL="https://www.eclipse.org/downloads/download.php?file=/oomph/epp/2026-12/R/eclipse-inst-jre-linux64.tar.gz"

echo "=================================================="
echo " Eclipse IDE Installer for Debian"
echo "=================================================="


# ----------------------------------------------------------
# Check root
# ----------------------------------------------------------

step "Check root"

if [[ "$EUID" -ne 0 ]]; then
    echo "Run this script using sudo."
    echo "sudo bash install-eclipse.sh"
    exit 1
fi

# ----------------------------------------------------------
# Check operating system
# ----------------------------------------------------------

step "Check operating system"

if ! grep -q "Debian" /etc/os-release; then
    echo -e "${RED}This script is intended for Debian.${NC}"
    exit 1
fi

# ----------------------------------------------------------
# Check architecture
# ----------------------------------------------------------

step "Check architecture"

if [[ "$(uname -m)" != "x86_64" ]]; then
    echo -e "${RED}This script supports x86_64 only.${NC}"
    exit 1
fi

# ----------------------------------------------------------
# Install dependencies
# ----------------------------------------------------------

step "Install dependencies"

echo -e "${YELLOW}Installing dependencies...${NC}"

sudo apt update

sudo apt install -y \
    curl \
    tar \
    gzip \
    ca-certificates \
    libgtk-3-0 \
    libnss3 \
    libxss1 \
    libasound2 \
    libxtst6 \
    libxi6 \
    libxrender1 \
    libxrandr2 \
    libfreetype6 \
    libfontconfig1

# ----------------------------------------------------------
# Create download directory
# ----------------------------------------------------------

step "Create download directory"

mkdir -p "$DOWNLOAD_DIR"


# ----------------------------------------------------------
# Download Eclipse if archive is missing
# ----------------------------------------------------------

step "Download Eclipse if archive is missing"

if [[ -f "$ARCHIVE" ]]; then
    echo -e "${GREEN}Eclipse archive already downloaded.${NC}"
else
    echo -e "${YELLOW}Downloading Eclipse Installer...${NC}"

    curl -fL "$DOWNLOAD_URL" -o "$ARCHIVE"
fi

# ----------------------------------------------------------
# Extract installer
# ----------------------------------------------------------

step "Extract installer"

TEMP_DIR="$(mktemp -d)"

trap 'rm -rf "$TEMP_DIR"' EXIT

echo "Extracting Eclipse Installer..."

tar -xzf "$ARCHIVE" -C "$TEMP_DIR"

INSTALLER="$(find "$TEMP_DIR" -type f -name eclipse-inst -print -quit)"

if [[ -z "$INSTALLER" ]]; then
    echo -e "${RED}Eclipse installer executable not found.${NC}"
    exit 1
fi

chmod +x "$INSTALLER"

echo -e "${GREEN}Launching Eclipse Installer...${NC}"

# ----------------------------------------------------------
# Launch graphical installer as the desktop user
# ----------------------------------------------------------

step "Launch graphical installer as the desktop user"

"$INSTALLER"

echo ""
echo -e "${YELLOW}After the installer finishes:${NC}"
echo "1. Select Eclipse IDE for Java Developers."
echo "2. Choose installation directory: $INSTALL_DIR"
echo "3. Click Install."
echo "4. Finish the installation."

echo ""
echo "Eclipse Installer has been launched."
echo "You can create a desktop launcher after installation."
