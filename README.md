# Sample Call Service

A production-ready, fully dockerized **Rust Axum microservice starter template** - like `composer create-project laravel/laravel` but for Rust! This template provides a solid foundation with REST API, gRPC services, comprehensive testing, and CI/CD pipeline - ready to be customized for specific business requirements.

**Perfect for Laravel developers transitioning to Rust!** 🚀

## 🚀 Quick Start (Laravel Developer Friendly!)

Think of this as `composer create-project laravel/laravel my-app` but for Rust microservices!

### Prerequisites

- Docker & Docker Compose (like Laravel Sail)
- (Optional) Rust 1.82+ for local development

### Running the Service (Like Laravel Artisan Serve)

1. **Start the service (Development with Auto-reload):**

   ```bash
   # Development mode with auto-reload (like Laravel's php artisan serve --watch)
   docker compose up -d sample-service-dev

   # OR production mode
   docker compose up -d sample-service
   ```

2. **Verify it's running:**

   ```bash
   curl http://localhost:5002/api/v1/health
   ```

3. **Access Swagger UI:**
   Open http://localhost:5002/swagger-ui in your browser

4. **Test gRPC (optional):**
   ```bash
   # Using grpcurl (install first: go install github.com/fullstorydev/grpcurl/cmd/grpcurl@latest)
   grpcurl -plaintext localhost:5001 list
   grpcurl -plaintext localhost:5001 health_service.HealthService/CheckHealth
   ```

## 📁 Project Structure

```
sample-service/
├── src/                        # Source code
│   ├── main.rs                # Application entry point
│   ├── lib.rs                 # Library root with app builder
│   ├── api/                   # Route definitions
│   │   ├── mod.rs
│   │   └── health.rs          # Health check routes
│   ├── handlers/              # Request handlers
│   │   ├── mod.rs
│   │   └── health.rs          # Health check handler
│   ├── services/              # Business logic layer
│   │   └── mod.rs
│   ├── models/                # Data structures & schemas
│   │   └── mod.rs
│   ├── config/                # Configuration management
│   │   └── mod.rs
│   ├── errors/                # Error handling
│   │   └── mod.rs
│   └── grpc/                  # gRPC service implementations
│       ├── mod.rs
│       └── health.rs
├── grpc/                      # Protocol buffer definitions
│   └── health_service.proto
├── migrations/                # Database migration files
│   └── .gitkeep              # Git tracking placeholder
├── tests/                     # All test types
│   ├── lib.rs                # Test utilities
│   ├── unit/                 # Unit tests
│   │   └── mod.rs
│   ├── integration/          # Integration tests
│   │   └── mod.rs
│   └── e2e/                  # End-to-end tests
│       ├── package.json
│       ├── playwright.config.js
│       └── tests/
│           └── health.spec.js
├── scripts/                   # Utility scripts
│   ├── run-e2e-tests.sh
│   ├── wait-for-service.sh
│   └── cleanup-e2e.sh
├── doc/                      # Documentation
│   └── BESTPRAC.md
├── build.rs                  # Build script for gRPC proto generation
├── Cargo.toml               # Rust dependencies and metadata
├── Dockerfile                # Multi-stage Docker build
├── docker-compose.yml        # Service orchestration
├── .dockerignore            # Docker build exclusions
├── .env                     # Local environment variables
├── .env.example             # Environment template
├── .gitignore               # Git exclusions
├── .gitlab-ci.yml           # CI/CD pipeline
└── README.md                # This file
```

## 🔧 Configuration

The service is configured via environment variables. Copy `.env.example` to `.env` and modify as needed:

```bash
cp .env.example .env
```

### Available Configuration

| Variable      | Default                                | Description                                  |
| ------------- | -------------------------------------- | -------------------------------------------- |
| `APP_NAME`    | `sample-service`                       | Application name                             |
| `APP_VERSION` | `0.1.0`                                | Application version                          |
| `ENVIRONMENT` | `development`                          | Environment (development/staging/production) |
| `PORT`        | `5000`                                 | REST API port                                |
| `GRPC_PORT`   | `5001`                                 | gRPC service port                            |
| `HOST`        | `0.0.0.0`                              | Bind address                                 |
| `RUST_LOG`    | `sample_service=info,tower_http=debug` | Logging level                                |

## 📦 Dependencies (Laravel Comparison)

This project uses carefully selected Rust crates that provide equivalent functionality to Laravel's core features:

### Core Web Framework (Laravel Routes Equivalent)

- **axum** (0.7.5) - Modern web framework for routes & request handling (Laravel routes equivalent)
- **tokio** (1.37.0) - Async runtime - like PHP-FPM/Nginx worker processes
- **tower** (0.4.13) - Service building blocks for middleware (Laravel middleware equivalent)
- **tower-http** (0.5.2) - HTTP utilities like static file serving

### JSON & API Documentation (Laravel JSON/Docs Equivalent)

- **serde** (1.0.197) - Serialization framework - converts structs to/from JSON (like Laravel's $model->toJson())
- **serde_json** (1.0.115) - JSON support - like Laravel's response()->json()
- **utoipa** (4.2.3) - Compile-time OpenAPI spec generation (Laravel API docs equivalent)
- **utoipa-swagger-ui** (6.0.0) - Swagger UI integration

### gRPC Services

- **tonic** (0.12) - gRPC implementation for Rust
- **tonic-reflection** (0.12) - gRPC reflection support
- **prost** (0.13) - Protocol Buffer implementation
- **tonic-build** (0.12) - Build-time gRPC code generation

### Configuration (Laravel Config Equivalent)

- **dotenvy** (0.15.7) - Load environment variables from .env file (Laravel config equivalent)

### Logging (Laravel Logging Equivalent)

- **tracing** (0.1.40) - Application-level tracing and logging (Laravel Log:: equivalent)
- **tracing-subscriber** (0.3.18) - Tracing output handling with filtering

### Error Handling & Utilities (Laravel Exceptions Equivalent)

- **thiserror** (1.0.58) - Custom error types with automatic implementations (Laravel exceptions equivalent)
- **uuid** (1.8.0) - UUID generation for unique IDs
- **chrono** (0.4.35) - Date/time handling with serialization

### Development Tools (Laravel Artisan Equivalent)

- **cargo-watch** - Auto-reload app when code changes (like Laravel's `php artisan serve --watch`)
- **cargo-audit** - Security vulnerability scanner for dependencies
- **cargo-deny** - License and dependency policy enforcement for teams
- **tokio-test** (0.4.4) - Testing utilities for async code
- **tokio-stream** (0.1.15) - Stream utilities for testing

## 🧪 Testing

This boilerplate includes comprehensive testing at multiple levels:

### Unit Tests (Like Laravel's PHPUnit)

```bash
# In Docker (like Laravel Sail)
docker compose run --rm sample-tests

# Locally (requires Rust - like php artisan test)
cargo test --test lib

# Development with auto-reload (like Laravel's --watch)
docker compose up -d sample-service-dev

# Security audit (like Laravel security:check)
docker compose run --rm sample-audit
```

### Integration Tests

```bash
cargo test --test integration
```

### End-to-End Tests

```bash
# Automated script
./scripts/run-e2e-tests.sh

# Manual
docker compose up -d sample-service
cd tests/e2e && npm install && npm test
./scripts/cleanup-e2e.sh
```

## 🔌 API Endpoints

### REST API (Port 5000)

| Method | Endpoint         | Description              |
| ------ | ---------------- | ------------------------ |
| `GET`  | `/api/v1/health` | Health check             |
| `GET`  | `/swagger-ui`    | Swagger UI documentation |

### gRPC API (Port 5001)

| Service         | Method        | Description       |
| --------------- | ------------- | ----------------- |
| `HealthService` | `CheckHealth` | gRPC health check |

**Reflection is enabled** - you can discover services using tools like `grpcurl`:

```bash
grpcurl -plaintext localhost:5001 list
```

## 🏗️ Development

### Local Development (with Rust)

1. **Install dependencies:**

   ```bash
   # Install Rust if not already installed
   curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh

   # Install protobuf compiler
   # On Ubuntu/Debian: sudo apt-get install protobuf-compiler
   # On macOS: brew install protobuf
   ```

2. **Run locally:**

   ```bash
   cargo run
   ```

3. **Run tests:**

   ```bash
   cargo test
   ```

4. **Format and lint:**
   ```bash
   cargo fmt
   cargo clippy
   ```

### Docker Development

For Windows users or containerized development:

1. **Build and run:**

   ```bash
   docker compose up --build
   ```

2. **Run tests:**

   ```bash
   docker compose run sample-tests
   ```

3. **View logs:**
   ```bash
   docker compose logs -f sample-service
   ```

## 🚦 CI/CD Pipeline

The service includes a comprehensive GitLab CI/CD pipeline with the following stages:

### Pipeline Stages

1. **build**: Compiles Rust application in release mode using Rust 1.82
2. **test**: Parallel execution of multiple test jobs:
   - **test:unit** - Unit tests with coverage reporting
   - **test:integration** - Integration tests
   - **test:lint** - Code formatting (rustfmt) and linting (clippy)
   - **test:docker** - Docker build verification and container testing
3. **e2e**: End-to-end testing with Playwright in containerized environment
4. **package**: Docker image build and registry push

### Pipeline Features

- **Rust 1.82** - Latest stable Rust toolchain
- **Caching** - Cargo dependencies and build artifacts cached per job
- **Coverage Reporting** - Automated test coverage collection
- **Parallel Testing** - Multiple test jobs run simultaneously
- **Artifact Management** - Binary and test results preserved
- **Container Testing** - Full Docker build and runtime validation

### Pipeline Triggers

- **All branches**: Build, test, and e2e stages
- **main/develop/tags**: Additional packaging and registry push

## 📊 Monitoring & Observability

### Health Checks

- **Docker**: Built-in healthcheck hitting `/api/v1/health`
- **Kubernetes**: Use `/api/v1/health` for liveness/readiness probes

### Logging

- **Structured logging** with tracing and correlation IDs
- **JSON output** in production
- **Configurable levels** via `RUST_LOG` environment variable

### Metrics

Ready for integration with:

- Prometheus (add metrics middleware)
- OpenTelemetry (add tracing exporter)
- Custom monitoring solutions

## 🔒 Security

- **Non-root user** in Docker container
- **Minimal base image** (Debian Bookworm Slim)
- **No secrets in logs** or error messages
- **Environment-based configuration** (no hardcoded values)

## 🔧 Customization

### Adding New Endpoints

1. **Create handler** in `src/handlers/`
2. **Add route** in `src/api/`
3. **Update OpenAPI docs** in handler with `#[utoipa::path]`
4. **Register** in `src/lib.rs` OpenAPI schema

### Adding Business Logic

1. **Create service** in `src/services/`
2. **Add models** in `src/models/`
3. **Wire up** in handlers

### Adding gRPC Services

1. **Define proto** in `grpc/`
2. **Implement service** in `src/grpc/`
3. **Register** in `src/grpc/mod.rs` and `src/main.rs`

## 📚 Best Practices

See [BESTPRAC.md](doc/BESTPRAC.md) for detailed best practices and guidelines.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Ensure all tests pass
6. Submit a pull request

## 📄 License

This project is available as open source. Please check with your organization regarding licensing requirements.

## 🆘 Support

For issues and questions:

1. Check existing issues
2. Create a new issue with detailed description
3. Include logs and reproduction steps
