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

.PHONY: help dev dev-build dev-logs dev-down prod prod-build prod-logs prod-down test audit deny security build clean prune rebuild logs shell ps status

# Default target
.DEFAULT_GOAL := help

## Development Commands

dev: ## Start development environment with hot reload
	@echo "$(GREEN)Starting development environment...$(RESET)"
	@echo "$(CYAN)Ports: HTTP=$(PORT), gRPC=$(GRPC_PORT)$(RESET)"
	@PORT=$(PORT) GRPC_PORT=$(GRPC_PORT) docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) up -d
	@echo "$(GREEN)Development environment started successfully!$(RESET)"
	@echo "$(YELLOW)Use 'make dev-logs' to view logs$(RESET)"

dev-build: ## Build and start development environment (force rebuild)
	@echo "$(GREEN)Building and starting development environment...$(RESET)"
	@PORT=$(PORT) GRPC_PORT=$(GRPC_PORT) docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) up -d --build
	@echo "$(GREEN)Development environment built and started!$(RESET)"

dev-logs: ## View development environment logs
	@echo "$(BLUE)Showing development logs (Ctrl+C to exit)...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) logs -f

dev-down: ## Stop development environment
	@echo "$(YELLOW)Stopping development environment...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) down
	@echo "$(GREEN)Development environment stopped.$(RESET)"

## Production Commands

prod: ## Start production environment
	@echo "$(GREEN)Starting production environment...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) up -d
	@echo "$(GREEN)Production environment started successfully!$(RESET)"
	@echo "$(YELLOW)Use 'make prod-logs' to view logs$(RESET)"

prod-build: ## Build and start production environment (force rebuild)
	@echo "$(GREEN)Building and starting production environment...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) up -d --build
	@echo "$(GREEN)Production environment built and started!$(RESET)"

prod-logs: ## View production environment logs
	@echo "$(BLUE)Showing production logs (Ctrl+C to exit)...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) logs -f

prod-down: ## Stop production environment
	@echo "$(YELLOW)Stopping production environment...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) down
	@echo "$(GREEN)Production environment stopped.$(RESET)"

## Testing & Security Commands

test: ## Run all tests in Docker
	@echo "$(BLUE)Running tests...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) run --rm sample-tests
	@echo "$(GREEN)Tests completed!$(RESET)"

audit: ## Run security audit
	@echo "$(BLUE)Running security audit...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) run --rm sample-audit
	@echo "$(GREEN)Security audit completed!$(RESET)"

deny: ## Run dependency policy checks
	@echo "$(BLUE)Running dependency policy checks...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) run --rm sample-deny
	@echo "$(GREEN)Dependency policy check completed!$(RESET)"

security: audit deny ## Run both security audit and dependency checks
	@echo "$(GREEN)All security checks completed!$(RESET)"

## Management Commands

build: ## Build all images without starting services
	@echo "$(BLUE)Building all Docker images...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) build
	@echo "$(GREEN)All images built successfully!$(RESET)"

clean: ## Remove all containers, networks, and volumes
	@echo "$(RED)Cleaning up all containers, networks, and volumes...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) down -v --remove-orphans 2>/dev/null || true
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) down -v --remove-orphans 2>/dev/null || true
	@echo "$(GREEN)Cleanup completed!$(RESET)"

prune: ## Clean up Docker system (unused images, containers, networks, volumes)
	@echo "$(RED)Pruning Docker system...$(RESET)"
	@echo "$(YELLOW)This will remove unused Docker resources$(RESET)"
	@docker system prune -af --volumes
	@echo "$(GREEN)Docker system pruned!$(RESET)"

rebuild: clean build ## Complete rebuild (clean + build)
	@echo "$(GREEN)Complete rebuild finished!$(RESET)"

## Utility Commands

logs: ## View logs from all running services
	@echo "$(BLUE)Showing logs from all services (Ctrl+C to exit)...$(RESET)"
	@docker-compose logs -f 2>/dev/null || echo "$(RED)No services running$(RESET)"

shell: ## Open shell in development container
	@echo "$(BLUE)Opening shell in development container...$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) exec sample-service-dev bash || \
		echo "$(RED)Development container not running. Start with 'make dev' first.$(RESET)"

ps: ## Show running containers
	@echo "$(BLUE)Running containers:$(RESET)"
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_DEV) ps 2>/dev/null || true
	@docker-compose -f $(COMPOSE_FILE_BASE) -f $(COMPOSE_FILE_PROD) ps 2>/dev/null || true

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
	@awk '/^(test|audit|deny|security):.*?## / { printf "  $(GREEN)%-15s$(RESET) %s\n", $$1, substr($$0, index($$0, "## ") + 3) }' $(MAKEFILE_LIST)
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
	@echo "  make test             # Run tests"
	@echo "  make security         # Run security checks"
	@echo "  make clean            # Clean up everything"
	@echo ""
	@echo "$(YELLOW)Environment Variables:$(RESET)"
	@echo "  PORT (default: 5002)       # HTTP port for development"
	@echo "  GRPC_PORT (default: 5003)  # gRPC port for development"