import { test as setup, expect } from "@playwright/test";
import path from "node:path";
import dotenv from "dotenv";

const API_URL = "http://localhost:7223";

dotenv.config({ path: path.resolve(__dirname, "../../.env") });

const users = [
  {
    email: "e2e-user@example.com",
    password: "Password123!",
    file: path.resolve(__dirname, "../auth/user.json"),
    seeded: false,
  },
  {
    email: process.env.SEED_ADMIN_EMAIL!,
    password: process.env.SEED_ADMIN_PASSWORD!,
    file: path.resolve(__dirname, "../auth/admin.json"),
    seeded: true,
  },
];

for (const { email, password, file, seeded } of users) {
  setup(`log in as ${email}`, async ({ page, request }) => {
    if (!seeded) {
      await request.post(`${API_URL}/auth/register`, {
        data: { email, password },
      });
    }

    await page.goto("/login");
    await page.locator('input[name="email"]').fill(email);
    await page.locator('input[name="password"]').fill(password);
    await page.getByRole("button", { name: "Sign In" }).click();
    await expect(page.getByRole("button", { name: "Logout" })).toBeVisible();

    await page.context().storageState({ path: file });
  });
}
