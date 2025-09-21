use tonic::{Request, Response, Status};
use tracing::info;

use crate::services::health_service::HealthService;

pub mod health_service {
    tonic::include_proto!("health_service");
}

use health_service::{
    health_service_server::{HealthService as HealthServiceTrait, HealthServiceServer},
    HealthCheckRequest, HealthCheckResponse,
};

#[derive(Debug, Default)]
pub struct GrpcHealthService {
    health_service: HealthService,
}

impl GrpcHealthService {
    pub fn new() -> Self {
        Self {
            health_service: HealthService::new(),
        }
    }
}

#[tonic::async_trait]
impl HealthServiceTrait for GrpcHealthService {
    async fn check_health(
        &self,
        request: Request<HealthCheckRequest>,
    ) -> Result<Response<HealthCheckResponse>, Status> {
        let _req = request.into_inner();

        info!("gRPC health check requested");

        match self.health_service.check_health().await {
            Ok(_) => {
                let response = HealthCheckResponse {
                    status: "healthy".to_string(),
                    service: "sample-service".to_string(),
                    version: env!("CARGO_PKG_VERSION").to_string(),
                    timestamp: chrono::Utc::now().to_rfc3339(),
                };

                Ok(Response::new(response))
            }
            Err(e) => {
                tracing::error!("Health check failed: {}", e);
                Err(Status::internal("Health check failed"))
            }
        }
    }
}

pub fn create_grpc_service() -> HealthServiceServer<GrpcHealthService> {
    HealthServiceServer::new(GrpcHealthService::new())
}