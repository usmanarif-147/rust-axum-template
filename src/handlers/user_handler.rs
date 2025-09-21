use axum::{
    extract::{Path, Query},
    http::StatusCode,
    response::Json,
};
use serde::Deserialize;
use utoipa::IntoParams;

use crate::errors::Result;
use crate::models::user::{CreateUserRequest, UpdateUserRequest, UserResponse};
use crate::services::user_service::UserService;

#[derive(Debug, Deserialize, IntoParams, utoipa::ToSchema)]
pub struct PaginationQuery {
    pub page: Option<u32>,
    pub per_page: Option<u32>,
}

/// User controller (Handler layer)
/// Similar to Laravel's UserController

/// Get all users with optional pagination
#[utoipa::path(
    get,
    path = "/api/v1/users",
    params(PaginationQuery),
    responses(
        (status = 200, description = "List of users", body = [UserResponse])
    ),
    tag = "Users"
)]
pub async fn index(Query(params): Query<PaginationQuery>) -> Result<Json<Vec<UserResponse>>> {
    // In a real app, you'd use params for pagination
    let _page = params.page.unwrap_or(1);
    let _per_page = params.per_page.unwrap_or(15);

    let users = UserService::get_all().await?;
    let user_responses: Vec<UserResponse> = users.into_iter().map(UserResponse::from).collect();

    Ok(Json(user_responses))
}

/// Get a single user by ID
#[utoipa::path(
    get,
    path = "/api/v1/users/{id}",
    params(
        ("id" = u32, Path, description = "User ID")
    ),
    responses(
        (status = 200, description = "User found", body = UserResponse),
        (status = 404, description = "User not found")
    ),
    tag = "Users"
)]
pub async fn show(Path(id): Path<u32>) -> Result<Json<UserResponse>> {
    let user = UserService::find_by_id(id).await?;
    Ok(Json(UserResponse::from(user)))
}

/// Create a new user
#[utoipa::path(
    post,
    path = "/api/v1/users",
    request_body = CreateUserRequest,
    responses(
        (status = 201, description = "User created", body = UserResponse),
        (status = 400, description = "Invalid input")
    ),
    tag = "Users"
)]
pub async fn store(Json(payload): Json<CreateUserRequest>) -> Result<(StatusCode, Json<UserResponse>)> {
    let user = UserService::create(payload).await?;
    Ok((StatusCode::CREATED, Json(UserResponse::from(user))))
}

/// Update an existing user
#[utoipa::path(
    put,
    path = "/api/v1/users/{id}",
    params(
        ("id" = u32, Path, description = "User ID")
    ),
    request_body = UpdateUserRequest,
    responses(
        (status = 200, description = "User updated", body = UserResponse),
        (status = 404, description = "User not found")
    ),
    tag = "Users"
)]
pub async fn update(
    Path(id): Path<u32>,
    Json(payload): Json<UpdateUserRequest>,
) -> Result<Json<UserResponse>> {
    let user = UserService::update(id, payload).await?;
    Ok(Json(UserResponse::from(user)))
}

/// Delete a user
#[utoipa::path(
    delete,
    path = "/api/v1/users/{id}",
    params(
        ("id" = u32, Path, description = "User ID")
    ),
    responses(
        (status = 204, description = "User deleted"),
        (status = 404, description = "User not found")
    ),
    tag = "Users"
)]
pub async fn destroy(Path(id): Path<u32>) -> Result<StatusCode> {
    UserService::delete(id).await?;
    Ok(StatusCode::NO_CONTENT)
}