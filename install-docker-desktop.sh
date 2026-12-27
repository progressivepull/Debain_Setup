
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Debian 12 / Debian 13 Docker Desktop
#
# Applications:
#   Docker Desktop
#
# Usage:
#   chmod +x install-docker-desktop.sh
#   sudo ./install-docker-desktop.sh
# ==========================================================


echo "======================================================="
echo "           Install Docker Desktop                  "
echo "======================================================="


# ----------------------------------------------------------
# Verification of Message Methods
# ----------------------------------------------------------

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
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

# ----------------------------------------------------------
# Download docker-desktop-amd64.deb
# ----------------------------------------------------------

step "Download docker-desktop-amd64.deb"

# Official Docker Desktop AMD64 Debian installer URL
URL="https://desktop.docker.com/linux/main/amd64/docker-desktop-amd64.deb?utm_source=docker&utm_medium=webreferral&utm_campaign=docs-driven-download-linux-amd64"

# Download directory
DOWNLOAD_DIR="$HOME/Downloads"
FILE="$DOWNLOAD_DIR/docker-desktop-amd64.deb"

echo "Downloading Docker Desktop for Linux..."

# Install curl if missing
if ! command -v curl >/dev/null 2>&1; then
    sudo apt update
    sudo apt install -y curl
fi

# Create download directory
mkdir -p "$DOWNLOAD_DIR"

# Download installer
curl -fL "$URL" -o "$FILE"

echo
echo "Download completed successfully!"
echo "File saved to: $FILE"
echo
echo "To install Docker Desktop, run:"
echo "sudo apt install \"$FILE\""

# ----------------------------------------------------------
#  Install docker-desktop-amd64.deb
# ----------------------------------------------------------

step "Install docker-desktop-amd64.deb"

# sudo apt install "$HOME/Downloads/docker-desktop-amd64.deb"
