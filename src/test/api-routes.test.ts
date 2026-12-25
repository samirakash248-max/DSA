import { describe, expect, it, vi, beforeEach } from "vitest";
import { NextRequest } from "next/server";

vi.mock("@/lib/supabase/server", () => ({
  createSupabaseServerClient: vi.fn().mockResolvedValue(null),
}));

import { GET as getHealth } from "@/app/api/health/route";
import { GET as getRoadmap } from "@/app/api/roadmap/route";
import { GET as getTopicDetail } from "@/app/api/roadmap/[slug]/route";
import { PATCH as patchTopicProgress } from "@/app/api/roadmap/[slug]/progress/route";
import { GET as getConcepts } from "@/app/api/concepts/route";
import { GET as getQuestions } from "@/app/api/questions/route";
import { PATCH as patchQuestionProgress } from "@/app/api/questions/[id]/progress/route";
import { POST as postProgressReset } from "@/app/api/progress/reset/route";
import { PATCH as patchProfile } from "@/app/api/profile/route";
import { POST as postOnboarding } from "@/app/api/onboarding/route";

describe("Next.js Server API Routes", () => {
  beforeEach(() => {
    delete process.env.NEXT_PUBLIC_SUPABASE_URL;
    delete process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
  });

  it("GET /api/health reports configuration status cleanly", async () => {
    const res = await getHealth();
    const json = await res.json();
    expect(res.status).toBe(200);
    expect(json.status).toBe("ok");
    expect(json.supabaseConfigured).toBe(false);
  });

  it("GET /api/roadmap returns all 19 topics and highlighted recommendedNextTopic", async () => {
    const res = await getRoadmap();
    const json = await res.json();
    expect(res.status).toBe(200);
    expect(json.stages).toHaveLength(19);
    expect(json.recommendedNextTopic.slug).toBe("fundamentals");
    expect(json.recommendedNext.kind).toBe("concept");
  });

  it("GET /api/roadmap/[slug] returns topic details for any topic even if prerequisites are incomplete", async () => {
    const res = await getTopicDetail(
      new NextRequest("http://localhost:3000/api/roadmap/advanced-topics"),
      { params: Promise.resolve({ slug: "advanced-topics" }) }
    );
    const json = await res.json();
    expect(res.status).toBe(200);
    expect(json.topic.slug).toBe("advanced-topics");
    expect(json.topic.subtopics).toContain("Segment trees");
    expect(json.topic.subtopics).toContain("Fenwick trees");
  });

  it("PATCH /api/roadmap/[slug]/progress validates status and returns 503 when unconfigured", async () => {
    const badReq = new NextRequest("http://localhost:3000/api/roadmap/arrays/progress", {
      method: "PATCH",
      body: JSON.stringify({ status: "invalid_status" }),
    });
    const badRes = await patchTopicProgress(badReq, {
      params: Promise.resolve({ slug: "arrays" }),
    });
    expect(badRes.status).toBe(400);

    const validReq = new NextRequest("http://localhost:3000/api/roadmap/arrays/progress", {
      method: "PATCH",
      body: JSON.stringify({ status: "completed" }),
    });
    const validRes = await patchTopicProgress(validReq, {
      params: Promise.resolve({ slug: "arrays" }),
    });
    expect(validRes.status).toBe(503);
  });

  it("GET /api/concepts filters by stage and query", async () => {
    const res = await getConcepts(
      new Request("http://localhost:3000/api/concepts?stage=fundamentals&q=Big-O")
    );
    const json = await res.json();
    expect(res.status).toBe(200);
    expect(json.concepts).toHaveLength(1);
    expect(json.concepts[0].slug).toBe("big-o-notation");
  });

  it("GET /api/questions filters by difficulty, concept, and recommended order", async () => {
    const res = await getQuestions(
      new Request("http://localhost:3000/api/questions?difficulty=hard")
    );
    const json = await res.json();
    expect(res.status).toBe(200);
    expect(json.summary.total).toBe(171);
    expect(json.questions).toHaveLength(17);
    expect(
      json.questions.every((q: { difficulty: string }) => q.difficulty === "hard")
    ).toBe(true);

    const fRes = await getQuestions(
      new Request("http://localhost:3000/api/questions?concept=two-pointers-pattern&order=foundational")
    );
    const fJson = await fRes.json();
    expect(fRes.status).toBe(200);
    expect(fJson.questions.length).toBeGreaterThanOrEqual(1);
    expect(
      fJson.questions.every(
        (q: { is_foundational: boolean; conceptSlug: string }) =>
          q.is_foundational && q.conceptSlug === "two-pointers-pattern"
      )
    ).toBe(true);
  });

  it("PATCH /api/questions/[id]/progress rejects invalid body with 400 and unconfigured with 503", async () => {
    const badReq = new NextRequest("http://localhost:3000/api/questions/q-1/progress", {
      method: "PATCH",
      body: JSON.stringify({ confidence: 99 }),
    });
    const badRes = await patchQuestionProgress(badReq, {
      params: Promise.resolve({ id: "q-1" }),
    });
    expect(badRes.status).toBe(400);

    const validReq = new NextRequest("http://localhost:3000/api/questions/q-1/progress", {
      method: "PATCH",
      body: JSON.stringify({ status: "solved", confidence: 5 }),
    });
    const unconfRes = await patchQuestionProgress(validReq, {
      params: Promise.resolve({ id: "q-1" }),
    });
    expect(unconfRes.status).toBe(503);
  });

  it("POST /api/progress/reset enforces exact RESET confirmation", async () => {
    const badReq = new NextRequest("http://localhost:3000/api/progress/reset", {
      method: "POST",
      body: JSON.stringify({ confirmation: "nope" }),
    });
    const res = await postProgressReset(badReq);
    expect(res.status).toBe(400);
  });

  it("PATCH /api/profile validates profile payload", async () => {
    const badReq = new NextRequest("http://localhost:3000/api/profile", {
      method: "PATCH",
      body: JSON.stringify({ fullName: "" }),
    });
    const res = await patchProfile(badReq);
    expect(res.status).toBe(400);
  });

  it("POST /api/onboarding validates study preferences with 400 and unconfigured with 503", async () => {
    const badReq = new NextRequest("http://localhost:3000/api/onboarding", {
      method: "POST",
      body: JSON.stringify({ experienceLevel: "beginner", dailyGoalMinutes: 2 }),
    });
    const badRes = await postOnboarding(badReq);
    expect(badRes.status).toBe(400);

    const validReq = new NextRequest("http://localhost:3000/api/onboarding", {
      method: "POST",
      body: JSON.stringify({
        experienceLevel: "interview_prep",
        dailyGoalMinutes: 60,
        preferredLanguage: "java",
      }),
    });
    const unconfRes = await postOnboarding(validReq);
    expect(unconfRes.status).toBe(503);
  });
});
