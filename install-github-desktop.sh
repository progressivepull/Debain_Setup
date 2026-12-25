
#!/bin/bash

# Install GitHub Desktop on Debian
# Community version maintained by Shiftkey
# Git user: john smith
# Git email: progressivepull@gmail.com

set -euo pipefail

echo "======================================"
echo " GitHub Desktop Installation for Debian"
echo "======================================"

# Step 1: Check system architecture
echo
echo "Step 1: Checking system architecture..."

ARCH=$(dpkg --print-architecture)

echo "System architecture: $ARCH"

if [[ "$ARCH" != "amd64" ]]; then
    echo "ERROR: This installation requires amd64."
    exit 1
fi

# Step 2: Update Debian
echo
echo "Step 2: Updating Debian packages..."

sudo apt update
sudo apt upgrade -y

# Step 3: Install required packages
echo
echo "Step 3: Installing dependencies..."

sudo apt install -y \
    curl \
    wget \
    git \
    gpg \
    ca-certificates

# Step 4: Add repository signing key
echo
echo "Step 4: Adding Shiftkey signing key..."

sudo mkdir -p /etc/apt/keyrings

curl -fsSL \
    https://mirror.mwt.me/shiftkey-desktop/gpgkey \
    | gpg --dearmor \
    | sudo tee /etc/apt/keyrings/mwt-desktop.gpg \
    > /dev/null

sudo chmod 644 /etc/apt/keyrings/mwt-desktop.gpg

# Step 5: Add GitHub Desktop repository
echo
echo "Step 5: Adding GitHub Desktop repository..."

echo "deb [arch=amd64 signed-by=/etc/apt/keyrings/mwt-desktop.gpg] https://mirror.mwt.me/shiftkey-desktop/deb/ any main" \
    | sudo tee /etc/apt/sources.list.d/mwt-desktop.list

# Step 6: Update APT repositories
echo
echo "Step 6: Updating APT repositories..."

sudo apt update

# Step 7: Check package availability
echo
echo "Step 7: Checking GitHub Desktop package..."

apt-cache policy github-desktop

CANDIDATE=$(apt-cache policy github-desktop \
    | awk '/Candidate:/ {print $2}')

if [[ -z "$CANDIDATE" || "$CANDIDATE" == "(none)" ]]; then
    echo "ERROR: No installable GitHub Desktop package found."
    echo "Check the Shiftkey repository."
    exit 1
fi

# Step 8: Install GitHub Desktop
echo
echo "Step 8: Installing GitHub Desktop..."

sudo apt install -y github-desktop

# Step 9: Configure Git identity
echo
echo "Step 9: Configuring Git identity..."

git config --global user.name "john smith"
git config --global user.email "progressivepull@gmail.com"

# Step 10: Verify installation
echo
echo "Step 10: Verifying installation..."

dpkg -l github-desktop

# Step 11: Verify Git configuration
echo
echo "Git configuration:"

git config --global --list

# Step 12: Show Debian version
echo
echo "Debian version:"

cat /etc/os-release

# Step 13: Finish
echo
echo "======================================"
echo " Installation completed successfully!"
echo "======================================"

echo
echo "GitHub Desktop can be launched using:"
echo
echo "    github-desktop"
echo
echo "Or open Debian Applications Menu"
echo "and search for GitHub Desktop."
