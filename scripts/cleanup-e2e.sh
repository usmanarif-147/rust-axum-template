#!/bin/bash
set -e

echo "🧹 Cleaning up E2E test environment..."

# Stop and remove containers
docker compose down -v

# Remove test artifacts (optional - comment out if you want to keep them)
# rm -rf tests/e2e/test-results/
# rm -rf tests/e2e/playwright-report/

echo "✅ E2E cleanup completed!"