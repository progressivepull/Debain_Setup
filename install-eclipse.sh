
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Eclipse IDE Installer for Debian 12 / Debian 13
#
# Architecture: x86_64
# Target user: Current desktop user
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
CYAN='\033[0;36m'
NC='\033[0m'

TOTAL=8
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

step() {
    STEP=$((STEP + 1))
    say ""
    say "${CYAN}[$STEP/$TOTAL] $1${NC}"
}

# ----------------------------------------------------------
# Configuration
# ----------------------------------------------------------

TARGET_USER="${SUDO_USER:-$USER}"
USER_HOME="$(getent passwd "$TARGET_USER" | cut -d: -f6)"
TARGET_GROUP="$(id -gn "$TARGET_USER")"

DOWNLOAD_DIR="$USER_HOME/Downloads"
INSTALL_DIR="/opt/eclipse"

ARCHIVE="$DOWNLOAD_DIR/eclipse-inst-jre-linux64.tar.gz"

# Direct mirror downloads - no Eclipse selection website.

MIRRORS=(
    "https://mirror.umd.edu/eclipse/oomph/products/latest/eclipse-inst-jre-linux64.tar.gz"
    "https://mirror.math.princeton.edu/pub/eclipse/oomph/products/latest/eclipse-inst-jre-linux64.tar.gz"
)

# ----------------------------------------------------------
# Error handling
# ----------------------------------------------------------

TEMP_DIR=""

cleanup() {
    if [[ -n "$TEMP_DIR" && -d "$TEMP_DIR" ]]; then
        rm -rf "$TEMP_DIR"
    fi
}

trap cleanup EXIT

trap 'fail "Script failed at line $LINENO."' ERR

# ----------------------------------------------------------
# Header
# ----------------------------------------------------------

say "=================================================="
say " Eclipse IDE Installer for Debian 12 / Debian 13"
say "=================================================="

# ----------------------------------------------------------
# Step 1: Check desktop user
# ----------------------------------------------------------

step "Check desktop user"

if [[ "$EUID" -eq 0 ]]; then
    fail "Do not run this script using sudo."
    say "Run: ./install-eclipse.sh"
    exit 1
fi

if ! command -v sudo >/dev/null 2>&1; then
    fail "sudo is required."
    exit 1
fi

if [[ ! -d "$USER_HOME" ]]; then
    fail "User home directory not found."
    exit 1
fi

ok "Desktop user: $TARGET_USER"

# ----------------------------------------------------------
# Step 2: Check operating system
# ----------------------------------------------------------

step "Check operating system"

if ! grep -q "ID=debian" /etc/os-release; then
    fail "This script is intended for Debian."
    exit 1
fi

cat /etc/os-release | grep -E '^(PRETTY_NAME|VERSION_ID)='

ok "Debian detected."

# ----------------------------------------------------------
# Step 3: Check architecture
# ----------------------------------------------------------

step "Check architecture"

ARCH="$(uname -m)"

if [[ "$ARCH" != "x86_64" ]]; then
    fail "This script supports x86_64 only."
    exit 1
fi

ok "Architecture: $ARCH"

# ----------------------------------------------------------
# Step 4: Install dependencies
# ----------------------------------------------------------

step "Install dependencies"

say "Updating Debian packages..."

sudo apt-get update

PACKAGES=(
    curl
    ca-certificates
    tar
    gzip
    default-jdk
    libnss3
    libxss1
    libxtst6
    libxi6
    libxrender1
    libxrandr2
    libfreetype6
    libfontconfig1
)

# Debian 12/13 package naming compatibility.

if apt-cache show libgtk-3-0t64 >/dev/null 2>&1; then
    PACKAGES+=(libgtk-3-0t64)
else
    PACKAGES+=(libgtk-3-0)
fi

if apt-cache show libasound2t64 >/dev/null 2>&1; then
    PACKAGES+=(libasound2t64)
else
    PACKAGES+=(libasound2)
fi

sudo apt-get install -y "${PACKAGES[@]}"

ok "Dependencies installed."

# ----------------------------------------------------------
# Step 5: Create download directory
# ----------------------------------------------------------

step "Create download directory"

mkdir -p "$DOWNLOAD_DIR"

ok "Download directory: $DOWNLOAD_DIR"

# ----------------------------------------------------------
# Step 6: Download from mirrors
# ----------------------------------------------------------

step "Download Eclipse from direct mirrors"

download_needed=true

if [[ -f "$ARCHIVE" ]]; then
    if tar -tzf "$ARCHIVE" >/dev/null 2>&1; then
        ok "Eclipse archive already downloaded."
        download_needed=false
    else
        warn "Existing archive is incomplete or invalid."
        rm -f "$ARCHIVE"
    fi
fi

if [[ "$download_needed" == true ]]; then

    DOWNLOADED=false

    for URL in "${MIRRORS[@]}"; do

        say ""
        say "Trying mirror:"
        say "$URL"

        PARTIAL="${ARCHIVE}.part"
        rm -f "$PARTIAL"

        if curl -fL \
            --retry 2 \
            --connect-timeout 20 \
            --max-time 1800 \
            "$URL" \
            -o "$PARTIAL"; then

            if tar -tzf "$PARTIAL" >/dev/null 2>&1; then

                mv "$PARTIAL" "$ARCHIVE"

                ok "Download successful."
                DOWNLOADED=true
                break

            else
                warn "Downloaded archive failed validation."
            fi
        else
            warn "Mirror download failed."
        fi

        rm -f "$PARTIAL"

    done

    if [[ "$DOWNLOADED" != true ]]; then
        fail "All download mirrors failed."
        exit 1
    fi

fi

say ""
say "Archive: $ARCHIVE"

# ----------------------------------------------------------
# Step 7: Extract Eclipse installer
# ----------------------------------------------------------

step "Extract Eclipse installer"

TEMP_DIR="$(mktemp -d)"

tar -xzf "$ARCHIVE" -C "$TEMP_DIR"

INSTALLER="$(find "$TEMP_DIR" \
    -type f \
    -name eclipse-inst \
    -print -quit)"

if [[ -z "$INSTALLER" ]]; then
    fail "Eclipse installer executable not found."
    exit 1
fi

chmod +x "$INSTALLER"

ok "Eclipse installer extracted."

# Prepare /opt/eclipse if it does not exist.
# Do not change ownership of an existing installation.

if [[ ! -e "$INSTALL_DIR" ]]; then
    sudo mkdir -p "$INSTALL_DIR"
    sudo chown "$TARGET_USER:$TARGET_GROUP" "$INSTALL_DIR"
fi

if [[ ! -w "$INSTALL_DIR" ]]; then
    warn "$INSTALL_DIR is not writable by $TARGET_USER."
    warn "Choose a user-writable installation directory in the installer."
fi

# ----------------------------------------------------------
# Step 8: Launch graphical installer
# ----------------------------------------------------------

step "Launch Eclipse graphical installer"

if [[ -z "${DISPLAY:-}" && -z "${WAYLAND_DISPLAY:-}" ]]; then
    fail "No graphical desktop session detected."
    exit 1
fi

say ""
say "Launching Eclipse Installer..."

"$INSTALLER"

# ----------------------------------------------------------
# Finished
# ----------------------------------------------------------

say ""
say "=================================================="
ok "Eclipse Installer launched successfully."
say "=================================================="

say ""
say "In the installer:"
say "1. Select Eclipse IDE for Java Developers."
say "2. Set installation directory to: $INSTALL_DIR"
say "3. Click Install."
say "4. Accept the license and finish installation."

say ""
say "Eclipse archive: $ARCHIVE"
say "Installation directory: $INSTALL_DIR"
