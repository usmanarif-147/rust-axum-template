use crate::errors::Result;

#[derive(Debug)]
pub struct HealthService;

impl HealthService {
    pub fn new() -> Self {
        Self
    }

    pub async fn check_health(&self) -> Result<()> {
        Ok(())
    }
}

impl Default for HealthService {
    fn default() -> Self {
        Self::new()
    }
}