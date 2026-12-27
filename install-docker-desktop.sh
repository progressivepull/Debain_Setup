#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Debian 12 / Debian 13 Docker Desktop Installer
#
# Target user: john
#
# Usage:
#   chmod +x install-docker-desktop.sh
#   sudo ./install-docker-desktop.sh
# ==========================================================

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
RESET='\033[0m'

TOTAL=7
STEP=0

USERNAME="john"
HOME_DIR="/home/$USERNAME"
DOWNLOAD_DIR="$HOME_DIR/Downloads"
FILE="$DOWNLOAD_DIR/docker-desktop-amd64.deb"

URL="https://desktop.docker.com/linux/main/amd64/docker-desktop-amd64.deb"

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

trap 'fail "Installation failed at line $LINENO."' ERR

# ==========================================================
# 1. Verify system
# ==========================================================

step "Verify Debian system"

if [[ $EUID -ne 0 ]]; then
    fail "Run this script using sudo."
    exit 1
fi

if [[ ! -f /etc/os-release ]]; then
    fail "Cannot identify Linux distribution."
    exit 1
fi

source /etc/os-release

if [[ "$ID" != "debian" ]]; then
    fail "This script supports Debian only."
    exit 1
fi

if [[ "$VERSION_ID" != "12" && "$VERSION_ID" != "13" ]]; then
    fail "Debian 12 or Debian 13 is required."
    exit 1
fi

if [[ "$(dpkg --print-architecture)" != "amd64" ]]; then
    fail "This installer requires AMD64 architecture."
    exit 1
fi

if ! id "$USERNAME" >/dev/null 2>&1; then
    fail "User $USERNAME does not exist."
    exit 1
fi

ok "Debian $VERSION_ID detected."
ok "AMD64 architecture detected."
ok "User $USERNAME detected."

# ==========================================================
# 2. Prepare download directory
# ==========================================================

step "Prepare download directory"

mkdir -p "$DOWNLOAD_DIR"

chown "$USERNAME":"$(id -gn "$USERNAME")" "$DOWNLOAD_DIR"

ok "Home directory: $HOME_DIR"
ok "Download directory: $DOWNLOAD_DIR"
ok "Installer path: $FILE"

# ==========================================================
# 3. Download Docker Desktop
# ==========================================================

step "Download Docker Desktop"

apt-get update

apt-get install -y ca-certificates curl

if [[ -f "$FILE" ]]; then
    warn "Existing installer found. Re-downloading."
fi

curl -fL --retry 3 "$URL" -o "$FILE"

chown "$USERNAME":"$(id -gn "$USERNAME")" "$FILE"
chmod 0644 "$FILE"

ok "Docker Desktop downloaded successfully."

# ==========================================================
# 4. Configure Docker Debian repository
# ==========================================================

step "Configure Docker Debian repository"

install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/debian/gpg \
    -o /etc/apt/keyrings/docker.asc

chmod a+r /etc/apt/keyrings/docker.asc

CODENAME="${VERSION_CODENAME:-}"

if [[ -z "$CODENAME" ]]; then
    fail "Cannot determine Debian codename."
    exit 1
fi

cat > /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $CODENAME
Components: stable
Architectures: amd64
Signed-By: /etc/apt/keyrings/docker.asc
EOF

apt-get update

ok "Docker Debian repository configured."

# ==========================================================
# 5. Install Docker Desktop dependencies
# ==========================================================

step "Install Docker Desktop dependencies"

apt-get install -y docker-ce-cli

ok "docker-ce-cli installed."

# ==========================================================
# 6. Install Docker Desktop
# ==========================================================

step "Install Docker Desktop"

apt-get install -y "$FILE"

ok "Docker Desktop installation completed."

# ==========================================================
# 7. Configure and verify Docker Desktop
# ==========================================================

step "Configure and verify Docker Desktop"

# Ensure John's Docker configuration directory exists.

mkdir -p "$HOME_DIR/.docker"

chown -R "$USERNAME":"$(id -gn "$USERNAME")" \
    "$HOME_DIR/.docker"

# Check Docker Desktop user service.

if [[ -f /usr/lib/systemd/user/docker-desktop.service ]] ||
   [[ -f /usr/lib/systemd/user/docker-desktop.service.d/override.conf ]] ||
   [[ -f /usr/lib/systemd/user/docker-desktop.service ]]; then

    ok "Docker Desktop user service detected."
else
    warn "Docker Desktop user service was not found at the expected path."
fi

echo
echo "======================================================="
echo " Docker Desktop Installation Complete"
echo "======================================================="

echo
echo "User: $USERNAME"
echo "Home: $HOME_DIR"
echo "Installer: $FILE"

echo
echo "Docker CLI version:"

docker --version

echo
echo "Docker Compose version:"

docker compose version

echo
echo "======================================================="
echo " START DOCKER DESKTOP"
echo "======================================================="

warn "Docker Desktop requires John's logged-in desktop session."

echo
echo "Log in as john and start Docker Desktop with:"

echo "systemctl --user start docker-desktop"

echo
echo "Then verify Docker using John's terminal:"

echo "docker context ls"
echo "docker context use desktop-linux"
echo "docker version"
echo "docker compose version"

echo
ok "Installation and CLI verification completed."
