import { describe, expect, it } from "vitest";
import { authConfig } from "@/auth.config";

type Args = Parameters<typeof authConfig.callbacks.authorized>[0];

const check = (path: string, signedIn: boolean) =>
  authConfig.callbacks.authorized({
    auth: signedIn ? { user: { id: "admin-id" }, expires: "2099-01-01" } : null,
    request: { nextUrl: new URL(path, "https://shop.test") },
  } as unknown as Args);

describe("admin route check in the proxy", () => {
  it("opens the login page to a browser whose session a password change ended", () => {
    expect(check("/admin/login", true)).toBe(true);
  });

  it("keeps the dashboard closed without a session", () => {
    expect(check("/admin/dashboard", false)).toBe(false);
    expect(check("/admin/dashboard/orders", true)).toBe(true);
  });
});
