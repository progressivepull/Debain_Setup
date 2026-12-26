#!/usr/bin/env bash
#
# Apache Kafka 4.4.0 Installation for Debian
# Installation: /opt/kafka
# Mode: KRaft Dynamic Quorum (single node)
# ZooKeeper: Not required
# Service: kafka.service
# Data: /var/lib/kafka/data
# Logs: /var/log/kafka
# Listens on localhost only
#

set -Eeuo pipefail
umask 022

echo "====Apache Kafka 4.4.0 Installation for Debian===="

# --------------------------------------------------
# Configuration
# --------------------------------------------------

KAFKA_VERSION="4.4.0"
SCALA_VERSION="2.13"

KAFKA_HOME="/opt/kafka"
KAFKA_USER="kafka"
KAFKA_GROUP="kafka"

KAFKA_DATA="/var/lib/kafka/data"
KAFKA_LOGS="/var/log/kafka"
KAFKA_CONFIG="/etc/kafka"
CLUSTER_ID_FILE="/etc/kafka/cluster.id"
SERVER_PROPERTIES="$KAFKA_HOME/config/server.properties"

DOWNLOAD_DIR="/home/john/Documents/kafka_download"

echo "# --------------------------------------------------"
echo "# Configuration"
echo "# --------------------------------------------------"
echo ""
echo "KAFKA_VERSION=\"$KAFKA_VERSION\""
echo "SCALA_VERSION=\"$SCALA_VERSION\""
echo ""
echo "KAFKA_HOME=\"$KAFKA_HOME\""
echo "KAFKA_USER=\"$KAFKA_USER\""
echo "KAFKA_GROUP=\"$KAFKA_GROUP\""
echo ""
echo "KAFKA_DATA=\"$KAFKA_DATA\""
echo "KAFKA_LOGS=\"$KAFKA_LOGS\""
echo "KAFKA_CONFIG=\"$KAFKA_CONFIG\""
echo "CLUSTER_ID_FILE=\"$CLUSTER_ID_FILE\""
echo "SERVER_PROPERTIES=\"$SERVER_PROPERTIES\""

echo "DOWNLOAD_DIR=\"$DOWNLOAD_DIR\""


if [[ -d "${DOWNLOAD_DIR}" ]]; then
  echo "Directory already exists: ${DOWNLOAD_DIR}"
else
  mkdir -p "${DOWNLOAD_DIR}"
  echo "Created directory: ${DOWNLOAD_DIR}"
fi


ARCHIVE="kafka_${SCALA_VERSION}-${KAFKA_VERSION}.tgz"
ARCHIVE_PATH="${DOWNLOAD_DIR}/${ARCHIVE}"
# Current releases live on downloads.apache.org, older ones on archive.apache.org
MIRRORS=(
    "https://downloads.apache.org/kafka/${KAFKA_VERSION}"
    "https://archive.apache.org/dist/kafka/${KAFKA_VERSION}"
)

echo "Downloading Kafka ${KAFKA_VERSION} (Scala ${SCALA_VERSION}): ${ARCHIVE}"


if [[ -s "${ARCHIVE_PATH}" ]]; then
    echo "Already downloaded Kafka ${KAFKA_VERSION}: ${ARCHIVE_PATH} (skipping download)"
else
    echo "Downloading Kafka ${KAFKA_VERSION} (Scala ${SCALA_VERSION}): ${ARCHIVE}"

    downloaded=false
    for base_url in "${MIRRORS[@]}"; do
        url="${base_url}/${ARCHIVE}"
        echo "Trying ${url}"
        if curl -fL -o "${ARCHIVE_PATH}" "${url}"; then
            echo "Downloaded Kafka ${KAFKA_VERSION} to ${ARCHIVE_PATH}"
            downloaded=true
            break
        fi
    done

    if [[ "$downloaded" != true ]]; then
        echo "Failed to download ${ARCHIVE} (Kafka ${KAFKA_VERSION}) from all mirrors" >&2
        exit 1
    fi
fi

# --------------------------------------------------
# Cleanup and error reporting
# --------------------------------------------------

die() {
    echo "ERROR: $*" >&2
    exit 1
}

# --------------------------------------------------
# Root check
# --------------------------------------------------

[[ "$EUID" -eq 0 ]] || die "Please run with sudo: sudo bash install-kafka.sh"

echo "=========================================="
echo " Apache Kafka $KAFKA_VERSION Debian Installation"
echo " Installation: $KAFKA_HOME"
echo "=========================================="
