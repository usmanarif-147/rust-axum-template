use crate::errors::Result;
use serde::{Deserialize, Serialize};

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct Config {
    pub app: AppConfig,
    pub server: ServerConfig,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct AppConfig {
    pub name: String,
    pub version: String,
    pub environment: String,
}

#[derive(Debug, Clone, Serialize, Deserialize)]
pub struct ServerConfig {
    pub port: u16,
    pub grpc_port: u16,
    pub host: String,
}

impl Config {
    pub fn from_env() -> Result<Self> {
        dotenvy::dotenv().ok();

        let config = Config {
            app: AppConfig {
                name: std::env::var("APP_NAME")
                    .unwrap_or_else(|_| "sample-service".to_string()),
                version: std::env::var("APP_VERSION")
                    .unwrap_or_else(|_| env!("CARGO_PKG_VERSION").to_string()),
                environment: std::env::var("ENVIRONMENT")
                    .unwrap_or_else(|_| "development".to_string()),
            },
            server: ServerConfig {
                port: std::env::var("PORT")
                    .unwrap_or_else(|_| "5002".to_string())
                    .parse()
                    .unwrap_or(5002),
                grpc_port: std::env::var("GRPC_PORT")
                    .unwrap_or_else(|_| "5003".to_string())
                    .parse()
                    .unwrap_or(5003),
                host: std::env::var("HOST")
                    .unwrap_or_else(|_| "0.0.0.0".to_string()),
            },
        };

        Ok(config)
    }
}