#!/bin/sh

set -eu

echo "========================================"
echo "Generating Prometheus configuration..."
echo "========================================"

#
# Validate required environment variables
#

: "${GLOBAL_AUTH_TOKEN:?GLOBAL_AUTH_TOKEN is required}"
: "${APP_GATEWAY_TARGET:?APP_GATEWAY_TARGET is required}"
: "${APP_AUTH_TARGET:?APP_AUTH_TARGET is required}"

#
# Generate config
#

mkdir -p /build

envsubst \
    < /templates/prometheus.yml.template \
    > /build/prometheus.yml

echo "Prometheus configuration generated."

echo
echo "Generated scrape targets:"

grep -A2 "targets:" /build/prometheus.yml || true

echo
echo "Done."

# advantage of using above sh code
#fails immediately if env vars are missing
#prints useful logs
#no Prometheus-specific logic