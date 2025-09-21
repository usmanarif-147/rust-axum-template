use sample_service::services::HealthService;

#[tokio::test]
async fn test_health_service_check() {
    let health_service = HealthService::new();
    let result = health_service.check_health().await;

    assert!(result.is_ok());
}

#[tokio::test]
async fn test_health_service_default() {
    let health_service = HealthService::default();
    let result = health_service.check_health().await;

    assert!(result.is_ok());
}