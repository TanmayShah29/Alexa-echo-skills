import { describe, expect, it } from "vitest";
import { getHealth } from "./health";

describe("getHealth", () => {
  it("reports ok with the Vercel deployment id", () => {
    const h = getHealth({ VERCEL_DEPLOYMENT_ID: "dpl_123" }, new Date("2026-12-05T00:00:00Z"));
    expect(h).toEqual({ status: "ok", service: "alexa-web", deployment: "dpl_123", time: "2026-12-05T00:00:00.000Z" });
  });

  it("falls back to 'local' outside Vercel", () => {
    expect(getHealth({}).deployment).toBe("local");
  });
});
