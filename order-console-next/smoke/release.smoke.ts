import { expect, test } from "@playwright/test";

test.use({ serviceWorkers: "block" });

test("데모 사용자로 들어가 목록을 보고, 상세를 연다", async ({ page }) => {
  const token = process.env.DEPLOY_SLOT_TOKEN;
  const apiUrl = process.env.SMOKE_API_URL?.replace(/\/$/, "");
  if (token && apiUrl) {
    await page.route(`${apiUrl}/**`, async (route) => {
      const req = route.request();
      if (req.method() === "OPTIONS") return route.continue();
      await route.continue({
        headers: { ...req.headers(), "x-deploy-slot-token": token },
      });
    });
  }

  const res = await page.goto("/login", { waitUntil: "domcontentloaded" });
  if (token) expect(res?.headers()["x-deploy-slot"]).toBe("preview");

  const demoButton = page.getByRole("button", { name: "일반 사용자로" });
  await expect(demoButton).toBeVisible({ timeout: 20_000 });
  await demoButton.click();
  await expect(page).toHaveURL(/\/shop$/, { timeout: 20_000 });
  const first = page.getByRole("region", { name: "상품 목록" }).getByRole("link").first();
  await expect(first).toBeVisible({ timeout: 20_000 });
  const name = (await first.textContent())!;

  await page.goto((await first.getAttribute("href"))!, { waitUntil: "domcontentloaded" });
  await expect(page.getByTestId("product-detail")).toBeVisible({ timeout: 20_000 });
  await expect(page.getByRole("heading", { name, exact: true })).toBeVisible({ timeout: 20_000 });
});
