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

# ----------------------------------------------------------
# Verify installation
# ----------------------------------------------------------

step "Verify installation"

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
