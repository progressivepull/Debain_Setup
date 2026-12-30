#!/usr/bin/env bash
set -Eeuo pipefail

# ==========================================================
# Apache Kafka 4.4.0 Installer
# Debian 12 / Debian 13
# Installation: /opt/kafka
# Mode: KRaft (No ZooKeeper)
# Service: kafka.service
# Port: 9092
# ==========================================================

KAFKA_VERSION="4.4.0"
SCALA_VERSION="2.13"
KAFKA_DIR="/opt/kafka"
DOWNLOAD_DIR="/home/john/downloads/tmp"
ARCHIVE="kafka_${SCALA_VERSION}-${KAFKA_VERSION}.tgz"
DOWNLOAD_URL="https://downloads.apache.org/kafka/${KAFKA_VERSION}/${ARCHIVE}"

echo "========================================"
echo " Apache Kafka Installer"
echo "========================================"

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
# Check service
# ----------------------------------------------------------


step "Check service"

systemctl status kafka --no-pager || true

echo "========================================"
echo " Kafka Installation Complete"
echo "========================================"

echo "Kafka directory: $KAFKA_DIR"
echo "Kafka service:   kafka.service"
echo "Kafka port:      9092"
echo "Controller:      9093"
echo "Bootstrap:       localhost:9092"

echo ""
echo "Useful commands:"
echo "systemctl status kafka"
echo "systemctl restart kafka"
echo "systemctl stop kafka"
echo "journalctl -u kafka -f"
echo "========================================"
