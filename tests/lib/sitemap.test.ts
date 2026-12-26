import { expect, it, vi } from "vitest";

const products = vi.hoisted(() => vi.fn());
vi.mock("@/lib/supabase", () => ({
  supabase: { from: () => ({ select: () => ({ eq: products }) }) },
}));
import sitemap from "@/app/sitemap";

it("lists the products", async () => {
  products.mockResolvedValue({ data: [{ slug: "athena-black", updatedAt: null }], error: null });
  const urls = (await sitemap()).map((entry) => entry.url);
  expect(urls.some((url) => url.endsWith("/product/athena-black"))).toBe(true);
});

it("fails instead of publishing a sitemap without products", async () => {
  products.mockResolvedValue({ data: null, error: { message: "timeout" } });
  await expect(sitemap()).rejects.toThrow("timeout");
});
