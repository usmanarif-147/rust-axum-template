use axum::{routing::{get, post, put, delete}, Router};

use crate::handlers::user_handler;

/// User resource routes
/// RESTful routes similar to Laravel resource routes
pub fn routes() -> Router {
    Router::new()
        .route("/users", get(user_handler::index))
        .route("/users", post(user_handler::store))
        .route("/users/:id", get(user_handler::show))
        .route("/users/:id", put(user_handler::update))
        .route("/users/:id", delete(user_handler::destroy))
}