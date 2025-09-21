use std::net::SocketAddr;
use tokio::signal;
use tonic::transport::Server;
use tonic_reflection::server::Builder as ReflectionServerBuilder;
use tracing::info;
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt};

use sample_service::{config::Config, create_app, grpc::health::create_grpc_service};

#[tokio::main]
async fn main() -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
    // Initialize tracing
    init_tracing()?;

    // Load configuration
    let config = Config::from_env()?;
    info!("Starting {} v{}", config.app.name, config.app.version);

    // Build the REST application
    let app = create_app(&config);

    // Configure server addresses
    let rest_addr = SocketAddr::from(([0, 0, 0, 0], config.server.port));
    let grpc_addr = SocketAddr::from(([0, 0, 0, 0], config.server.grpc_port));

    info!("REST server listening on {}", rest_addr);
    info!("gRPC server listening on {}", grpc_addr);

    // Create TCP listener for REST
    let listener = tokio::net::TcpListener::bind(rest_addr).await?;

    // Create gRPC service with reflection
    let grpc_service = create_grpc_service();
    let reflection_service = ReflectionServerBuilder::configure()
        .register_encoded_file_descriptor_set(include_bytes!(concat!(env!("OUT_DIR"), "/descriptor.bin")))
        .build()
        .expect("gRPC reflection should build successfully with valid proto descriptors");

    // Start both servers concurrently with graceful shutdown
    tokio::select! {
        // REST server
        rest_result = axum::serve(listener, app).with_graceful_shutdown(shutdown_signal()) => {
            rest_result?;
        }
        // gRPC server
        grpc_result = Server::builder()
            .add_service(grpc_service)
            .add_service(reflection_service)
            .serve_with_shutdown(grpc_addr, shutdown_signal()) => {
            grpc_result?;
        }
    }

    info!("Servers shutdown complete");
    Ok(())
}

fn init_tracing() -> Result<(), Box<dyn std::error::Error + Send + Sync>> {
    tracing_subscriber::registry()
        .with(
            tracing_subscriber::EnvFilter::try_from_default_env()
                .unwrap_or_else(|_| "sample_service=info,tower_http=debug,axum::rejection=trace".into()),
        )
        .with(tracing_subscriber::fmt::layer())
        .init();

    Ok(())
}

async fn shutdown_signal() {
    let ctrl_c = async {
        signal::ctrl_c()
            .await
            .expect("failed to install Ctrl+C handler");
    };

    #[cfg(unix)]
    let terminate = async {
        signal::unix::signal(signal::unix::SignalKind::terminate())
            .expect("failed to install signal handler")
            .recv()
            .await;
    };

    #[cfg(not(unix))]
    let terminate = std::future::pending::<()>();

    tokio::select! {
        _ = ctrl_c => {
            info!("Received Ctrl+C, shutting down gracefully...");
        },
        _ = terminate => {
            info!("Received terminate signal, shutting down gracefully...");
        },
    }
}