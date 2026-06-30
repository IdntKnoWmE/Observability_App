#!/bin/sh

set -eu

CONFIG_FILE=/etc/prometheus/prometheus.yml

echo "========================================"
echo "Validating Prometheus configuration..."
echo "========================================"

promtool check config "$CONFIG_FILE"

echo
echo "Configuration valid."

echo "========================================"
echo "Validating Prometheus env components..."
echo "========================================"

: "${PROMETHEUS_RETENTION_TIME:?PROMETHEUS_RETENTION_TIME is required}"
: "${PROMETHEUS_RETENTION_SIZE:?PROMETHEUS_RETENTION_SIZE is required}"

echo
echo "Env Components valid."

echo "========================================"
echo "Starting Prometheus..."
echo "========================================"

exec prometheus \
    --config.file="$CONFIG_FILE" \
    --storage.tsdb.path=/prometheus \
    --storage.tsdb.retention.time="${PROMETHEUS_RETENTION_TIME}" \
    --storage.tsdb.retention.size="${PROMETHEUS_RETENTION_SIZE}" \
    --web.enable-lifecycle \
    --web.enable-remote-write-receiver


# This file has only 2 responsibilities:
#validate
#start