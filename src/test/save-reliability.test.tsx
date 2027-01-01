import { afterEach, beforeEach, describe, expect, it, vi } from "vitest";
import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { ConceptDetailView } from "@/components/concepts/ConceptDetailView";
import { OnboardingView } from "@/components/onboarding/OnboardingView";
import { QuestionPracticeDialog } from "@/components/questions/QuestionPracticeDialog";
import { QuestionsView } from "@/components/questions/QuestionsView";
import { SettingsView } from "@/components/settings/SettingsView";
import { SEED_CONCEPTS, SEED_QUESTIONS, SEED_STAGES } from "@/data/curriculum-data";
import {
  computeDashboardGuidance,
  computeProgressAnalytics,
  computeRecommendedNextAction,
  computeRecommendedNextTopic,
  computeRecommendedQuestions,
  computeRoadmapPersonalization,
  mergeRoadmapData,
} from "@/lib/domain/progress";
import type { RoadmapPayload } from "@/lib/services/dsa-service";
import type { ProfileRow } from "@/types/database";

type Row = Record<string, unknown>;
type DbOp = "select" | "update";

interface RpcCallRecord {
  fn: string;
  params: Row;
}

interface RpcFault {
  code?: string;
  message: string;
}

class RpcMockSupabase {
  tables: Record<string, Row[]> = {};
  rpcCalls: RpcCallRecord[] = [];
  rpcFault: RpcFault | null = null;
  tableFault: { table: string; op: DbOp; message: string } | null = null;
  userId = "user-save-test";
  private seq = 1;

  constructor() {
    this.reset();
  }

  reset() {
    this.rpcCalls = [];
    this.rpcFault = null;
    this.tableFault = null;
    this.seq = 1;
    const stageId = "st-fundamentals";
    const conceptId = "co-big-o-notation";
    this.tables = {
      profiles: [
        {
          id: this.userId,
          full_name: "Ada Lovelace",
          username: "ada",
          role: "learner",
          experience_level: "beginner",
          preferred_language: "java",
          daily_goal_minutes: 45,
          weekly_question_target: 5,
          theme_preference: "light",
          onboarding_completed: true,
          current_streak: 0,
          longest_streak: 0,
          last_study_date: null,
          created_at: "2026-01-01T00:00:00Z",
          updated_at: "2026-01-01T00:00:00Z",
        },
      ],
      roadmap_stages: [
        {
          id: stageId,
          slug: "fundamentals",
          title: "Fundamentals",
          order_index: 1,
        },
      ],
      concepts: [
        {
          id: conceptId,
          stage_id: stageId,
          slug: "big-o-notation",
          title: "Big-O Time & Space Complexity",
          read_time_minutes: 5,
        },
      ],
      questions: [
        {
          id: "00000000-0000-4000-8000-000000000217",
          stage_id: stageId,
          concept_id: conceptId,
          slug: "contains-duplicate",
          leetcode_number: 217,
          title: "Contains Duplicate",
          estimated_minutes: 15,
        },
      ],
      user_concept_progress: [],
      user_question_progress: [],
      user_bookmarks: [],
      user_notes: [],
      study_activity_logs: [],
    };
  }

  createClient() {
    return {
      auth: {
        getUser: async () => ({
          data: {
            user: {
              id: this.userId,
              email: "ada@example.com",
              user_metadata: { full_name: "Ada Lovelace" },
            },
          },
          error: null,
        }),
      },
      rpc: async (fn: string, params: Row) => {
        this.rpcCalls.push({ fn, params });
        if (this.rpcFault) {
          return { data: null, error: { ...this.rpcFault } };
        }

        const now = new Date().toISOString();
        const today = now.slice(0, 10);

        if (fn === "save_concept_progress") {
          const concept = this.tables.concepts.find((c) => c.slug === params.p_slug);
          if (!concept) {
            return { data: null, error: { code: "P0002", message: "Concept not found." } };
          }
          const store = this.tables.user_concept_progress;
          const idx = store.findIndex(
            (r) => r.user_id === this.userId && r.concept_id === concept.id
          );
          const existing = idx >= 0 ? store[idx] : null;
          const nextStatus = (params.p_status ?? existing?.status ?? "not_started") as string;
          const nextNotes = (params.p_notes ?? existing?.notes ?? "") as string;
          const nextBookmarked = Boolean(params.p_bookmarked ?? existing?.bookmarked ?? false);
          const saved: Row = {
            id: existing?.id ?? `ucp-${this.seq++}`,
            user_id: this.userId,
            concept_id: concept.id,
            status: nextStatus,
            notes: nextNotes,
            bookmarked: nextBookmarked,
            completed_at: nextStatus === "completed" ? (existing?.completed_at ?? now) : null,
            updated_at: now,
          };
          if (idx >= 0) store[idx] = saved;
          else store.push(saved);

          if (params.p_bookmarked !== null && params.p_bookmarked !== undefined) {
            const bmStore = this.tables.user_bookmarks;
            const bmIdx = bmStore.findIndex(
              (r) => r.user_id === this.userId && r.concept_id === concept.id
            );
            if (nextBookmarked && bmIdx < 0) {
              bmStore.push({
                id: `bm-${this.seq++}`,
                user_id: this.userId,
                concept_id: concept.id,
                question_id: null,
              });
            } else if (!nextBookmarked && bmIdx >= 0) {
              bmStore.splice(bmIdx, 1);
            }
          }

          if (params.p_notes !== null && params.p_notes !== undefined) {
            const noteStore = this.tables.user_notes;
            const noteIdx = noteStore.findIndex(
              (r) => r.user_id === this.userId && r.concept_id === concept.id
            );
            if (nextNotes.trim().length > 0) {
              if (noteIdx >= 0) {
                noteStore[noteIdx] = { ...noteStore[noteIdx], content: nextNotes };
              } else {
                noteStore.push({
                  id: `note-${this.seq++}`,
                  user_id: this.userId,
                  concept_id: concept.id,
                  question_id: null,
                  content: nextNotes,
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
              id: `log-${this.seq++}`,
              user_id: this.userId,
              activity_date: today,
              activity_type:
                params.p_status === "completed" ? "concept_completed" : "concept_started",
              entity_id: concept.id,
              entity_title: concept.title,
              minutes_spent:
                params.p_status === "completed" ? concept.read_time_minutes : 2,
            });
          }
          return { data: { ...saved }, error: null };
        }

        if (fn === "save_question_progress") {
          const questionId = String(params.p_question_id ?? "");
          if (!/^[0-9a-f-]{36}$/i.test(questionId)) {
            return {
              data: null,
              error: { code: "22P02", message: "invalid input syntax for type uuid" },
            };
          }
          const question = this.tables.questions.find((q) => q.id === questionId);
          if (!question) {
            return { data: null, error: { code: "P0002", message: "Question not found." } };
          }
          const store = this.tables.user_question_progress;
          const idx = store.findIndex(
            (r) => r.user_id === this.userId && r.question_id === question.id
          );
          const existing = idx >= 0 ? store[idx] : null;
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
          const nextNotes = (params.p_notes ?? existing?.notes ?? "") as string;
          const nextBookmarked = Boolean(params.p_bookmarked ?? existing?.bookmarked ?? false);
          const saved: Row = {
            id: existing?.id ?? `uqp-${this.seq++}`,
            user_id: this.userId,
            question_id: question.id,
            status: nextStatus,
            confidence: params.p_has_confidence
              ? (params.p_confidence ?? null)
              : (existing?.confidence ?? null),
            attempts_count: Number(existing?.attempts_count ?? 0) + (bumpAttempt ? 1 : 0),
            time_spent_minutes:
              params.p_time_spent_minutes !== null && params.p_time_spent_minutes !== undefined
                ? Number(existing?.time_spent_minutes ?? 0) + deltaMinutes
                : Number(existing?.time_spent_minutes ?? 0),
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
          if (idx >= 0) store[idx] = saved;
          else store.push(saved);

          if (params.p_bookmarked !== null && params.p_bookmarked !== undefined) {
            const bmStore = this.tables.user_bookmarks;
            const bmIdx = bmStore.findIndex(
              (r) => r.user_id === this.userId && r.question_id === question.id
            );
            if (nextBookmarked && bmIdx < 0) {
              bmStore.push({
                id: `bm-${this.seq++}`,
                user_id: this.userId,
                concept_id: null,
                question_id: question.id,
              });
            } else if (!nextBookmarked && bmIdx >= 0) {
              bmStore.splice(bmIdx, 1);
            }
          }

          if (params.p_notes !== null && params.p_notes !== undefined) {
            const noteStore = this.tables.user_notes;
            const noteIdx = noteStore.findIndex(
              (r) => r.user_id === this.userId && r.question_id === question.id
            );
            if (nextNotes.trim().length > 0) {
              if (noteIdx >= 0) {
                noteStore[noteIdx] = { ...noteStore[noteIdx], content: nextNotes };
              } else {
                noteStore.push({
                  id: `note-${this.seq++}`,
                  user_id: this.userId,
                  concept_id: null,
                  question_id: question.id,
                  content: nextNotes,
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
              id: `log-${this.seq++}`,
              user_id: this.userId,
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
            });
          }
          return { data: { ...saved }, error: null };
        }

        return { data: null, error: { message: `Unexpected RPC ${fn}` } };
      },
      from: (table: string) => {
        const filters: Array<[string, unknown]> = [];
        let op: DbOp = "select";
        let payload: Row | null = null;

        const run = (): { data: Row[] | null; error: { message: string } | null } => {
          if (
            this.tableFault &&
            this.tableFault.table === table &&
            this.tableFault.op === op
          ) {
            return { data: null, error: { message: this.tableFault.message } };
          }
          const list = (this.tables[table] ??= []);
          const matches = (row: Row) =>
            filters.every(([col, val]) => row[col] === val);
          if (op === "select") {
            return { data: list.filter(matches).map((r) => ({ ...r })), error: null };
          }
          const updated: Row[] = [];
          for (const row of list) {
            if (matches(row)) {
              Object.assign(row, payload, { updated_at: new Date().toISOString() });
              updated.push({ ...row });
            }
          }
          return { data: updated, error: null };
        };

        const builder = {
          select: () => builder,
          eq: (col: string, val: unknown) => {
            filters.push([col, val]);
            return builder;
          },
          order: () => builder,
          limit: () => builder,
          update: (row: Row) => {
            op = "update";
            payload = row;
            return builder;
          },
          maybeSingle: async () => {
            const res = run();
            return { data: res.data?.[0] ?? null, error: res.error };
          },
          then: (
            resolve: (val: { data: Row[] | null; error: { message: string } | null }) => void
          ) => {
            resolve(run());
          },
        };
        return builder;
      },
    };
  }
}

const mockDb = new RpcMockSupabase();

vi.mock("@/lib/supabase/server", () => ({
  hasSupabaseEnv: () => true,
  createSupabaseServerClient: async () => mockDb.createClient(),
}));

vi.mock("next/navigation", () => ({
  useRouter: () => ({
    push: vi.fn(),
    refresh: vi.fn(),
  }),
  usePathname: () => "/concepts/big-o-notation",
}));

function buildPayload(): RoadmapPayload {
  const stageIdMap = new Map(SEED_STAGES.map((s) => [s.slug, `st-${s.slug}`]));
  const conceptIdMap = new Map(SEED_CONCEPTS.map((c) => [c.slug, `co-${c.slug}`]));
  const stages = mergeRoadmapData(
    SEED_STAGES.map((s) => ({
      id: stageIdMap.get(s.slug)!,
      slug: s.slug,
      title: s.title,
      subtitle: s.subtitle,
      description: s.description,
      phase: s.phase,
      subtopics: s.subtopics,
      order_index: s.orderIndex,
      estimated_hours: s.estimatedHours,
      difficulty_band: s.difficultyBand,
      prerequisite_stage_id: null,
      prerequisite_slugs: s.prerequisiteSlugs,
      created_at: "2026-01-01T00:00:00Z",
    })),
    SEED_CONCEPTS.map((c) => ({
      id: conceptIdMap.get(c.slug)!,
      stage_id: stageIdMap.get(c.stageSlug)!,
      slug: c.slug,
      title: c.title,
      category: c.category,
      summary: c.summary,
      why_useful: c.whyUseful,
      intuition: c.intuition,
      overview: c.overview,
      walkthrough_steps: c.walkthroughSteps,
      worked_example: c.workedExample,
      key_takeaways: c.keyTakeaways,
      common_pitfalls: c.commonPitfalls,
      when_to_use: c.whenToUse,
      diagram_type: c.diagramType,
      code_snippets: c.codeSnippets,
      time_complexity: c.timeComplexity,
      space_complexity: c.spaceComplexity,
      order_index: c.orderIndex,
      read_time_minutes: c.readTimeMinutes,
      created_at: "2026-01-01T00:00:00Z",
    })),
    SEED_QUESTIONS.map((q) => ({
      id: `q-${q.slug}`,
      stage_id: stageIdMap.get(q.stageSlug)!,
      concept_id: conceptIdMap.get(q.conceptSlug) ?? null,
      slug: q.slug,
      leetcode_number: q.leetcodeNumber,
      title: q.title,
      difficulty: q.difficulty,
      leetcode_url: q.leetcodeUrl,
      pattern_name: q.patternName,
      order_index: q.orderIndex,
      estimated_minutes: q.estimatedMinutes,
      why_recommended: q.whyRecommended,
      beginner_hint: q.beginnerHint,
      expected_time_complexity: q.expectedTimeComplexity,
      expected_space_complexity: q.expectedSpaceComplexity,
      tags: q.tags,
      additional_patterns: q.additionalPatterns,
      is_foundational: q.isFoundational,
      created_at: "2026-01-01T00:00:00Z",
    })),
    [],
    [],
    []
  );
  const analytics = computeProgressAnalytics(stages, [], null, "2026-12-20");
  return {
    configured: true,
    authenticated: true,
    user: { id: "u1", email: "ada@example.com" },
    profile: null,
    stages,
    personalization: computeRoadmapPersonalization(stages, null),
    recommendedNextTopic: computeRecommendedNextTopic(stages, null),
    recommendedNext: computeRecommendedNextAction(stages, "2026-12-20", null),
    recommendedQuestions: computeRecommendedQuestions(stages, "2026-12-20", null),
    dashboardGuidance: computeDashboardGuidance(stages, analytics, "2026-12-20", null),
    analytics,
  };
}

const mockProfile: ProfileRow = {
  id: "u1",
  full_name: "Ada Lovelace",
  username: "ada",
  role: "learner",
  experience_level: "beginner",
  preferred_language: "java",
  daily_goal_minutes: 45,
  weekly_question_target: 5,
  theme_preference: "light",
  onboarding_completed: true,
  current_streak: 0,
  longest_streak: 0,
  last_study_date: null,
  created_at: "2026-01-01T00:00:00Z",
  updated_at: "2026-01-01T00:00:00Z",
};

const Q_ID = "00000000-0000-4000-8000-000000000217";

describe("Save reliability: migration 012 RPC contract, errors & retries", () => {
  beforeEach(() => {
    mockDb.reset();
    vi.spyOn(console, "error").mockImplementation(() => {});
  });

  afterEach(() => {
    vi.restoreAllMocks();
  });

  it("updateConceptProgress calls save_concept_progress RPC, syncs streak, and retries cleanly after failure", async () => {
    const { updateConceptProgress } = await import("@/lib/services/dsa-service");

    mockDb.rpcFault = { message: "simulated transaction failure" };
    await expect(
      updateConceptProgress("big-o-notation", {
        status: "completed",
        bookmarked: true,
        notes: "Drop constants",
      })
    ).rejects.toMatchObject({
      code: "DATABASE_ERROR",
      status: 500,
    });

    expect(mockDb.rpcCalls[0]).toEqual({
      fn: "save_concept_progress",
      params: {
        p_slug: "big-o-notation",
        p_status: "completed",
        p_notes: "Drop constants",
        p_bookmarked: true,
      },
    });
    expect(mockDb.tables.user_concept_progress).toHaveLength(0);
    expect(mockDb.tables.user_bookmarks).toHaveLength(0);
    expect(mockDb.tables.user_notes).toHaveLength(0);
    expect(mockDb.tables.study_activity_logs).toHaveLength(0);

    // Clear fault and retry -> all tables + streak update cleanly
    mockDb.rpcFault = null;
    const saved = await updateConceptProgress("big-o-notation", {
      status: "completed",
      bookmarked: true,
      notes: "Drop constants",
    });

    expect(saved.status).toBe("completed");
    expect(saved.bookmarked).toBe(true);
    expect(mockDb.tables.user_concept_progress).toHaveLength(1);
    expect(mockDb.tables.user_bookmarks).toHaveLength(1);
    expect(mockDb.tables.user_notes[0].content).toBe("Drop constants");
    expect(mockDb.tables.study_activity_logs).toHaveLength(1);
    expect(mockDb.tables.profiles[0].current_streak).toBe(1);
  });

  it("maps SQL error codes 28000 (401), P0002 (404), and 22P02 (404) cleanly", async () => {
    const { updateConceptProgress, updateQuestionProgress } = await import(
      "@/lib/services/dsa-service"
    );

    mockDb.rpcFault = { code: "28000", message: "Authentication required." };
    await expect(
      updateConceptProgress("big-o-notation", { status: "completed" })
    ).rejects.toMatchObject({ code: "UNAUTHORIZED", status: 401 });

    mockDb.rpcFault = null;
    await expect(
      updateConceptProgress("missing-lesson", { status: "completed" })
    ).rejects.toMatchObject({ code: "NOT_FOUND", status: 404 });

    await expect(
      updateQuestionProgress("not-a-uuid", { status: "solved" })
    ).rejects.toMatchObject({ code: "NOT_FOUND", status: 404 });
  });

  it("updateQuestionProgress sends presence flags to save_question_progress, rolls back on RPC failure, and succeeds on retry", async () => {
    const { updateQuestionProgress } = await import("@/lib/services/dsa-service");

    mockDb.rpcFault = { message: "simulated RPC deadlock" };
    await expect(
      updateQuestionProgress(Q_ID, {
        status: "solved",
        confidence: null,
        solutionLanguage: "java",
        timeSpentMinutes: 20,
        bookmarked: true,
        notes: "Use HashSet in Java",
      })
    ).rejects.toMatchObject({ code: "DATABASE_ERROR", status: 500 });

    expect(mockDb.rpcCalls[0]).toEqual({
      fn: "save_question_progress",
      params: {
        p_question_id: Q_ID,
        p_status: "solved",
        p_confidence: null,
        p_has_confidence: true,
        p_time_spent_minutes: 20,
        p_increment_attempt: false,
        p_solution_language: "java",
        p_has_solution_language: true,
        p_notes: "Use HashSet in Java",
        p_bookmarked: true,
      },
    });
    expect(mockDb.tables.user_question_progress).toHaveLength(0);
    expect(mockDb.tables.user_bookmarks).toHaveLength(0);
    expect(mockDb.tables.user_notes).toHaveLength(0);
    expect(mockDb.tables.study_activity_logs).toHaveLength(0);

    // Retry succeeds cleanly and preserves omitted optional fields
    mockDb.rpcFault = null;
    const saved = await updateQuestionProgress(Q_ID, {
      status: "solved",
      confidence: 4,
      solutionLanguage: "java",
      timeSpentMinutes: 20,
      bookmarked: true,
      notes: "Use HashSet in Java",
    });
    expect(saved.status).toBe("solved");
    expect(saved.confidence).toBe(4);
    expect(saved.time_spent_minutes).toBe(20);
    expect(saved.attempts_count).toBe(1);

    await updateQuestionProgress(Q_ID, { bookmarked: false });
    expect(mockDb.rpcCalls[2].params).toMatchObject({
      p_has_confidence: false,
      p_has_solution_language: false,
      p_bookmarked: false,
    });
    expect(mockDb.tables.user_question_progress[0].confidence).toBe(4);
    expect(mockDb.tables.user_question_progress[0].solution_language).toBe("java");
    expect(mockDb.tables.user_bookmarks).toHaveLength(0);
  });

  it("does not fail a committed question save when secondary streak sync fails (preventing double-counted retries)", async () => {
    const { updateQuestionProgress } = await import("@/lib/services/dsa-service");

    mockDb.tableFault = {
      table: "profiles",
      op: "update",
      message: "transient streak update error",
    };

    const saved = await updateQuestionProgress(Q_ID, {
      status: "solved",
      timeSpentMinutes: 25,
    });

    expect(saved.status).toBe("solved");
    expect(saved.time_spent_minutes).toBe(25);
    expect(mockDb.tables.user_question_progress).toHaveLength(1);
    expect(mockDb.tables.study_activity_logs).toHaveLength(1);
    expect(console.error).toHaveBeenCalledWith(
      "[Question streak sync failed after progress save]",
      expect.anything()
    );
  });
});

describe("Save reliability: UI error alerts, retries, and Java-only language availability", () => {
  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it("ConceptDetailView shows error + Retry for failed status, bookmark (non-JSON 500), and note saves while preserving draft text", async () => {
    const payload = buildPayload();
    const concept = payload.stages[0].concepts[0];
    const fetchMock = vi
      .fn()
      // 1st: status fails
      .mockResolvedValueOnce({
        ok: false,
        json: async () => ({ error: "Database busy. Please retry." }),
      })
      // 2nd: status retry succeeds
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ progress: { status: "completed" } }),
      })
      // 3rd: bookmark fails with non-JSON 502 HTML body
      .mockResolvedValueOnce({
        ok: false,
        json: async () => {
          throw new SyntaxError("Unexpected token <");
        },
      })
      // 4th: bookmark retry succeeds with exact intended value (true)
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ progress: { bookmarked: true } }),
      })
      // 5th: note fails
      .mockResolvedValueOnce({
        ok: false,
        json: async () => ({ error: "Failed to save note." }),
      })
      // 6th: note retry succeeds
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ progress: { notes: "Big-O drops constants" } }),
      });

    vi.stubGlobal("fetch", fetchMock);

    render(
      <ConceptDetailView
        authenticated
        profile={mockProfile}
        concept={concept}
        relatedQuestions={[]}
        prevConcept={null}
        nextConcept={null}
      />
    );

    fireEvent.click(screen.getByRole("button", { name: /Mark as understood/i }));
    await waitFor(() => {
      expect(screen.getByText("Database busy. Please retry.")).toBeInTheDocument();
    });
    fireEvent.click(screen.getByRole("button", { name: /^Retry$/i }));
    await waitFor(() => {
      expect(screen.getByRole("button", { name: /Understood/i })).toBeInTheDocument();
    });

    fireEvent.click(screen.getByRole("button", { name: /Bookmark lesson/i }));
    await waitFor(() => {
      expect(
        screen.getByText("Unable to save concept progress. Please retry.")
      ).toBeInTheDocument();
    });
    fireEvent.click(screen.getByRole("button", { name: /^Retry$/i }));
    await waitFor(() => {
      expect(screen.getByRole("button", { name: /Remove bookmark/i })).toBeInTheDocument();
    });

    const textarea = screen.getByLabelText(new RegExp(`Personal notes for ${concept.title}`));
    fireEvent.change(textarea, { target: { value: "Big-O drops constants" } });
    fireEvent.click(screen.getByRole("button", { name: /Save notes/i }));

    await waitFor(() => {
      expect(screen.getByText("Failed to save note.")).toBeInTheDocument();
    });
    expect(textarea).toHaveValue("Big-O drops constants");

    fireEvent.click(screen.getByRole("button", { name: /^Retry$/i }));
    await waitFor(() => {
      expect(screen.getByText(/Study notes saved\./i)).toBeInTheDocument();
    });
    expect(fetchMock).toHaveBeenCalledTimes(6);
  });

  it("QuestionsView reverts checkbox on failed save, shows Retry, and succeeds when retried", async () => {
    const payload = buildPayload();
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce({
        ok: false,
        json: async () => ({ error: "Could not save completion." }),
      })
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ progress: { status: "solved" } }),
      });
    vi.stubGlobal("fetch", fetchMock);

    render(<QuestionsView data={payload} />);
    const getTargetCheckbox = () =>
      screen.getByRole("checkbox", {
        name: /Mark #1929 Concatenation of Array as completed/i,
      }) as HTMLInputElement;

    expect(getTargetCheckbox().checked).toBe(false);

    fireEvent.click(getTargetCheckbox());
    await waitFor(() => {
      expect(screen.getByText("Could not save completion.")).toBeInTheDocument();
    });
    expect(getTargetCheckbox().checked).toBe(false);

    fireEvent.click(screen.getByRole("button", { name: /^Retry$/i }));
    await waitFor(() => {
      expect(screen.getByText("1/218 completed")).toBeInTheDocument();
    });
    expect(fetchMock).toHaveBeenCalledTimes(2);
    fireEvent.change(screen.getByLabelText("Completion status"), {
      target: { value: "solved" },
    });
    expect(getTargetCheckbox().checked).toBe(true);
  });

  it("QuestionPracticeDialog preserves draft, shows Retry Save, retries cleanly, and disables unauthored languages", async () => {
    const payload = buildPayload();
    const question = payload.stages[0].questions[0];
    const onClose = vi.fn();
    const onSaved = vi.fn();
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce({
        ok: false,
        json: async () => ({ error: "Temporary save failure." }),
      })
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({ progress: { status: "solved" } }),
      });
    vi.stubGlobal("fetch", fetchMock);

    render(
      <QuestionPracticeDialog
        question={question}
        open
        authenticated
        defaultLanguage="java"
        onClose={onClose}
        onSaved={onSaved}
      />
    );

    const langSelect = screen.getByLabelText(/Language Used/i) as HTMLSelectElement;
    expect(langSelect.querySelector('option[value="java"]')).not.toBeDisabled();
    expect(langSelect.querySelector('option[value="python"]')).toBeDisabled();
    expect(langSelect.querySelector('option[value="typescript"]')).toBeDisabled();
    expect(langSelect.querySelector('option[value="cpp"]')).toBeDisabled();

    const notesBox = screen.getByLabelText(/Personal Notes & Key Pattern/i);
    fireEvent.change(notesBox, { target: { value: "Remember HashMap lookup first" } });
    fireEvent.click(screen.getByRole("button", { name: /Save Practice Log/i }));

    await waitFor(() => {
      expect(screen.getByText("Temporary save failure.")).toBeInTheDocument();
    });
    expect(onClose).not.toHaveBeenCalled();
    expect(notesBox).toHaveValue("Remember HashMap lookup first");

    fireEvent.click(screen.getByRole("button", { name: /Retry Save/i }));
    await waitFor(() => {
      expect(onSaved).toHaveBeenCalledTimes(1);
      expect(onClose).toHaveBeenCalledTimes(1);
    });
  });

  it("OnboardingView and SettingsView expose Java as available and disable unauthored languages", () => {
    const payload = { ...buildPayload(), profile: mockProfile };
    const { unmount } = render(<OnboardingView data={payload} />);
    const onboardingSelect = screen.getByLabelText(
      /Default lesson language/i
    ) as HTMLSelectElement;
    expect(onboardingSelect.querySelector('option[value="java"]')).not.toBeDisabled();
    expect(onboardingSelect.querySelector('option[value="python"]')).toBeDisabled();
    expect(onboardingSelect.querySelector('option[value="typescript"]')).toBeDisabled();
    expect(onboardingSelect.querySelector('option[value="cpp"]')).toBeDisabled();
    unmount();

    render(
      <SettingsView
        userEmail="ada@example.com"
        userCreatedAt="2026-01-01T00:00:00Z"
        profile={mockProfile}
      />
    );
    expect(screen.getByRole("radio", { name: /^Java$/i })).not.toBeDisabled();
    expect(screen.getByRole("radio", { name: /Python/i })).toBeDisabled();
    expect(screen.getByRole("radio", { name: /TypeScript/i })).toBeDisabled();
    expect(screen.getByRole("radio", { name: /C\+\+/i })).toBeDisabled();
  });
});
