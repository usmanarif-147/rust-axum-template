use axum::{routing::get, Router};

use crate::handlers::health_handler;

/// Health check routes
/// Maps to health_handler (controller)
pub fn routes() -> Router {
    Router::new()
        .route("/health", get(health_handler::health_check))
}