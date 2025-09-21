# Rust Microservice Docker Makefile
# Colors for output
RED := \033[31m
GREEN := \033[32m
YELLOW := \033[33m
BLUE := \033[34m
MAGENTA := \033[35m
CYAN := \033[36m
RESET := \033[0m

# Environment variables with defaults
PORT ?= 5002
GRPC_PORT ?= 5003

# Docker Compose files
COMPOSE_FILE_BASE := docker-compose.yml
COMPOSE_FILE_DEV := docker-compose.dev.yml
COMPOSE_FILE_PROD := docker-compose.prod.yml

# Project name (derived from directory name)
PROJECT_NAME := $(shell basename $(CURDIR))

.PHONY: help dev dev-build dev-logs dev-down prod prod-build prod-logs prod-down test test-unit test-integration test-e2e test-rust test-all test-watch audit deny security build clean prune rebuild logs shell ps status

# Default target
.DEFAULT_GOAL := help

## Development Commands

# Docker command: PORT=5002 GRPC_PORT=5003 docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d
dev: ## Start development environment with hot reload
	@echo "$(GREEN)Starting development environment...$(RESET)"
	@echo "$(CYAN)Ports: HTTP=$(PORT), gRPC=$(GRPC_PORT)$(RESET)"
	@PORT=$(PORT) GRPC_PORT=$(GRPC_PORT) docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) up -d
	@echo "$(GREEN)Development environment started successfully!$(RESET)"
	@echo "$(YELLOW)Use 'make dev-logs' to view logs$(RESET)"

# Docker command: PORT=5002 GRPC_PORT=5003 docker-compose -f docker-compose.yml -f docker-compose.dev.yml up -d --build
dev-build: ## Build and start development environment (force rebuild)
	@echo "$(GREEN)Building and starting development environment...$(RESET)"
	@PORT=$(PORT) GRPC_PORT=$(GRPC_PORT) docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) up -d --build
	@echo "$(GREEN)Development environment built and started!$(RESET)"

# Docker command: docker-compose -f docker-compose.yml -f docker-compose.dev.yml logs -f
dev-logs: ## View development environment logs
	@echo "$(BLUE)Showing development logs (Ctrl+C to exit)...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) logs -f

# Docker command: docker-compose -f docker-compose.yml -f docker-compose.dev.yml down
dev-down: ## Stop development environment
	@echo "$(YELLOW)Stopping development environment...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) down
	@echo "$(GREEN)Development environment stopped.$(RESET)"

## Production Commands

# Docker command: docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d
prod: ## Start production environment
	@echo "$(GREEN)Starting production environment...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) up -d
	@echo "$(GREEN)Production environment started successfully!$(RESET)"
	@echo "$(YELLOW)Use 'make prod-logs' to view logs$(RESET)"

# Docker command: docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
prod-build: ## Build and start production environment (force rebuild)
	@echo "$(GREEN)Building and starting production environment...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) up -d --build
	@echo "$(GREEN)Production environment built and started!$(RESET)"

# Docker command: docker-compose -f docker-compose.yml -f docker-compose.prod.yml logs -f
prod-logs: ## View production environment logs
	@echo "$(BLUE)Showing production logs (Ctrl+C to exit)...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) logs -f

# Docker command: docker-compose -f docker-compose.yml -f docker-compose.prod.yml down
prod-down: ## Stop production environment
	@echo "$(YELLOW)Stopping production environment...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) down
	@echo "$(GREEN)Production environment stopped.$(RESET)"

## Testing & Security Commands

# Docker command: docker-compose -f docker-compose.yml run --rm sample-tests
test: ## Run all tests in Docker (backward compatibility - use test-rust for Rust only)
	@echo "$(BLUE)Running all Rust tests...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) run --rm sample-tests
	@echo "$(GREEN)Tests completed!$(RESET)"

# Docker command: docker-compose -f docker-compose.yml run --rm sample-tests cargo test tests::unit
test-unit: ## Run only unit tests
	@echo "$(BLUE)Running unit tests...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) run --rm sample-tests cargo test tests::unit -- --nocapture
	@echo "$(GREEN)Unit tests completed!$(RESET)"

# Docker command: docker-compose -f docker-compose.yml run --rm sample-tests cargo test tests::integration
test-integration: ## Run only integration tests
	@echo "$(BLUE)Running integration tests...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) run --rm sample-tests cargo test tests::integration -- --nocapture
	@echo "$(GREEN)Integration tests completed!$(RESET)"

# Docker command: docker run --rm -v "$$(pwd)/tests/e2e:/tests" -w /tests --network=host mcr.microsoft.com/playwright:latest npm test
test-e2e: ## Run end-to-end tests with Playwright
	@echo "$(BLUE)Starting service for E2E tests...$(RESET)"
	@PORT=$(PORT) GRPC_PORT=$(GRPC_PORT) docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) up -d sample-service-dev
	@echo "$(BLUE)Waiting for service to be ready...$(RESET)"
	@sleep 5
	@echo "$(BLUE)Running E2E tests...$(RESET)"
	@docker run --rm -v "$$(pwd)/tests/e2e:/tests" -w /tests \
		--network="$(PROJECT_NAME)_default" \
		-e BASE_URL="http://sample-service-dev:$(PORT)" \
		mcr.microsoft.com/playwright:latest \
		sh -c "npm install && npm test" || \
		(echo "$(RED)E2E tests failed$(RESET)" && docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) down && exit 1)
	@echo "$(GREEN)E2E tests completed!$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) down

# Docker command: docker-compose -f docker-compose.yml run --rm sample-tests
test-rust: ## Run all Rust tests (unit + integration)
	@echo "$(BLUE)Running all Rust tests (unit + integration)...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) run --rm sample-tests
	@echo "$(GREEN)All Rust tests completed!$(RESET)"

# Combined command: Run all tests including E2E
test-all: test-rust test-e2e ## Run all tests (Rust + E2E)
	@echo "$(GREEN)All tests completed!$(RESET)"

# Docker command: docker-compose -f docker-compose.yml -f docker-compose.dev.yml up sample-service-dev (with cargo watch)
test-watch: ## Run tests in watch mode (requires dev environment)
	@echo "$(BLUE)Starting test watch mode...$(RESET)"
	@echo "$(YELLOW)This requires development environment to be running$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) exec sample-service-dev cargo watch -x "test -- --nocapture" || \
		echo "$(RED)Development container not running. Start with 'make dev' first.$(RESET)"

# Docker command: docker-compose -f docker-compose.yml run --rm sample-audit
audit: ## Run security audit
	@echo "$(BLUE)Running security audit...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) run --rm sample-audit
	@echo "$(GREEN)Security audit completed!$(RESET)"

# Docker command: docker-compose -f docker-compose.yml run --rm sample-deny
deny: ## Run dependency policy checks
	@echo "$(BLUE)Running dependency policy checks...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) run --rm sample-deny
	@echo "$(GREEN)Dependency policy check completed!$(RESET)"

# Combined command: Run both audit and deny
security: audit deny ## Run both security audit and dependency checks
	@echo "$(GREEN)All security checks completed!$(RESET)"

## Management Commands

# Docker command: docker-compose -f docker-compose.yml -f docker-compose.dev.yml build
build: ## Build all images without starting services
	@echo "$(BLUE)Building all Docker images...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) build
	@echo "$(GREEN)All images built successfully!$(RESET)"

# Docker commands: docker-compose down -v --remove-orphans (for both dev and prod)
clean: ## Remove all containers, networks, and volumes
	@echo "$(RED)Cleaning up all containers, networks, and volumes...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) down -v --remove-orphans 2>/dev/null || true
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) down -v --remove-orphans 2>/dev/null || true
	@echo "$(GREEN)Cleanup completed!$(RESET)"

# Docker command: docker system prune -af --volumes
prune: ## Clean up Docker system (unused images, containers, networks, volumes)
	@echo "$(RED)Pruning Docker system...$(RESET)"
	@echo "$(YELLOW)This will remove unused Docker resources$(RESET)"
	@docker system prune -af --volumes
	@echo "$(GREEN)Docker system pruned!$(RESET)"

# Combined command: clean + build
rebuild: clean build ## Complete rebuild (clean + build)
	@echo "$(GREEN)Complete rebuild finished!$(RESET)"

## Utility Commands

# Docker command: docker-compose logs -f
logs: ## View logs from all running services
	@echo "$(BLUE)Showing logs from all services (Ctrl+C to exit)...$(RESET)"
	@docker-compose logs -f 2>/dev/null || echo "$(RED)No services running$(RESET)"

# Docker command: docker-compose -f docker-compose.yml -f docker-compose.dev.yml exec sample-service-dev bash
shell: ## Open shell in development container
	@echo "$(BLUE)Opening shell in development container...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) exec sample-service-dev bash || \
		echo "$(RED)Development container not running. Start with 'make dev' first.$(RESET)"

# Docker command: docker-compose ps (for both dev and prod)
ps: ## Show running containers
	@echo "$(BLUE)Running containers:$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) ps 2>/dev/null || true
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) ps 2>/dev/null || true

# Alias for ps command
status: ps ## Alias for ps command

## Environment Commands

env-dev: ## Set development environment variables
	@echo "$(CYAN)Development Environment Variables:$(RESET)"
	@echo "PORT=$(PORT)"
	@echo "GRPC_PORT=$(GRPC_PORT)"

env-prod: ## Show production environment variables
	@echo "$(CYAN)Production Environment Variables:$(RESET)"
	@echo "PORT=6002 (hardcoded in docker-compose.prod.yml)"
	@echo "GRPC_PORT=6003 (hardcoded in docker-compose.prod.yml)"

## Help Command

help: ## Display this help message
	@echo "$(MAGENTA)Rust Microservice Docker Commands$(RESET)"
	@echo ""
	@echo "$(CYAN)Usage: make [command]$(RESET)"
	@echo ""
	@echo "$(YELLOW)Development Commands:$(RESET)"
	@awk '/^[a-zA-Z_-]+:.*?## .*Development.*/ { printf "  $(GREEN)%-15s$(RESET) %s\n", $$1, substr($$0, index($$0, "## ") + 3) }' $(MAKEFILE_LIST) | head -10
	@awk '/^dev.*:.*?## / { printf "  $(GREEN)%-15s$(RESET) %s\n", $$1, substr($$0, index($$0, "## ") + 3) }' $(MAKEFILE_LIST)
	@echo ""
	@echo "$(YELLOW)Production Commands:$(RESET)"
	@awk '/^prod.*:.*?## / { printf "  $(GREEN)%-15s$(RESET) %s\n", $$1, substr($$0, index($$0, "## ") + 3) }' $(MAKEFILE_LIST)
	@echo ""
	@echo "$(YELLOW)Testing & Security:$(RESET)"
	@awk '/^(test|test-unit|test-integration|test-e2e|test-rust|test-all|test-watch|audit|deny|security):.*?## / { printf "  $(GREEN)%-15s$(RESET) %s\n", $$1, substr($$0, index($$0, "## ") + 3) }' $(MAKEFILE_LIST)
	@echo ""
	@echo "$(YELLOW)Management Commands:$(RESET)"
	@awk '/^(build|clean|prune|rebuild):.*?## / { printf "  $(GREEN)%-15s$(RESET) %s\n", $$1, substr($$0, index($$0, "## ") + 3) }' $(MAKEFILE_LIST)
	@echo ""
	@echo "$(YELLOW)Utility Commands:$(RESET)"
	@awk '/^(logs|shell|ps|status|env-.*):.*?## / { printf "  $(GREEN)%-15s$(RESET) %s\n", $$1, substr($$0, index($$0, "## ") + 3) }' $(MAKEFILE_LIST)
	@echo ""
	@echo "$(CYAN)Examples:$(RESET)"
	@echo "  make dev              # Start development with default ports"
	@echo "  PORT=8080 make dev    # Start development with custom port"
	@echo "  make test-unit        # Run only unit tests"
	@echo "  make test-all         # Run all tests (Rust + E2E)"
	@echo "  make test-watch       # Run tests in watch mode"
	@echo "  make security         # Run security checks"
	@echo "  make clean            # Clean up everything"
	@echo ""
	@echo "$(YELLOW)Environment Variables:$(RESET)"
	@echo "  PORT (default: 5002)       # HTTP port for development"
	@echo "  GRPC_PORT (default: 5003)  # gRPC port for development"