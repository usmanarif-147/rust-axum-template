use sample_service::{config::Config, create_app};
use std::sync::Once;
use tracing_subscriber::{layer::SubscriberExt, util::SubscriberInitExt};

static INIT: Once = Once::new();

pub fn init_test_tracing() {
    INIT.call_once(|| {
        tracing_subscriber::registry()
            .with(tracing_subscriber::EnvFilter::new("sample_service=debug"))
            .with(tracing_subscriber::fmt::layer().with_test_writer())
            .init();
    });
}

pub fn test_config() -> Config {
    Config {
        app: sample_service::config::AppConfig {
            name: "sample-service".to_string(),
            version: "0.1.0".to_string(),
            environment: "test".to_string(),
        },
        server: sample_service::config::ServerConfig {
            port: 0,
            grpc_port: 0,
            host: "127.0.0.1".to_string(),
        },
    }
}

pub fn test_app() -> axum::Router {
    let config = test_config();
    create_app(&config)
}