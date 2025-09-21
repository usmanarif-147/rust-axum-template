// @ts-check
const { test, expect } = require("@playwright/test");

test.describe("Health Check API", () => {
  test("should return healthy status", async ({ request }) => {
    const response = await request.get("/api/v1/health");

    expect(response.ok()).toBeTruthy();
    expect(response.status()).toBe(200);

    const data = await response.json();
    expect(data).toHaveProperty("status", "healthy");
    expect(data).toHaveProperty("service", "sample-service");
    expect(data).toHaveProperty("version");
    expect(data).toHaveProperty("request_id");
    expect(data).toHaveProperty("timestamp");

    // Validate timestamp format (ISO 8601)
    expect(data.timestamp).toMatch(/^\d{4}-\d{2}-\d{2}T\d{2}:\d{2}:\d{2}/);

    // Validate request_id is a UUID
    expect(data.request_id).toMatch(
      /^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$/i
    );
  });
});

test.describe("Swagger UI", () => {
  test("should be accessible", async ({ page }) => {
    await page.goto("/swagger-ui/");

    await expect(page).toHaveTitle(/Swagger UI/);
    await expect(page.locator(".swagger-ui")).toBeVisible();
  });

  test("should display API documentation", async ({ page }) => {
    await page.goto("/swagger-ui/");

    // Wait for the API spec to load
    await page.waitForSelector(".info .title");

    const title = await page.locator(".info .title").textContent();
    expect(title).toContain("Sample Service API");

    // Check if health endpoint is documented
    await expect(page.locator("text=/api/v1/health")).toBeVisible();
  });
});

test.describe("Error Handling", () => {
  test("should return 404 for non-existent endpoint", async ({ request }) => {
    const response = await request.get("/api/v1/nonexistent");

    expect(response.status()).toBe(404);
  });
});
