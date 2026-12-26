import { expect, it, vi } from "vitest";

const header = vi.hoisted(() => ({ value: null as string | null }));
vi.mock("next/headers", () => ({ headers: async () => ({ get: () => header.value }) }));
vi.mock("@/lib/supabase-admin", () => ({ supabaseAdmin: {} }));

import { getClientIp } from "@/lib/rate-limit";

it("uses the address the proxy added, not the ones a visitor sent", async () => {
  header.value = "1.2.3.4, 203.0.113.9";
  expect(await getClientIp()).toBe("203.0.113.9");
  header.value = null;
  expect(await getClientIp()).toBe("unknown");
});
