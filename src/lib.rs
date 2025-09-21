pub mod config;
pub mod errors;
pub mod grpc;
pub mod handlers;
pub mod middleware;
pub mod models;
pub mod routes;
pub mod services;

use axum::Router;
use config::Config;
use utoipa::OpenApi;
use utoipa_swagger_ui::SwaggerUi;

#[derive(OpenApi)]
#[openapi(
    paths(
        crate::handlers::health_handler::health_check,
        crate::handlers::user_handler::index,
        crate::handlers::user_handler::show,
        crate::handlers::user_handler::store,
        crate::handlers::user_handler::update,
        crate::handlers::user_handler::destroy
    ),
    components(schemas(
        crate::handlers::health_handler::HealthResponse,
        crate::models::user::User,
        crate::models::user::CreateUserRequest,
        crate::models::user::UpdateUserRequest,
        crate::models::user::UserResponse,
        crate::handlers::user_handler::PaginationQuery
    )),
    tags(
        (name = "Health", description = "Health check endpoints"),
        (name = "Users", description = "User management endpoints")
    ),
    info(
        title = "Sample Service API",
        version = "0.1.0",
        description = "A production-grade microservice boilerplate for Sample functionality"
    )
)]
struct ApiDoc;

/// Create the main application with routes
/// Similar to Laravel's app/Http/Kernel.php
pub fn create_app(_config: &Config) -> Router {
    Router::new()
        .merge(SwaggerUi::new("/swagger-ui").url("/api-docs/openapi.json", ApiDoc::openapi()))
        .merge(routes::create_routes())
}