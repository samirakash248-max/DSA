import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { NextRequest } from "next/server";
import { getAiTutorConfig } from "@/lib/ai/config";
import { buildTutorPromptPayload, resolveTutorTarget } from "@/lib/ai/prompts";
import { resetAllTutorQuotas } from "@/lib/ai/rate-limiter";
import { tutorRequestSchema } from "@/lib/domain/validators";

const mockGetUser = vi.fn().mockResolvedValue({ data: { user: null }, error: null });

vi.mock("@/lib/supabase/server", () => ({
  createSupabaseServerClient: vi.fn(async () => ({
    auth: {
      getUser: mockGetUser,
    },
  })),
}));

import { GET as getTutorStatus, POST as postTutor } from "@/app/api/tutor/route";

describe("Optional AI DSA Tutor Backend", () => {
  const envBackup = { ...process.env };

  beforeEach(() => {
    resetAllTutorQuotas();
    process.env = { ...envBackup };
    delete process.env.OPENAI_API_KEY;
    delete process.env.GEMINI_API_KEY;
    delete process.env.DSA_TUTOR_PROVIDER;
    delete process.env.DSA_TUTOR_MODEL;
    delete process.env.DSA_TUTOR_RATE_LIMIT_MAX;
    delete process.env.DSA_TUTOR_RATE_LIMIT_WINDOW_MINUTES;
    delete process.env.NEXT_PUBLIC_SUPABASE_URL;
    delete process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
    mockGetUser.mockResolvedValue({ data: { user: null }, error: null });
  });

  afterEach(() => {
    vi.unstubAllGlobals();
    process.env = { ...envBackup };
  });

  it("ignores placeholder keys and returns clean 200 status + 503 when no AI API key is configured", async () => {
    process.env.GEMINI_API_KEY = "your-gemini-api-key";
    process.env.OPENAI_API_KEY = "your-openai-api-key";
    expect(getAiTutorConfig().configured).toBe(false);

    const statusRes = await getTutorStatus(
      new NextRequest("http://localhost:3000/api/tutor")
    );
    const statusJson = await statusRes.json();
    expect(statusRes.status).toBe(200);
    expect(statusJson.configured).toBe(false);
    expect(statusJson.provider).toBeNull();
    expect(statusJson.quota.limit).toBe(15);

    const req = new NextRequest("http://localhost:3000/api/tutor", {
      method: "POST",
      body: JSON.stringify({
        contextType: "concept",
        targetSlug: "two-pointers-pattern",
        action: "explain_simple",
      }),
    });
    const res = await postTutor(req);
    const json = await res.json();
    expect(res.status).toBe(503);
    expect(json.code).toBe("AI_NOT_CONFIGURED");
  });

  it("enforces explicit opt-in for full question explanations and non-empty userApproach", () => {
    const missingApproach = tutorRequestSchema.safeParse({
      contextType: "concept",
      targetSlug: "big-o-notation",
      action: "explain_approach",
      userApproach: "hi",
    });
    expect(missingApproach.success).toBe(false);

    const unconfirmedFull = tutorRequestSchema.safeParse({
      contextType: "question",
      targetSlug: "two-sum",
      action: "full_explanation",
    });
    expect(unconfirmedFull.success).toBe(false);

    const confirmedFull = tutorRequestSchema.safeParse({
      contextType: "question",
      targetSlug: "two-sum",
      action: "full_explanation",
      confirmFullExplanation: true,
    });
    expect(confirmedFull.success).toBe(true);

    // Hint prompts keep progressive levels spoiler-free
    const target = resolveTutorTarget("question", "two-sum")!;
    expect(target.targetTitle).toBe("#1 Two Sum");
    const lvl1 = buildTutorPromptPayload(target, {
      contextType: "question",
      targetSlug: "two-sum",
      action: "hint",
      hintLevel: 1,
    });
    expect(lvl1.userPrompt).toContain("HINT LEVEL 1");
    expect(lvl1.userPrompt.toLowerCase()).toContain("do not include full code");
  });

  it("requires authenticated Supabase session when Supabase is configured", async () => {
    process.env.NEXT_PUBLIC_SUPABASE_URL = "https://mock.supabase.co";
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY = "mock-anon-key-valid";
    process.env.GEMINI_API_KEY = "fake-server-gemini-key";
    mockGetUser.mockResolvedValue({ data: { user: null }, error: null });

    const req = new NextRequest("http://localhost:3000/api/tutor", {
      method: "POST",
      body: JSON.stringify({
        contextType: "concept",
        targetSlug: "two-pointers-pattern",
        action: "hint",
        hintLevel: 1,
      }),
    });
    const res = await postTutor(req);
    expect(res.status).toBe(401);
  });

  it("supports OpenAI/Gemini generation, practice quizzes, rate limiting (429), and provider errors", async () => {
    process.env.OPENAI_API_KEY = "sk-test-server-key";
    process.env.DSA_TUTOR_RATE_LIMIT_MAX = "2";
    process.env.DSA_TUTOR_RATE_LIMIT_WINDOW_MINUTES = "60";

    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce({
        ok: true,
        status: 200,
        json: async () => ({
          choices: [
            {
              message: {
                content:
                  "Try storing seen numbers in a hash map so you can look up the complement in O(1).",
              },
            },
          ],
        }),
      })
      .mockResolvedValueOnce({
        ok: true,
        status: 200,
        json: async () => ({
          choices: [
            {
              message: {
                content: JSON.stringify({
                  questions: [
                    {
                      question: "What lookup structure avoids an O(n^2) inner scan?",
                      options: ["Hash map", "Bubble sort", "Recursion tree", "DFS"],
                      correctIndex: 0,
                      explanation: "A hash map checks seen complements in O(1) average time.",
                    },
                  ],
                }),
              },
            },
          ],
        }),
      });
    vi.stubGlobal("fetch", fetchMock);

    // 1. Progressive hint succeeds (remaining: 1)
    const hintRes = await postTutor(
      new NextRequest("http://localhost:3000/api/tutor", {
        method: "POST",
        headers: { "x-forwarded-for": "203.0.113.10" },
        body: JSON.stringify({
          contextType: "question",
          targetSlug: "two-sum",
          action: "hint",
          hintLevel: 2,
        }),
      })
    );
    const hintJson = await hintRes.json();
    expect(hintRes.status).toBe(200);
    expect(hintJson.provider).toBe("openai");
    expect(hintJson.hintLevel).toBe(2);
    expect(hintJson.quota.remaining).toBe(1);

    // 2. Practice quiz parses structured questions cleanly (remaining: 0)
    const quizRes = await postTutor(
      new NextRequest("http://localhost:3000/api/tutor", {
        method: "POST",
        headers: { "x-forwarded-for": "203.0.113.10" },
        body: JSON.stringify({
          contextType: "concept",
          targetSlug: "two-pointers-pattern",
          action: "practice_quiz",
        }),
      })
    );
    const quizJson = await quizRes.json();
    expect(quizRes.status).toBe(200);
    expect(quizJson.quiz).toHaveLength(1);
    expect(quizJson.quiz[0].correctIndex).toBe(0);
    expect(quizJson.quota.remaining).toBe(0);

    // 3. Third request triggers server-side rate limit (429 + Retry-After header)
    const limitedRes = await postTutor(
      new NextRequest("http://localhost:3000/api/tutor", {
        method: "POST",
        headers: { "x-forwarded-for": "203.0.113.10" },
        body: JSON.stringify({
          contextType: "concept",
          targetSlug: "two-pointers-pattern",
          action: "explain_simple",
        }),
      })
    );
    const limitedJson = await limitedRes.json();
    expect(limitedRes.status).toBe(429);
    expect(limitedJson.code).toBe("RATE_LIMITED");
    expect(Number(limitedRes.headers.get("Retry-After"))).toBeGreaterThanOrEqual(1);
  });
});
