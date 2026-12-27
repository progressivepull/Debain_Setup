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
# Check root
# ----------------------------------------------------------

step "Check root"

if [[ "$EUID" -ne 0 ]]; then
    echo "Run this script using sudo."
    echo "sudo bash install-kafka.sh"
    exit 1
fi


# ----------------------------------------------------------
# Install required packages
# ----------------------------------------------------------

step "Install required packages"


echo "Installing Java and dependencies..."

apt-get update

apt-get install -y \
    openjdk-21-jdk \
    curl \
    tar \
    ca-certificates \
    procps

# ----------------------------------------------------------
# Verify Java
# ----------------------------------------------------------

step "Verify Java"
java -version

# ----------------------------------------------------------
# Create download directory
# ----------------------------------------------------------

step "Create download directory"

mkdir -p "$DOWNLOAD_DIR"

echo "Temporary Download Path : $DOWNLOAD_DIR"

# ----------------------------------------------------------
# Download Kafka
# ----------------------------------------------------------

step "Download Kafka"

if [[ ! -f "$DOWNLOAD_DIR/$ARCHIVE" ]]; then
    echo "Downloading Kafka ${KAFKA_VERSION}..."

    curl -fL "$DOWNLOAD_URL" \
        -o "$DOWNLOAD_DIR/$ARCHIVE"
else
    echo "Kafka archive already downloaded."
fi

# ----------------------------------------------------------
# Check existing installation
# ----------------------------------------------------------


step "Check existing installation"

if [[ -d "$KAFKA_DIR/bin" ]]; then
    echo "Kafka installation already exists at $KAFKA_DIR"
    echo "Skipping extraction to protect existing installation."
else
    echo "Extracting Kafka..."

    tar -xzf "$DOWNLOAD_DIR/$ARCHIVE" \
        -C /opt

    mv "/opt/kafka_${SCALA_VERSION}-${KAFKA_VERSION}" \
        "$KAFKA_DIR"
fi

# ----------------------------------------------------------
# Create Kafka data directory
# ----------------------------------------------------------


step "Create Kafka data directory"

mkdir -p "$KAFKA_DIR/data"

# ----------------------------------------------------------
#  Configure single-node KRaft
# ----------------------------------------------------------


step "Configure single-node KRaft"

cat > "$KAFKA_DIR/config/server.properties" <<EOF
process.roles=broker,controller
node.id=1

controller.quorum.bootstrap.servers=localhost:9093

listeners=PLAINTEXT://:9092,CONTROLLER://:9093

advertised.listeners=PLAINTEXT://localhost:9092

listener.security.protocol.map=CONTROLLER:PLAINTEXT,PLAINTEXT:PLAINTEXT

controller.listener.names=CONTROLLER

inter.broker.listener.name=PLAINTEXT

log.dirs=$KAFKA_DIR/data

num.partitions=1

offsets.topic.replication.factor=1

transaction.state.log.replication.factor=1

transaction.state.log.min.isr=1

group.initial.rebalance.delay.ms=0
EOF

# ----------------------------------------------------------
# Set permissions
# ----------------------------------------------------------


step "Set permissions"

chmod -R 755 "$KAFKA_DIR"

# ----------------------------------------------------------
# Format storage only if metadata does not exist
# ----------------------------------------------------------


step "Format storage only if metadata does not exist"

if [[ ! -f "$KAFKA_DIR/data/meta.properties" ]]; then

    echo "Generating Kafka Cluster ID..."

    KAFKA_CLUSTER_ID=$(
        "$KAFKA_DIR/bin/kafka-storage.sh" random-uuid
    )

    echo "Formatting Kafka storage..."

    "$KAFKA_DIR/bin/kafka-storage.sh" format \
        --standalone \
        -t "$KAFKA_CLUSTER_ID" \
        -c "$KAFKA_DIR/config/server.properties"

else
    echo "Kafka storage already formatted."
fi


# ----------------------------------------------------------
# Create systemd service
# ----------------------------------------------------------


step "Create systemd service"

cat > /etc/systemd/system/kafka.service <<EOF
[Unit]
Description=Apache Kafka Server
After=network.target

[Service]
Type=simple
WorkingDirectory=$KAFKA_DIR

ExecStart=$KAFKA_DIR/bin/kafka-server-start.sh $KAFKA_DIR/config/server.properties

ExecStop=$KAFKA_DIR/bin/kafka-server-stop.sh

Restart=on-failure
RestartSec=5

LimitNOFILE=100000

[Install]
WantedBy=multi-user.target
EOF

# ----------------------------------------------------------
# Enable and start Kafka
# ----------------------------------------------------------


step "Enable and start Kafka"

systemctl daemon-reload

systemctl enable kafka

systemctl restart kafka

echo "Waiting for Kafka..."

sleep 10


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
