import fs from "node:fs";
import path from "node:path";
import { NextRequest } from "next/server";
import { afterEach, describe, expect, it, vi } from "vitest";
import { POST as postSignOut } from "@/app/api/auth/signout/route";
import { getAiTutorConfig } from "@/lib/ai/config";
import { jsonError } from "@/lib/api/responses";
import { sanitizeRedirectPath } from "@/lib/security/redirects";
import { ServiceError } from "@/lib/services/dsa-service";
import { isCrossSiteApiMutation } from "@/lib/supabase/proxy";

vi.mock("@/lib/supabase/server", () => ({
  createSupabaseServerClient: vi.fn().mockResolvedValue(null),
}));

describe("Security hardening checks", () => {
  const originalEnv = { ...process.env };

  afterEach(() => {
    process.env = { ...originalEnv };
    vi.restoreAllMocks();
  });

  it("sanitizeRedirectPath allows safe internal routes and blocks open-redirect bypasses", () => {
    expect(sanitizeRedirectPath("/dashboard")).toBe("/dashboard");
    expect(sanitizeRedirectPath("/questions?difficulty=medium")).toBe(
      "/questions?difficulty=medium"
    );
    expect(sanitizeRedirectPath("/concepts/two-pointers-pattern#code")).toBe(
      "/concepts/two-pointers-pattern#code"
    );

    expect(sanitizeRedirectPath("//evil.com")).toBe("/dashboard");
    expect(sanitizeRedirectPath("/\\evil.com")).toBe("/dashboard");
    expect(sanitizeRedirectPath("/%5cevil.com")).toBe("/dashboard");
    expect(sanitizeRedirectPath("/%2f%2fevil.com")).toBe("/dashboard");
    expect(sanitizeRedirectPath("https://evil.com")).toBe("/dashboard");
    expect(sanitizeRedirectPath("javascript:alert(1)")).toBe("/dashboard");
    expect(sanitizeRedirectPath("/dashboard\r\nSet-Cookie: a=b")).toBe(
      "/dashboard"
    );
    expect(sanitizeRedirectPath("")).toBe("/dashboard");
  });

  it("isCrossSiteApiMutation blocks cross-site mutations while allowing same-origin and GET requests", () => {
    const crossFetchSite = new NextRequest("http://localhost:3000/api/profile", {
      method: "PATCH",
      headers: { "sec-fetch-site": "cross-site" },
    });
    expect(isCrossSiteApiMutation(crossFetchSite)).toBe(true);

    const mismatchedOrigin = new NextRequest(
      "http://localhost:3000/api/progress/reset",
      {
        method: "POST",
        headers: {
          host: "localhost:3000",
          origin: "https://attacker.example",
        },
      }
    );
    expect(isCrossSiteApiMutation(mismatchedOrigin)).toBe(true);

    const sameOrigin = new NextRequest("http://localhost:3000/api/profile", {
      method: "PATCH",
      headers: {
        host: "localhost:3000",
        origin: "http://localhost:3000",
        "sec-fetch-site": "same-origin",
      },
    });
    expect(isCrossSiteApiMutation(sameOrigin)).toBe(false);

    const getReq = new NextRequest("http://localhost:3000/api/questions", {
      method: "GET",
      headers: { "sec-fetch-site": "cross-site" },
    });
    expect(isCrossSiteApiMutation(getReq)).toBe(false);

    const noHeadersApiReq = new NextRequest("http://localhost:3000/api/onboarding", {
      method: "POST",
    });
    expect(isCrossSiteApiMutation(noHeadersApiReq)).toBe(false);
  });

  it("jsonError redacts raw internal and DATABASE_ERROR messages on 500 responses", async () => {
    vi.spyOn(console, "error").mockImplementation(() => {});

    const dbRes = jsonError(
      new ServiceError("DATABASE_ERROR", "relation public.secret_tbl failed", 500),
      "Unable to save progress."
    );
    expect(dbRes.status).toBe(500);
    const dbJson = await dbRes.json();
    expect(dbJson.error).toBe("Unable to save progress.");
    expect(JSON.stringify(dbJson)).not.toContain("secret_tbl");

    const errRes = jsonError(
      new Error("ECONNREFUSED postgres://internal:5432"),
      "Unexpected server error."
    );
    expect(errRes.status).toBe(500);
    const errJson = await errRes.json();
    expect(errJson.error).toBe("Unexpected server error.");
    expect(JSON.stringify(errJson)).not.toContain("postgres://");

    const conflictRes = jsonError(
      new ServiceError("VALIDATION_ERROR", "Username already taken.", 409),
      "Fallback"
    );
    expect(conflictRes.status).toBe(409);
    expect((await conflictRes.json()).error).toBe("Username already taken.");
  });

  it("getAiTutorConfig rejects insecure HTTP OPENAI_BASE_URL in production", () => {
    vi.stubEnv("NODE_ENV", "production");
    process.env.OPENAI_API_KEY = "sk-test-server-key";
    process.env.OPENAI_BASE_URL = "http://insecure.example/v1";
    expect(getAiTutorConfig().baseUrl).toBeNull();

    process.env.OPENAI_BASE_URL = "https://api.openai.com/v1";
    expect(getAiTutorConfig().baseUrl).toBe("https://api.openai.com/v1");
  });

  it("POST /api/auth/signout returns Clear-Site-Data header", async () => {
    const res = await postSignOut();
    expect(res.status).toBe(200);
    expect(res.headers.get("Clear-Site-Data")).toBe(
      '"cookies", "storage", "cache"'
    );
  });

  it("includes SQL security hardening migration for INSERT/UPDATE role protection and search_path", () => {
    const sql = fs.readFileSync(
      path.resolve(
        process.cwd(),
        "supabase/migrations/20261219000011_security_hardening.sql"
      ),
      "utf8"
    );
    expect(sql).toContain("before insert or update on public.profiles");
    expect(sql).toContain("set search_path = public");
    expect(sql).toContain("role = 'learner'");
    expect(sql).toContain("revoke all on function public.is_admin() from public, anon");
  });
});
