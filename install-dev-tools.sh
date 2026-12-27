
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Debian 12 / Debian 13 Developer Workstation Installer
#
# Applications:
#   Google Chrome
#   Git
#   GitHub CLI
#   Visual Studio Code
#   Atom Editor 1.60.0 (archived)
#   OpenJDK 21 JDK
#   Apache Maven
#
# Usage:
#   chmod +x install-dev-tools.sh
#   sudo ./install-dev-tools.sh
# ==========================================================

echo "======================================================="
echo "           Install Development Tools                   "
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
# Root and OS verification
# ----------------------------------------------------------

step "Root and OS verification"

if [[ $EUID -ne 0 ]]; then
    fail "Run using sudo bash ./install-dev-tools.sh "
    exit 1
fi

source /etc/os-release

if [[ "$ID" != "debian" ]] ||
   [[ "$VERSION_ID" != "12" && "$VERSION_ID" != "13" ]]; then
    fail "Only Debian 12 and Debian 13 are supported."
    exit 1
fi

ARCH=$(dpkg --print-architecture)

if [[ "$ARCH" != "amd64" ]]; then
    fail "This script supports amd64 only."
    exit 1
fi

# Identify the actual desktop user.
if [[ -n "${SUDO_USER:-}" && "$SUDO_USER" != "root" ]]; then
    USER_NAME="$SUDO_USER"
else
    USER_NAME=$(logname 2>/dev/null || true)
fi

if [[ -z "$USER_NAME" || "$USER_NAME" == "root" ]] ||
   ! id "$USER_NAME" >/dev/null 2>&1; then
    fail "Could not identify the normal desktop user."
    exit 1
fi

USER_HOME=$(getent passwd "$USER_NAME" | cut -d: -f6)

KEYDIR=/etc/apt/keyrings

export DEBIAN_FRONTEND=noninteractive

say "=============================================="
say " DEBIAN DEVELOPER WORKSTATION INSTALLER"
say "=============================================="
say "Debian: $VERSION_ID"
say "Architecture: $ARCH"
say "User: $USER_NAME"
say "=============================================="

# ----------------------------------------------------------
# 1. Base dependencies and Git
# ----------------------------------------------------------

step "Installing base packages and Git"

apt-get update

apt-get install -y \
    ca-certificates \
    curl \
    wget \
    gnupg \
    git \
    unzip \
    tar \
    fontconfig \
    build-essential

install -d -m 0755 "$KEYDIR"

ok "Base packages and Git installed"

# ----------------------------------------------------------
# 2. Google Chrome
# ----------------------------------------------------------

step "Installing Google Chrome"

curl -fsSL --retry 3 \
    https://dl.google.com/linux/linux_signing_key.pub \
    | gpg --batch --yes --dearmor \
    -o "$KEYDIR/google-chrome.gpg"

chmod 0644 "$KEYDIR/google-chrome.gpg"

cat > /etc/apt/sources.list.d/google-chrome.list <<EOF
deb [arch=amd64 signed-by=$KEYDIR/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main
EOF

apt-get update

apt-get install -y google-chrome-stable

ok "Google Chrome installed"

# ----------------------------------------------------------
# 3. GitHub CLI
# ----------------------------------------------------------

step "Installing GitHub CLI"

curl -fsSL --retry 3 \
    https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    -o "$KEYDIR/githubcli-archive-keyring.gpg"

chmod 0644 "$KEYDIR/githubcli-archive-keyring.gpg"

cat > /etc/apt/sources.list.d/github-cli.list <<EOF
deb [arch=amd64 signed-by=$KEYDIR/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main
EOF

apt-get update

apt-get install -y gh

ok "GitHub CLI installed"

# ----------------------------------------------------------
# 4. Visual Studio Code
# ----------------------------------------------------------

step "Installing Microsoft Visual Studio Code"

curl -fsSL --retry 3 \
    https://packages.microsoft.com/keys/microsoft.asc \
    | gpg --batch --yes --dearmor \
    -o "$KEYDIR/microsoft.gpg"

chmod 0644 "$KEYDIR/microsoft.gpg"

cat > /etc/apt/sources.list.d/vscode.sources <<EOF
Types: deb
URIs: https://packages.microsoft.com/repos/code
Suites: stable
Components: main
Architectures: amd64
Signed-By: $KEYDIR/microsoft.gpg
EOF

apt-get update

apt-get install -y code

ok "Visual Studio Code installed"

# ----------------------------------------------------------
# 5. OpenJDK 21
# ----------------------------------------------------------

step "Installing OpenJDK 21 JDK"

apt-get install -y openjdk-21-jdk

JAVA_BIN=$(readlink -f "$(command -v javac)")
JAVA_HOME_PATH=${JAVA_BIN%/bin/javac}

if [[ ! -x "$JAVA_HOME_PATH/bin/java" ]]; then
    fail "Could not determine Java installation directory."
    exit 1
fi

cat > /etc/profile.d/java.sh <<EOF
export JAVA_HOME="$JAVA_HOME_PATH"
export PATH="\$JAVA_HOME/bin:\$PATH"
EOF

chmod 0644 /etc/profile.d/java.sh

export JAVA_HOME="$JAVA_HOME_PATH"
export PATH="$JAVA_HOME/bin:$PATH"

ok "OpenJDK 21 installed"
say "JAVA_HOME=$JAVA_HOME"

# ----------------------------------------------------------
# 6. Apache Maven
# ----------------------------------------------------------

step "Installing Apache Maven"

apt-get install -y maven

MAVEN_BIN=$(readlink -f "$(command -v mvn)")
MAVEN_HOME_PATH=${MAVEN_BIN%/bin/mvn}

cat > /etc/profile.d/maven.sh <<EOF
export MAVEN_HOME="$MAVEN_HOME_PATH"
export PATH="\$MAVEN_HOME/bin:\$PATH"
EOF

chmod 0644 /etc/profile.d/maven.sh

export MAVEN_HOME="$MAVEN_HOME_PATH"
export PATH="$MAVEN_HOME/bin:$PATH"

ok "Apache Maven installed"
say "MAVEN_HOME=$MAVEN_HOME"

# ----------------------------------------------------------
# 7. Atom Editor 1.60.0
# ----------------------------------------------------------

step "Installing archived Atom Editor 1.60.0"

ATOM_URL="https://github.com/atom/atom/releases/download/v1.60.0/atom-amd64.deb"

ATOM_DEB=$(mktemp --suffix=.deb)

if curl -fL --retry 3 "$ATOM_URL" -o "$ATOM_DEB"; then
    if apt-get install -y "$ATOM_DEB"; then
        ok "Atom Editor installed"
    else
        warn "Atom installation failed. Continuing."
    fi
else
    warn "Atom download failed. Continuing."
fi

rm -f "$ATOM_DEB"

# Atom is discontinued and no longer receives security updates.

# ----------------------------------------------------------
# 8. Verification
# ----------------------------------------------------------

step "Verifying installations"

say ""
say "=============================================="
say " INSTALLATION VERSIONS"
say "=============================================="

printf "%-22s %s\n" "Chrome:" \
    "$(google-chrome --version)"

printf "%-22s %s\n" "Git:" \
    "$(git --version)"

printf "%-22s %s\n" "GitHub CLI:" \
    "$(gh --version | head -n 1)"

printf "%-22s %s\n" "VS Code:" \
    "$(code --version | head -n 1)"

printf "%-22s %s\n" "Java:" \
    "$(java -version 2>&1 | head -n 1)"

printf "%-22s %s\n" "Java Compiler:" \
    "$(javac -version 2>&1)"

printf "%-22s %s\n" "Maven:" \
    "$(mvn -version | head -n 1)"

printf "%-22s %s\n" "JAVA_HOME:" "$JAVA_HOME"

printf "%-22s %s\n" "MAVEN_HOME:" "$MAVEN_HOME"

if command -v atom >/dev/null 2>&1; then
    printf "%-22s %s\n" "Atom:" "Installed"
else
    warn "Atom command not found."
fi

# ----------------------------------------------------------
# Git identity (configure later if not already configured)
# ----------------------------------------------------------

say ""
say "=============================================="
say " NEXT STEPS"
say "=============================================="

say "1. Authenticate GitHub:"
say "   gh auth login"

say ""
say "2. Configure Git identity if needed:"
say "   git config --global user.name \"Your Name\""
say "   git config --global user.email \"your@email.com\""

say ""
say "3. Check Java:"
say "   java -version"
say "   javac -version"

say ""
say "4. Check Maven:"
say "   mvn -version"

say ""
say "5. Launch VS Code:"
say "   code ."

say ""
say "6. Launch Atom:"
say "   atom"

say ""
say "Environment variables were configured in:"
say "   /etc/profile.d/java.sh"
say "   /etc/profile.d/maven.sh"

say ""
say "${GREEN}=============================================="
say " INSTALLATION WORKFLOW FINISHED"
say "==============================================${RESET}"

say "Log out and back in, or open a new login shell,"
say "to load the environment variables."
