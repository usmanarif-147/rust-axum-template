use axum::Router;

/// API routes (version 1)
/// Similar to Laravel's routes/api.php
pub fn routes() -> Router {
    Router::new()
        .merge(super::health::routes())
        .merge(super::users::routes())
}