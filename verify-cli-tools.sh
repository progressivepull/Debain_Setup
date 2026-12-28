
#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Debian 12 / Debian 13 Development Tools Installer
#
# Software:
#   - Node.js 24 LTS
#   - npm
#   - Python 3, pip, venv
#   - Anaconda Distribution
#   - Angular CLI
#
# Target: AMD64 / x86_64
# User: Current logged-in user
#
# Usage:
#   chmod +x install-development-tools.sh
#   ./install-development-tools.sh
# ==========================================================


RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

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

log() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1" >&2
    exit 1
}


ANACONDA_DIR="$HOME/anaconda3"

# -----------------------------
# Verify installations
# -----------------------------

step "Verify installations"

echo
echo "=========================================================="
echo " INSTALLATION SUMMARY"
echo "=========================================================="

echo
echo "Node.js:"
node --version

echo
echo "npm:"
npm --version

echo
echo "Python:"
python3 --version

echo
echo "pip:"
python3 -m pip --version

echo
echo "Angular CLI:"
ng --version

echo
echo "Anaconda:"
"$ANACONDA_DIR/bin/conda" --version

echo
echo "=========================================================="

success "Development tools installation completed!"

echo
warning "Close and reopen your terminal to activate Conda."
echo
echo "Useful commands:"
echo "  node --version"
echo "  npm --version"
echo "  python3 --version"
echo "  conda --version"
echo "  ng version"
echo
