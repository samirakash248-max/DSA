import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { NextRequest } from "next/server";
import {
  SEED_CONCEPTS,
  SEED_QUESTIONS,
  SEED_STAGES,
} from "@/data/curriculum-data";

type Row = Record<string, unknown>;

interface SimUser {
  id: string;
  email: string;
  created_at: string;
  user_metadata: { full_name: string };
}

class InMemorySupabaseState {
  currentUser: SimUser | null = null;
  tables: Record<string, Row[]> = {};
  private idSeq = 1;

  constructor() {
    this.resetDatabase();
  }

  resetDatabase() {
    const stageIdMap = new Map<string, string>();
    const stages: Row[] = SEED_STAGES.map((s) => {
      const id = `db-stage-${s.slug}`;
      stageIdMap.set(s.slug, id);
      return {
        id,
        slug: s.slug,
        title: s.title,
        subtitle: s.subtitle,
        description: s.description,
        phase: s.phase,
        subtopics: s.subtopics,
        order_index: s.orderIndex,
        estimated_hours: s.estimatedHours,
        difficulty_band: s.difficultyBand,
        prerequisite_stage_id: s.prerequisiteSlugs[0]
          ? stageIdMap.get(s.prerequisiteSlugs[0]) ?? null
          : null,
        prerequisite_slugs: s.prerequisiteSlugs,
        created_at: "2026-01-01T00:00:00Z",
      };
    });

    const conceptIdMap = new Map<string, string>();
    const concepts: Row[] = SEED_CONCEPTS.map((c) => {
      const id = `db-concept-${c.slug}`;
      conceptIdMap.set(c.slug, id);
      return {
        id,
        stage_id: stageIdMap.get(c.stageSlug)!,
        slug: c.slug,
        title: c.title,
        category: c.category,
        summary: c.summary,
        intuition: c.intuition,
        overview: c.overview,
        why_useful: c.whyUseful,
        worked_example: c.workedExample,
        when_to_use: c.whenToUse,
        diagram_type: c.diagramType,
        walkthrough_steps: c.walkthroughSteps,
        key_takeaways: c.keyTakeaways,
        common_pitfalls: c.commonPitfalls,
        code_snippets: c.codeSnippets,
        time_complexity: c.timeComplexity,
        space_complexity: c.spaceComplexity,
        order_index: c.orderIndex,
        read_time_minutes: c.readTimeMinutes,
        created_at: "2026-01-01T00:00:00Z",
      };
    });

    const questions: Row[] = SEED_QUESTIONS.map((q) => ({
      id: `db-question-${q.slug}`,
      stage_id: stageIdMap.get(q.stageSlug)!,
      concept_id: conceptIdMap.get(q.conceptSlug) ?? null,
      slug: q.slug,
      leetcode_number: q.leetcodeNumber,
      title: q.title,
      difficulty: q.difficulty,
      leetcode_url: q.leetcodeUrl,
      pattern_name: q.patternName,
      additional_patterns: q.additionalPatterns,
      is_foundational: q.isFoundational,
      order_index: q.orderIndex,
      estimated_minutes: q.estimatedMinutes,
      why_recommended: q.whyRecommended,
      beginner_hint: q.beginnerHint,
      expected_time_complexity: q.expectedTimeComplexity,
      expected_space_complexity: q.expectedSpaceComplexity,
      tags: q.tags,
      created_at: "2026-01-01T00:00:00Z",
    }));

    this.tables = {
      roadmap_stages: stages,
      concepts,
      questions,
      profiles: [],
      user_topic_progress: [],
      user_concept_progress: [],
      user_question_progress: [],
      user_bookmarks: [],
      user_notes: [],
      study_activity_logs: [],
    };
  }

  nextId(prefix: string): string {
    return `${prefix}-${this.idSeq++}`;
  }

  private enforceReadRls(table: string, rows: Row[]): { rows: Row[]; error?: string } {
    const sharedTables = new Set([
      "roadmap_stages",
      "concepts",
      "questions",
      "question_concepts",
    ]);
    if (sharedTables.has(table)) {
      if (!this.currentUser) {
        return { rows: [] };
      }
      return { rows };
    }
    if (!this.currentUser) {
      return { rows: [] };
    }
    if (table === "profiles") {
      return { rows: rows.filter((r) => r.id === this.currentUser!.id) };
    }
    return { rows: rows.filter((r) => r.user_id === this.currentUser!.id) };
  }

  createClient() {
    return {
      auth: {
        getUser: async () => ({
          data: { user: this.currentUser },
          error: null,
        }),
        signOut: async () => {
          this.currentUser = null;
          return { error: null };
        },
      },
      rpc: async (fnName: string, params: Row) => {
        if (!this.currentUser) {
          return {
            data: null,
            error: { code: "28000", message: "Authentication required." },
          };
        }
        const userId = this.currentUser.id;
        const now = new Date().toISOString();
        const today = now.slice(0, 10);

        if (fnName === "save_concept_progress") {
          const concept = this.tables.concepts.find((c) => c.slug === params.p_slug);
          if (!concept) {
            return {
              data: null,
              error: { code: "P0002", message: "Concept not found." },
            };
          }
          const progressStore = this.tables.user_concept_progress;
          const existingIdx = progressStore.findIndex(
            (r) => r.user_id === userId && r.concept_id === concept.id
          );
          const existing = existingIdx >= 0 ? progressStore[existingIdx] : null;
          const nextStatus = (params.p_status ?? existing?.status ?? "not_started") as string;
          const nextNotes = (params.p_notes ?? existing?.notes ?? "") as string;
          const nextBookmarked = Boolean(params.p_bookmarked ?? existing?.bookmarked ?? false);
          const saved: Row = {
            id: existing?.id ?? this.nextId("user_concept_progress"),
            user_id: userId,
            concept_id: concept.id,
            status: nextStatus,
            notes: nextNotes,
            bookmarked: nextBookmarked,
            completed_at:
              nextStatus === "completed" ? (existing?.completed_at ?? now) : null,
            updated_at: now,
          };
          if (existingIdx >= 0) progressStore[existingIdx] = saved;
          else progressStore.push(saved);

          if (params.p_bookmarked !== null && params.p_bookmarked !== undefined) {
            const bmStore = this.tables.user_bookmarks;
            const bmIdx = bmStore.findIndex(
              (r) => r.user_id === userId && r.concept_id === concept.id
            );
            if (nextBookmarked && bmIdx < 0) {
              bmStore.push({
                id: this.nextId("user_bookmarks"),
                user_id: userId,
                concept_id: concept.id,
                question_id: null,
                created_at: now,
              });
            } else if (!nextBookmarked && bmIdx >= 0) {
              bmStore.splice(bmIdx, 1);
            }
          }

          if (params.p_notes !== null && params.p_notes !== undefined) {
            const noteStore = this.tables.user_notes;
            const noteIdx = noteStore.findIndex(
              (r) => r.user_id === userId && r.concept_id === concept.id
            );
            if (nextNotes.trim().length > 0) {
              if (noteIdx >= 0) {
                noteStore[noteIdx] = { ...noteStore[noteIdx], content: nextNotes, updated_at: now };
              } else {
                noteStore.push({
                  id: this.nextId("user_notes"),
                  user_id: userId,
                  concept_id: concept.id,
                  question_id: null,
                  content: nextNotes,
                  created_at: now,
                  updated_at: now,
                });
              }
            } else if (noteIdx >= 0) {
              noteStore.splice(noteIdx, 1);
            }
          }

          if (
            params.p_status !== null &&
            params.p_status !== undefined &&
            params.p_status !== "not_started" &&
            (!existing || params.p_status !== existing.status)
          ) {
            this.tables.study_activity_logs.push({
              id: this.nextId("study_activity_logs"),
              user_id: userId,
              activity_date: today,
              activity_type:
                params.p_status === "completed" ? "concept_completed" : "concept_started",
              entity_id: concept.id,
              entity_title: concept.title,
              minutes_spent:
                params.p_status === "completed" ? concept.read_time_minutes : 2,
              created_at: now,
            });
          }

          return { data: { ...saved }, error: null };
        }

        if (fnName === "save_question_progress") {
          const question = this.tables.questions.find(
            (q) => q.id === params.p_question_id
          );
          if (!question) {
            return {
              data: null,
              error: { code: "P0002", message: "Question not found." },
            };
          }
          const progressStore = this.tables.user_question_progress;
          const existingIdx = progressStore.findIndex(
            (r) => r.user_id === userId && r.question_id === question.id
          );
          const existing = existingIdx >= 0 ? progressStore[existingIdx] : null;
          const prevStatus = (existing?.status ?? "todo") as string;
          const nextStatus = (params.p_status ?? prevStatus) as string;
          const statusChanged =
            params.p_status !== null &&
            params.p_status !== undefined &&
            params.p_status !== prevStatus;
          const bumpAttempt =
            Boolean(params.p_increment_attempt) ||
            (statusChanged && nextStatus !== "todo");
          const deltaMinutes = Number(params.p_time_spent_minutes ?? 0);
          const nextAttempts = Number(existing?.attempts_count ?? 0) + (bumpAttempt ? 1 : 0);
          const nextMinutes =
            params.p_time_spent_minutes !== null && params.p_time_spent_minutes !== undefined
              ? Number(existing?.time_spent_minutes ?? 0) + deltaMinutes
              : Number(existing?.time_spent_minutes ?? 0);
          const nextNotes = (params.p_notes ?? existing?.notes ?? "") as string;
          const nextBookmarked = Boolean(params.p_bookmarked ?? existing?.bookmarked ?? false);
          const saved: Row = {
            id: existing?.id ?? this.nextId("user_question_progress"),
            user_id: userId,
            question_id: question.id,
            status: nextStatus,
            confidence: params.p_has_confidence
              ? (params.p_confidence ?? null)
              : (existing?.confidence ?? null),
            attempts_count: nextAttempts,
            time_spent_minutes: nextMinutes,
            solution_language: params.p_has_solution_language
              ? (params.p_solution_language ?? null)
              : (existing?.solution_language ?? null),
            notes: nextNotes,
            bookmarked: nextBookmarked,
            last_practiced_at:
              nextStatus !== "todo" || deltaMinutes > 0 || bumpAttempt
                ? now
                : (existing?.last_practiced_at ?? null),
            solved_at:
              nextStatus === "solved"
                ? (existing?.solved_at ?? now)
                : nextStatus === "todo"
                  ? null
                  : (existing?.solved_at ?? null),
            updated_at: now,
          };
          if (existingIdx >= 0) progressStore[existingIdx] = saved;
          else progressStore.push(saved);

          if (params.p_bookmarked !== null && params.p_bookmarked !== undefined) {
            const bmStore = this.tables.user_bookmarks;
            const bmIdx = bmStore.findIndex(
              (r) => r.user_id === userId && r.question_id === question.id
            );
            if (nextBookmarked && bmIdx < 0) {
              bmStore.push({
                id: this.nextId("user_bookmarks"),
                user_id: userId,
                concept_id: null,
                question_id: question.id,
                created_at: now,
              });
            } else if (!nextBookmarked && bmIdx >= 0) {
              bmStore.splice(bmIdx, 1);
            }
          }

          if (params.p_notes !== null && params.p_notes !== undefined) {
            const noteStore = this.tables.user_notes;
            const noteIdx = noteStore.findIndex(
              (r) => r.user_id === userId && r.question_id === question.id
            );
            if (nextNotes.trim().length > 0) {
              if (noteIdx >= 0) {
                noteStore[noteIdx] = { ...noteStore[noteIdx], content: nextNotes, updated_at: now };
              } else {
                noteStore.push({
                  id: this.nextId("user_notes"),
                  user_id: userId,
                  concept_id: null,
                  question_id: question.id,
                  content: nextNotes,
                  created_at: now,
                  updated_at: now,
                });
              }
            } else if (noteIdx >= 0) {
              noteStore.splice(noteIdx, 1);
            }
          }

          if (
            (statusChanged && nextStatus !== "todo") ||
            deltaMinutes > 0 ||
            Boolean(params.p_increment_attempt)
          ) {
            this.tables.study_activity_logs.push({
              id: this.nextId("study_activity_logs"),
              user_id: userId,
              activity_date: today,
              activity_type:
                nextStatus === "solved"
                  ? "question_solved"
                  : nextStatus === "review"
                    ? "question_review"
                    : "question_attempted",
              entity_id: question.id,
              entity_title: `#${question.leetcode_number} ${question.title}`,
              minutes_spent:
                deltaMinutes > 0
                  ? deltaMinutes
                  : nextStatus === "solved"
                    ? question.estimated_minutes
                    : 5,
              created_at: now,
            });
          }

          return { data: { ...saved }, error: null };
        }

        return { data: null, error: { message: `Unknown RPC ${fnName}` } };
      },
      from: (table: string) => {
        const filters: Array<[string, unknown]> = [];
        const orders: Array<{ col: string; asc: boolean }> = [];
        let limitN: number | null = null;
        let op: "select" | "insert" | "update" | "upsert" | "delete" = "select";
        let payload: Row | null = null;
        let onConflictCols: string[] = [];
        let countMode = false;

        const execute = async (mode: "all" | "maybeSingle" | "single") => {
          const store = this.tables[table];
          if (!store) {
            return { data: null, count: 0, error: { message: `Unknown table ${table}` } };
          }

          if (op === "insert" && payload) {
            if (!this.currentUser) {
              return { data: null, error: { message: "RLS denied insert" } };
            }
            if (table !== "profiles" && payload.user_id !== this.currentUser.id) {
              return { data: null, error: { message: "RLS owner mismatch" } };
            }
            const now = new Date().toISOString();
            const inserted: Row =
              table === "profiles"
                ? {
                    username: null,
                    experience_level: "beginner",
                    preferred_language: "java",
                    daily_goal_minutes: 30,
                    weekly_question_target: 5,
                    theme_preference: "system",
                    current_streak: 0,
                    longest_streak: 0,
                    last_study_date: null,
                    role: "learner",
                    onboarding_completed: false,
                    created_at: now,
                    updated_at: now,
                    ...payload,
                  }
                : {
                    id: this.nextId(table),
                    created_at: now,
                    updated_at: now,
                    ...payload,
                  };
            store.push(inserted);
            return mode === "all"
              ? { data: [inserted], error: null }
              : { data: inserted, error: null };
          }

          if (op === "upsert" && payload) {
            if (!this.currentUser || payload.user_id !== this.currentUser.id) {
              return { data: null, error: { message: "RLS denied upsert" } };
            }
            const matchIdx = store.findIndex((r) =>
              onConflictCols.every((c) => r[c] === payload![c])
            );
            const now = new Date().toISOString();
            if (matchIdx >= 0) {
              const merged = { ...store[matchIdx], ...payload, updated_at: now };
              store[matchIdx] = merged;
              return { data: mode === "all" ? [merged] : merged, error: null };
            }
            const created = {
              id: this.nextId(table),
              created_at: now,
              updated_at: now,
              ...payload,
            };
            store.push(created);
            return { data: mode === "all" ? [created] : created, error: null };
          }

          if (op === "update" && payload) {
            if (!this.currentUser) {
              return { data: null, error: { message: "RLS denied update" } };
            }
            const ownerCol = table === "profiles" ? "id" : "user_id";
            const matched: Row[] = [];
            for (let i = 0; i < store.length; i++) {
              const row = store[i];
              if (row[ownerCol] !== this.currentUser.id) continue;
              if (!filters.every(([k, v]) => row[k] === v)) continue;
              if (table === "profiles" && payload.role && payload.role !== row.role) {
                return {
                  data: null,
                  error: {
                    message: "Profile role can only be updated by database administrators.",
                  },
                };
              }
              const updated = {
                ...row,
                ...payload,
                updated_at: new Date().toISOString(),
              };
              store[i] = updated;
              matched.push(updated);
            }
            if (mode === "single") {
              return matched[0]
                ? { data: matched[0], error: null }
                : { data: null, error: { message: "Row not found" } };
            }
            return { data: matched, error: null };
          }

          if (op === "delete") {
            if (!this.currentUser) {
              return { data: null, error: { message: "RLS denied delete" } };
            }
            for (let i = store.length - 1; i >= 0; i--) {
              const row = store[i];
              if (
                row.user_id === this.currentUser.id &&
                filters.every(([k, v]) => row[k] === v)
              ) {
                store.splice(i, 1);
              }
            }
            return { data: null, error: null };
          }

          const { rows: visible } = this.enforceReadRls(table, store);
          let out = visible.filter((r) => filters.every(([k, v]) => r[k] === v));
          for (const ord of [...orders].reverse()) {
            out = [...out].sort((a, b) => {
              const av = a[ord.col];
              const bv = b[ord.col];
              if (typeof av === "number" && typeof bv === "number") {
                return ord.asc ? av - bv : bv - av;
              }
              const as = String(av ?? "");
              const bs = String(bv ?? "");
              return ord.asc ? as.localeCompare(bs) : bs.localeCompare(as);
            });
          }
          if (limitN !== null) {
            out = out.slice(0, limitN);
          }

          if (countMode) {
            return { data: out, count: out.length, error: null };
          }
          if (mode === "maybeSingle") {
            return { data: out[0] ?? null, error: null };
          }
          if (mode === "single") {
            return out[0]
              ? { data: out[0], error: null }
              : { data: null, error: { message: "Row not found" } };
          }
          return { data: out, error: null };
        };

        const builder = {
          select: (_cols?: string, opts?: { count?: string; head?: boolean }) => {
            if (opts?.count === "exact") countMode = true;
            return builder;
          },
          insert: (row: Row) => {
            op = "insert";
            payload = row;
            return builder;
          },
          update: (row: Row) => {
            op = "update";
            payload = row;
            return builder;
          },
          upsert: (row: Row, opts?: { onConflict?: string }) => {
            op = "upsert";
            payload = row;
            onConflictCols = (opts?.onConflict ?? "")
              .split(",")
              .map((s) => s.trim())
              .filter(Boolean);
            return builder;
          },
          delete: () => {
            op = "delete";
            return builder;
          },
          eq: (col: string, val: unknown) => {
            filters.push([col, val]);
            return builder;
          },
          order: (col: string, opts?: { ascending?: boolean }) => {
            orders.push({ col, asc: opts?.ascending ?? true });
            return builder;
          },
          limit: (n: number) => {
            limitN = n;
            return builder;
          },
          maybeSingle: () => execute("maybeSingle"),
          single: () => execute("single"),
          then: (
            onFulfilled?: (val: unknown) => unknown,
            onRejected?: (err: unknown) => unknown
          ) => execute("all").then(onFulfilled, onRejected),
        };

        return builder;
      },
    };
  }
}

const sim = new InMemorySupabaseState();

vi.mock("@/lib/supabase/server", () => ({
  createSupabaseServerClient: vi.fn(async () => sim.createClient()),
}));

import { POST as postOnboarding } from "@/app/api/onboarding/route";
import { GET as getRoadmap } from "@/app/api/roadmap/route";
import { PATCH as patchConceptProgress } from "@/app/api/concepts/[slug]/progress/route";
import { GET as getQuestions } from "@/app/api/questions/route";
import { PATCH as patchQuestionProgress } from "@/app/api/questions/[id]/progress/route";
import { GET as getProgress } from "@/app/api/progress/route";
import { GET as getProfile, PATCH as patchProfile } from "@/app/api/profile/route";
import { POST as postSignout } from "@/app/api/auth/signout/route";
import { GET as getHealth } from "@/app/api/health/route";

const USER_A: SimUser = {
  id: "user-alpha-111",
  email: "alpha@example.com",
  created_at: "2026-12-19T08:00:00Z",
  user_metadata: { full_name: "Alice Learner" },
};

const USER_B: SimUser = {
  id: "user-beta-222",
  email: "beta@example.com",
  created_at: "2026-12-19T09:00:00Z",
  user_metadata: { full_name: "Bob Student" },
};

describe("End-to-End 12-Step User Journey & Cross-User Data Isolation", () => {
  const prevUrl = process.env.NEXT_PUBLIC_SUPABASE_URL;
  const prevAnon = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;

  beforeEach(() => {
    sim.resetDatabase();
    sim.currentUser = null;
    process.env.NEXT_PUBLIC_SUPABASE_URL = "https://mock-dsa.supabase.co";
    process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY = "mock-public-anon-key";
  });

  afterEach(() => {
    if (prevUrl === undefined) delete process.env.NEXT_PUBLIC_SUPABASE_URL;
    else process.env.NEXT_PUBLIC_SUPABASE_URL = prevUrl;
    if (prevAnon === undefined) delete process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY;
    else process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY = prevAnon;
  });

  it("persists the full 12-step user learning journey and isolates User A from User B", async () => {
    // 0. Health probe when unauthenticated returns seeded: null (RLS aware)
    const anonHealth = await (await getHealth()).json();
    expect(anonHealth.seeded).toBeNull();

    // 1. Account created -> User A signs in cleanly for the first time
    sim.currentUser = USER_A;

    const authedHealth = await (await getHealth()).json();
    expect(authedHealth.seeded).toBe(true);
    expect(authedHealth.stageCount).toBe(19);

    // 2. Complete onboarding preferences
    const onboardRes = await postOnboarding(
      new NextRequest("http://localhost:3000/api/onboarding", {
        method: "POST",
        body: JSON.stringify({
          experienceLevel: "beginner",
          dailyGoalMinutes: 45,
          preferredLanguage: "java",
        }),
      })
    );
    expect(onboardRes.status).toBe(200);
    const onboardJson = await onboardRes.json();
    expect(onboardJson.profile.onboarding_completed).toBe(true);
    expect(onboardJson.profile.daily_goal_minutes).toBe(45);
    expect(onboardJson.profile.role).toBe("learner");

    // 3. Open Dashboard / Roadmap -> sees zero progress & beginner recommendation
    const dash1 = await (await getRoadmap()).json();
    expect(dash1.authenticated).toBe(true);
    expect(dash1.recommendedNextTopic.slug).toBe("fundamentals");
    expect(dash1.analytics.completedConcepts).toBe(0);
    expect(dash1.analytics.solvedQuestions).toBe(0);

    // 4-5. Read a concept (two-pointers-pattern) and Mark as understood + bookmark + note
    const patchConceptRes = await patchConceptProgress(
      new NextRequest("http://localhost:3000/api/concepts/two-pointers-pattern/progress", {
        method: "PATCH",
        body: JSON.stringify({
          status: "completed",
          bookmarked: true,
          notes: "Move inward from sorted boundaries",
        }),
      }),
      { params: Promise.resolve({ slug: "two-pointers-pattern" }) }
    );
    expect(patchConceptRes.status).toBe(200);

    // 6-7. View Recommended Questions -> foundational questions for understood concept are unlocked
    const qRes = await getQuestions(new Request("http://localhost:3000/api/questions"));
    const qJson = await qRes.json();
    expect(qRes.status).toBe(200);
    const topEntry = qJson.questions.find(
      (q: { conceptSlug: string }) => q.conceptSlug === "two-pointers-pattern"
    );
    expect(topEntry.recommendation.bucket).toBe("understood_foundational");
    expect(topEntry.leetcode_url).toMatch(
      /^https:\/\/leetcode\.com\/problems\/[a-z0-9-]+\/$/
    );

    // 8. Mark that LeetCode question completed
    const solvedQuestionId = topEntry.id as string;
    const patchQRes = await patchQuestionProgress(
      new NextRequest(`http://localhost:3000/api/questions/${solvedQuestionId}/progress`, {
        method: "PATCH",
        body: JSON.stringify({
          status: "solved",
          confidence: 5,
          timeSpentMinutes: 18,
          bookmarked: true,
          notes: "Clean O(n) pass",
        }),
      }),
      { params: Promise.resolve({ id: solvedQuestionId }) }
    );
    expect(patchQRes.status).toBe(200);

    // 9-10. Refresh ("re-fetch server state") -> confirm progress, bookmarks, notes & streak saved
    const afterRefresh = await (await getProgress()).json();
    expect(afterRefresh.analytics.completedConcepts).toBe(1);
    expect(afterRefresh.analytics.solvedQuestions).toBe(1);
    expect(afterRefresh.analytics.currentStreak).toBeGreaterThanOrEqual(1);
    expect(sim.tables.user_bookmarks).toHaveLength(2);
    expect(sim.tables.user_notes).toHaveLength(2);

    // 11. Log out -> unauthenticated session rejects protected progress APIs with 401
    const signoutRes = await postSignout();
    expect(signoutRes.status).toBe(200);
    expect(sim.currentUser).toBeNull();

    const anonProgressRes = await getProgress();
    expect(anonProgressRes.status).toBe(401);

    // 12. Log back in as User A -> exact same progress, notes & bookmarks are restored
    sim.currentUser = USER_A;
    const restoredProgress = await (await getProgress()).json();
    expect(restoredProgress.analytics.completedConcepts).toBe(1);
    expect(restoredProgress.analytics.solvedQuestions).toBe(1);
    const restoredQuestion = restoredProgress.stages
      .flatMap((s: { questions: Array<{ id: string; progress: { status: string; notes: string; bookmarked: boolean } }> }) => s.questions)
      .find((q: { id: string }) => q.id === solvedQuestionId);
    expect(restoredQuestion.progress.status).toBe("solved");
    expect(restoredQuestion.progress.bookmarked).toBe(true);
    expect(restoredQuestion.progress.notes).toBe("Clean O(n) pass");

    // CROSS-USER ISOLATION: Log in as User B
    sim.currentUser = USER_B;
    const userBProgress = await (await getProgress()).json();
    const userBProfile = await (await getProfile()).json();
    expect(userBProgress.analytics.completedConcepts).toBe(0);
    expect(userBProgress.analytics.solvedQuestions).toBe(0);
    expect(userBProgress.analytics.recentActivities).toHaveLength(0);
    expect(userBProfile.profile.onboarding_completed).toBe(false);
    expect(userBProfile.profile.id).toBe(USER_B.id);

    // Attempting to update profile with forged role / userId ignores forged fields & stays learner on User B
    const forgedPatch = await patchProfile(
      new NextRequest("http://localhost:3000/api/profile", {
        method: "PATCH",
        body: JSON.stringify({
          id: USER_A.id,
          role: "admin",
          fullName: "Bob Student",
          experienceLevel: "intermediate",
          preferredLanguage: "typescript",
          dailyGoalMinutes: 30,
          weeklyQuestionTarget: 5,
          themePreference: "dark",
        }),
      })
    );
    expect(forgedPatch.status).toBe(200);
    const forgedJson = await forgedPatch.json();
    expect(forgedJson.profile.id).toBe(USER_B.id);
    expect(forgedJson.profile.role).toBe("learner");

    // Verify User A's progress remained completely untouched
    sim.currentUser = USER_A;
    const verifyUserA = await (await getProgress()).json();
    expect(verifyUserA.analytics.completedConcepts).toBe(1);
    expect(verifyUserA.analytics.solvedQuestions).toBe(1);
    expect(verifyUserA.profile.experience_level).toBe("beginner");
  });
});
