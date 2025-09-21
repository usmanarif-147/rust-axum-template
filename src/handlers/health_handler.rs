use axum::{http::StatusCode, response::Json};
use serde::{Deserialize, Serialize};
use serde_json::{json, Value};
use utoipa::ToSchema;
use uuid::Uuid;

use crate::errors::Result;

#[derive(Serialize, Deserialize, ToSchema)]
pub struct HealthResponse {
    pub status: String,
    pub service: String,
    pub version: String,
    pub request_id: String,
    pub timestamp: String,
}

/// Health check handler (Controller)
/// Similar to Laravel's HealthController
#[utoipa::path(
    get,
    path = "/api/v1/health",
    responses(
        (status = 200, description = "Service health status", body = HealthResponse)
    ),
    tag = "Health"
)]
pub async fn health_check() -> Result<(StatusCode, Json<Value>)> {
    let response = json!({
        "status": "healthy",
        "service": "sample-service",
        "version": env!("CARGO_PKG_VERSION"),
        "request_id": Uuid::new_v4(),
        "timestamp": chrono::Utc::now().to_rfc3339(),
        "hot_reload": "WORKING IN ALL DIRS!"
    });

    Ok((StatusCode::OK, Json(response)))
}