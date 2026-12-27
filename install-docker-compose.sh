#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Docker Engine + Docker Compose V2 Installer
# Supported: Debian 12 (Bookworm) / Debian 13 (Trixie)
# Architecture: amd64 / arm64
#
# Usage:
#   chmod +x install-docker-compose.sh
#   sudo ./install-docker-compose.sh
# ==========================================================

echo "=============================================="
echo " Docker Engine + Docker Compose V2 Installer"
echo "=============================================="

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
# Root check
# ----------------------------------------------------------

step "Root check"

if [[ $EUID -ne 0 ]]; then
    fail "Run using sudo bash ./install-docker-compose.sh"
    exit 1
fi

# ----------------------------------------------------------
# Check operating system
# ----------------------------------------------------------

step "Check operating system"

if [[ ! -f /etc/os-release ]]; then
    error "Cannot identify Linux distribution."
    exit 1
fi

source /etc/os-release

if [[ "$ID" != "debian" ]]; then
    error "This script supports Debian only."
    exit 1
fi

case "$VERSION_CODENAME" in
    bookworm|trixie)
        ok "Supported Debian version: $VERSION_CODENAME"
        ;;
    *)
        error "Unsupported Debian release: $VERSION_CODENAME"
        exit 1
        ;;
esac

ARCH=$(dpkg --print-architecture)

case "$ARCH" in
    amd64|arm64)
        ok "Supported architecture: $ARCH"
        ;;
    *)
        error "Unsupported architecture: $ARCH"
        exit 1
        ;;
esac


# ----------------------------------------------------------
# Install prerequisites
# ----------------------------------------------------------

step "Install prerequisites"

ok "Updating APT package lists..."

apt-get update

ok "Installing prerequisites..."

apt-get install -y \
    ca-certificates \
    curl \
    gnupg

# ----------------------------------------------------------
# Add official Docker GPG key
# ----------------------------------------------------------

step "Add official Docker GPG key"

ok "Installing Docker repository signing key..."

install -m 0755 -d /etc/apt/keyrings

curl -fsSL \
    https://download.docker.com/linux/debian/gpg \
    -o /etc/apt/keyrings/docker.asc

chmod a+r /etc/apt/keyrings/docker.asc

# ----------------------------------------------------------
# Add official Docker repository
# ----------------------------------------------------------

step "Add official Docker repository"

ok "Adding official Docker APT repository..."

cat > /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: ${VERSION_CODENAME}
Components: stable
Architectures: ${ARCH}
Signed-By: /etc/apt/keyrings/docker.asc
EOF

# ----------------------------------------------------------
# Install Docker Engine and Docker Compose
# ----------------------------------------------------------

step "Install Docker Engine and Docker Compose"

ok "Updating APT package lists..."

apt-get update

ok "Installing Docker Engine and Docker Compose..."

apt-get install -y \
    docker-ce \
    docker-ce-cli \
    containerd.io \
    docker-buildx-plugin \
    docker-compose-plugin
# ----------------------------------------------------------
# Enable Docker service
# ----------------------------------------------------------

step "Enable Docker service"

ok "Enabling Docker service..."

systemctl enable docker
systemctl start docker

# ----------------------------------------------------------
# Add regular user to Docker group
# ----------------------------------------------------------

step "Add regular user to Docker group"

TARGET_USER="${SUDO_USER:-}"

if [[ -z "$TARGET_USER" || "$TARGET_USER" == "root" ]]; then
    TARGET_USER="john"
fi

if id "$TARGET_USER" >/dev/null 2>&1; then
    ok "Adding $TARGET_USER to docker group..."

    getent group docker >/dev/null || groupadd docker

    usermod -aG docker "$TARGET_USER"

    warn "Log out and log back in for group membership to take effect."
else
    warn "User $TARGET_USER does not exist."
    warn "You can run Docker commands using sudo."
fi


# ----------------------------------------------------------
# Verify installation
# ----------------------------------------------------------

step "Verify installation"

echo
say "Docker installation completed."
echo

docker --version
docker compose version
docker buildx version

echo
say "Docker service status:"
systemctl is-active docker

echo
say "Testing Docker Engine..."

docker run hello-world

echo
echo "=========================================================="
echo " Docker Engine and Docker Compose installed successfully"
echo "=========================================================="
echo
echo "Compose commands:"
echo "  docker compose up -d"
echo "  docker compose down"
echo "  docker compose ps"
echo "  docker compose logs -f"
echo
echo "After logging back in, run:"
echo "  docker ps"
echo "=========================================================="
