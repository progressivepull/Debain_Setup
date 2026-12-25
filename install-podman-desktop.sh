
#!/bin/bash

# ============================================
# Install Podman Desktop on Debian Linux
# Author: John Smith
# ============================================

set -e

echo "=========================================="
echo " Installing Podman Desktop on Debian"
echo "=========================================="

# Check Debian
if ! grep -qi debian /etc/os-release; then
    echo "ERROR: This script is intended for Debian."
    exit 1
fi

# Check sudo
if ! sudo -v; then
    echo "ERROR: Sudo access is required."
    exit 1
fi

echo ""
echo "Step 1: Update Debian packages"

sudo apt update
sudo apt upgrade -y

echo ""
echo "Step 2: Install Podman and dependencies"

sudo apt install -y \
    podman \
    uidmap \
    slirp4netns \
    fuse-overlayfs \
    passt \
    flatpak \
    dbus-user-session \
    curl \
    ca-certificates

echo ""
echo "Step 3: Configure Flathub"

flatpak remote-add \
    --user \
    --if-not-exists \
    flathub \
    https://flathub.org/repo/flathub.flatpakrepo

echo ""
echo "Step 4: Install Podman Desktop"

flatpak install \
    --user \
    --noninteractive \
    -y \
    flathub \
    io.podman_desktop.PodmanDesktop

echo ""
echo "Step 5: Verify Podman"

podman --version

echo ""
echo "Step 6: Test Podman"

podman run --rm docker.io/library/hello-world

echo ""
echo "=========================================="
echo " Installation completed successfully!"
echo "=========================================="

echo ""
echo "Launch Podman Desktop with:"
echo "flatpak run io.podman_desktop.PodmanDesktop"

echo ""
echo "Or find Podman Desktop in your applications menu."
