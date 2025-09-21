# Build stage
FROM rust:1.82-slim AS builder

WORKDIR /app

# Install build dependencies
RUN apt-get update && apt-get install -y \
    pkg-config \
    libssl-dev \
    protobuf-compiler \
    && rm -rf /var/lib/apt/lists/*

# Install development tools globally (for use in Docker commands)
# Only cargo-watch is installed here due to version compatibility issues with audit/deny on Rust 1.82
RUN cargo install cargo-watch --version 8.5.2

# Copy dependency files
COPY Cargo.toml build.rs ./
COPY grpc ./grpc

# Create a dummy src/main.rs to cache dependencies
RUN mkdir src && echo "fn main() {}" > src/main.rs
RUN cargo build --release && rm -rf src

# Copy source code and tests
COPY src ./src
COPY tests ./tests

# Run unit tests
RUN cargo test --test lib

# Build the actual application
RUN touch src/main.rs && cargo build --release

# Runtime stage
FROM debian:bookworm-slim

# Install runtime dependencies
RUN apt-get update && apt-get install -y \
    ca-certificates \
    curl \
    && rm -rf /var/lib/apt/lists/*

# Create app user
RUN groupadd -r app && useradd -r -g app app

WORKDIR /app

# Copy the binary from builder stage
COPY --from=builder /app/target/release/sample-service ./

# Change ownership to app user
RUN chown -R app:app /app
USER app

# Expose ports (REST and gRPC)
EXPOSE 5002 5003

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD curl -f http://localhost:5002/api/v1/health || exit 1

# Run the application
CMD ["./sample-service"]