#!/usr/bin/env bash
set -Eeuo pipefail

# Debian 12/13 amd64 developer workstation installer.
# Usage: sudo bash install-dev-tools.sh
# Optional archived Atom installation: sudo INSTALL_ATOM=1 bash install-dev-tools.sh
# Notepad++ is installed through the community-maintained Snap package (Wine-based).

RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
CYAN='\033[0;36m'; BOLD='\033[1m'; RESET='\033[0m'
STEP=0; TOTAL=10

say() { printf '%b\n' "$*"; }
step() {
  STEP=$((STEP+1))
  local done=$(( (STEP-1)*30/TOTAL )) i
  printf '\n%b[%02d/%02d] %s%b\n' "$CYAN$BOLD" "$STEP" "$TOTAL" "$1" "$RESET"
  printf '['
  for ((i=0;i<30;i++)); do if ((i<done)); then printf '#'; else printf '-'; fi; done
  printf '] %d%%\n' "$(( (STEP-1)*100/TOTAL ))"
}
ok() { say "${GREEN}[OK]${RESET} $*"; }
warn() { say "${YELLOW}[WARN]${RESET} $*"; }
fail() { say "${RED}[ERROR]${RESET} $*" >&2; }
trap 'rc=$?; fail "Stopped at line $LINENO (exit $rc)."; exit "$rc"' ERR

[[ $EUID -eq 0 ]] || { fail 'Run with sudo.'; exit 1; }
source /etc/os-release
[[ ${ID:-} == debian && ( ${VERSION_ID:-} == 12 || ${VERSION_ID:-} == 13 ) ]] || {
  fail 'Supported systems: Debian 12 and 13.'; exit 1;
}
ARCH=$(dpkg --print-architecture)
[[ $ARCH == amd64 ]] || { fail 'This script currently supports amd64 only.'; exit 1; }
CODENAME=$VERSION_CODENAME
KEYDIR=/etc/apt/keyrings
USER_NAME=${SUDO_USER:-}
export DEBIAN_FRONTEND=noninteractive

say "${CYAN}${BOLD}========================================================"
say '          DEBIAN DEVELOPER TOOLS INSTALLER'
say "========================================================${RESET}"
say "Debian $VERSION_ID ($CODENAME) / $ARCH"
say 'Chrome | Podman | Docker | Compose | Git | GitHub CLI'
say 'VS Code | Notepad++ | Atom (optional archived release)'

step 'System packages and Git'
apt-get update
apt-get install -y ca-certificates curl wget gnupg git uidmap slirp4netns fuse-overlayfs
install -d -m 0755 "$KEYDIR"
ok 'Base dependencies and Git installed'

step 'Google Chrome repository and browser'
curl -fsSL --retry 3 https://dl.google.com/linux/linux_signing_key.pub \
  | gpg --batch --yes --dearmor -o "$KEYDIR/google-chrome.gpg"
chmod 0644 "$KEYDIR/google-chrome.gpg"
printf 'deb [arch=amd64 signed-by=%s/google-chrome.gpg] https://dl.google.com/linux/chrome/deb/ stable main\n' "$KEYDIR" \
  > /etc/apt/sources.list.d/google-chrome.list
apt-get update
apt-get install -y google-chrome-stable
ok 'Google Chrome installed'

step 'Podman container engine'
apt-get install -y podman
ok 'Podman installed'

step 'Docker official APT repository'
# Avoid destructive replacement of existing distro Docker/runtime installations.
conflicts=()
for p in docker.io docker-compose docker-doc podman-docker containerd runc; do
  if dpkg-query -W -f='${Status}' "$p" 2>/dev/null | grep -qx 'install ok installed'; then
    conflicts+=("$p")
  fi
done
if ((${#conflicts[@]})); then
  fail "Conflicting packages detected: ${conflicts[*]}"
  fail 'Review/remove conflicts manually, then rerun; nothing was automatically removed.'
  exit 1
fi
curl -fsSL --retry 3 https://download.docker.com/linux/debian/gpg -o "$KEYDIR/docker.asc"
chmod 0644 "$KEYDIR/docker.asc"
cat > /etc/apt/sources.list.d/docker.sources <<EOT
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $CODENAME
Components: stable
Architectures: $ARCH
Signed-By: $KEYDIR/docker.asc
EOT
apt-get update
ok 'Docker repository configured'

step 'Docker Engine, Buildx and Compose v2'
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl enable --now docker
ok 'Docker Engine and Compose installed'

step 'GitHub CLI'
curl -fsSL --retry 3 https://cli.github.com/packages/githubcli-archive-keyring.gpg \
  -o "$KEYDIR/githubcli-archive-keyring.gpg"
chmod 0644 "$KEYDIR/githubcli-archive-keyring.gpg"
printf 'deb [arch=%s signed-by=%s/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main\n' \
  "$ARCH" "$KEYDIR" > /etc/apt/sources.list.d/github-cli.list
apt-get update
apt-get install -y gh
ok 'GitHub CLI installed'

step 'Microsoft Visual Studio Code'
curl -fsSL --retry 3 https://packages.microsoft.com/keys/microsoft.asc \
  | gpg --batch --yes --dearmor -o "$KEYDIR/microsoft.gpg"
chmod 0644 "$KEYDIR/microsoft.gpg"
printf 'deb [arch=amd64 signed-by=%s/microsoft.gpg] https://packages.microsoft.com/repos/code stable main\n' \
  "$KEYDIR" > /etc/apt/sources.list.d/vscode.list
apt-get update
apt-get install -y code
ok 'VS Code installed'

step 'Notepad++ (community Snap package, using Wine)'
# This is a third-party Snap wrapper, not an official Notepad++ Linux release.
apt-get install -y snapd
systemctl enable --now snapd.socket
if command -v snap >/dev/null 2>&1; then
  if snap list notepad-plus-plus >/dev/null 2>&1; then
    ok 'Notepad++ Snap already installed'
  elif snap install notepad-plus-plus; then
    ok 'Notepad++ Snap installed'
  else
    warn 'Notepad++ Snap installation failed; continue with other tools.'
    warn 'Snapd may require a reboot before installing snaps.'
  fi
else
  warn 'snap command unavailable; Notepad++ was not installed.'
fi

step 'Atom Editor (archived, opt-in only)'
if [[ ${INSTALL_ATOM:-0} == 1 ]]; then
  warn 'Atom is discontinued and unmaintained. Use only if you accept its security risks.'
  atom_deb=$(mktemp --suffix=.deb)
  trap 'rm -f "$atom_deb"' EXIT
  curl -fL --retry 3 \
    https://github.com/atom/atom/releases/download/v1.60.0/atom-amd64.deb \
    -o "$atom_deb"
  apt-get install -y "$atom_deb"
  rm -f "$atom_deb"
  trap - EXIT
  ok 'Archived Atom 1.60.0 installed'
else
  warn 'Atom skipped (discontinued). To opt in, set INSTALL_ATOM=1.'
fi

step 'Verification and summary'
printf '\n%-19s %s\n' 'Google Chrome:' "$(google-chrome --version)"
printf '%-19s %s\n' 'Podman:' "$(podman --version)"
printf '%-19s %s\n' 'Docker:' "$(docker --version)"
printf '%-19s %s\n' 'Docker Compose:' "$(docker compose version)"
printf '%-19s %s\n' 'Git:' "$(git --version)"
printf '%-19s %s\n' 'GitHub CLI:' "$(gh --version | head -n 1)"
printf '%-19s %s\n' 'VS Code:' "$(code --version --no-sandbox --user-data-dir=/tmp/vscode-install-check | head -n 1)"
if snap list notepad-plus-plus >/dev/null 2>&1; then
  ok 'Notepad++ installed via Snap'
else
  warn 'Notepad++ not confirmed installed'
fi
if command -v atom >/dev/null 2>&1; then ok 'Atom command found'; fi
systemctl is-active --quiet docker && ok 'Docker service active'

printf '\n['; printf '%30s' '' | tr ' ' '#'; printf '] 100%%\n'
say "${GREEN}${BOLD}Installation workflow finished.${RESET}"
say 'Next steps (run as your normal user):'
say '  sudo docker run --rm hello-world'
say '  podman run --rm docker.io/library/hello-world'
say '  gh auth login'
say '  code .'
say '  /snap/bin/notepad-plus-plus  # if Snap installed'
if [[ -n $USER_NAME && $USER_NAME != root ]]; then
  warn "Docker group access was NOT granted to $USER_NAME (it is root-equivalent)."
  say "Optional: sudo usermod -aG docker '$USER_NAME'  # then log out/in"
fi
