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

TOTAL=1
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
# Git identity (configure later if not already configured)
# ----------------------------------------------------------


step "Verify installations"

say "1. Authenticate GitHub:"
say "   gh auth login"

say ""
say "2. Configure Git identity if needed:"
say "   git config --global user.name \"Your Name\""
say "   git config --global user.email \"your@email.com\""

say ""
say "3 Java:"
java -version

say "Java Compile:"
javac -version

say ""
say "4. Maven:"
mvn -version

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
say ""

say "Log out and back in, or open a new login shell,"
say "to load the environment variables."
