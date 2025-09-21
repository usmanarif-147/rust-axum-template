use axum::Router;

pub mod api;
pub mod health;
pub mod users;

/// Create all application routes
/// This is the main route aggregator, similar to Laravel's RouteServiceProvider
pub fn create_routes() -> Router {
    Router::new()
        .nest("/api/v1", api::routes())
        .merge(health::routes())
}