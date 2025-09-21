#!/bin/bash
set -e

# Load environment variables from .env if available
if [ -f .env ]; then
    export $(grep -v '^#' .env | xargs)
fi

# Default PORT if not set
PORT=${PORT:-5002}

# Run end-to-end tests
echo "🚀 Starting service for E2E tests on port $PORT..."

# Start the service in the background
docker compose up -d sample-service

# Wait for service to be ready
./scripts/wait-for-service.sh "http://localhost:$PORT/api/v1/health" 60

echo "🧪 Running E2E tests..."

# Navigate to e2e directory and run tests
cd tests/e2e

# Install dependencies if not already installed
if [ ! -d "node_modules" ]; then
    echo "📦 Installing E2E test dependencies..."
    npm install
fi

# Install Playwright browsers if needed
npx playwright install

# Run the tests
npm test

echo "✅ E2E tests completed successfully!"

# Cleanup
cd ../..
./scripts/cleanup-e2e.sh
