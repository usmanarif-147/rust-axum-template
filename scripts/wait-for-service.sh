#!/bin/bash
set -e

# Wait for service to be ready
# Usage: ./scripts/wait-for-service.sh [timeout_seconds]

PORT=${PORT:-5002}   # default if not set in .env
TIMEOUT=${1:-60}     # allow custom timeout, default 60
INTERVAL=2
URL="http://localhost:${PORT}/api/v1/health"

echo "⏳ Waiting for service at $URL (timeout: ${TIMEOUT}s)..."

for ((i=0; i<TIMEOUT; i+=INTERVAL)); do
    if curl -f -s "$URL" > /dev/null 2>&1; then
        echo "✓ Service is ready after ${i}s"
        exit 0
    fi

    echo "⏳ Waiting... (${i}s/${TIMEOUT}s)"
    sleep $INTERVAL
done

echo "❌ Service failed to become ready within ${TIMEOUT}s"
exit 1
