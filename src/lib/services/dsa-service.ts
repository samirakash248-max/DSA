import type { User } from "@supabase/supabase-js";
import { cookies } from "next/headers";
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
import { calculateStudyStreak, getTodayIsoDate } from "@/lib/domain/streak";
import { createSupabaseServerClient } from "@/lib/supabase/server";
import type {
  ConceptRow,
  ConceptStatus,
  ConceptWithProgress,
  DashboardGuidance,
  ProfileRow,
  ProgrammingLanguage,
  ProgressAnalytics,
  QuestionRow,
  QuestionStatus,
  QuestionWithProgress,
  RecommendedNextAction,
  RecommendedNextTopic,
  RecommendedQuestionEntry,
  RoadmapPersonalization,
  RoadmapStageRow,
  StageWithDetails,
  StudyActivityLogRow,
  TopicStatus,
  UserBookmarkRow,
  UserConceptProgressRow,
  UserNoteRow,
  UserQuestionProgressRow,
  UserTopicProgressRow,
} from "@/types/database";

export class ServiceError extends Error {
  readonly code:
    | "SUPABASE_NOT_CONFIGURED"
    | "UNAUTHORIZED"
    | "NOT_FOUND"
    | "VALIDATION_ERROR"
    | "DATABASE_ERROR";
  readonly status: number;

  constructor(
    code: ServiceError["code"],
    message: string,
    status: number
  ) {
    super(message);
    this.code = code;
    this.status = status;
  }
}

export interface RoadmapPayload {
  configured: boolean;
  authenticated: boolean;
  user: { id: string; email: string | null } | null;
  profile: ProfileRow | null;
  stages: StageWithDetails[];
  recommendedNextTopic: RecommendedNextTopic | null;
  recommendedNext: RecommendedNextAction;
  recommendedQuestions: RecommendedQuestionEntry[];
  dashboardGuidance: DashboardGuidance;
  personalization: RoadmapPersonalization;
  analytics: ProgressAnalytics;
}

function buildCatalogFromSeed(): {
  stages: RoadmapStageRow[];
  concepts: ConceptRow[];
  questions: QuestionRow[];
} {
  const stageIdBySlug = new Map<string, string>();
  SEED_STAGES.forEach((s) => {
    stageIdBySlug.set(s.slug, `seed-stage-${s.slug}`);
  });

  const stages: RoadmapStageRow[] = SEED_STAGES.map((s) => ({
    id: stageIdBySlug.get(s.slug)!,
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
      ? stageIdBySlug.get(s.prerequisiteSlugs[0]) ?? null
      : null,
    prerequisite_slugs: s.prerequisiteSlugs,
    created_at: "2026-01-01T00:00:00.000Z",
  }));

  const conceptIdBySlug = new Map<string, string>();
  SEED_CONCEPTS.forEach((c) => {
    conceptIdBySlug.set(c.slug, `seed-concept-${c.slug}`);
  });

  const concepts: ConceptRow[] = SEED_CONCEPTS.map((c) => ({
    id: conceptIdBySlug.get(c.slug)!,
    stage_id: stageIdBySlug.get(c.stageSlug)!,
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
    created_at: "2026-01-01T00:00:00.000Z",
  }));

  const questions: QuestionRow[] = SEED_QUESTIONS.map((q) => ({
    id: `seed-question-${q.slug}`,
    stage_id: stageIdBySlug.get(q.stageSlug)!,
    concept_id: conceptIdBySlug.get(q.conceptSlug) ?? null,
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
    created_at: "2026-01-01T00:00:00.000Z",
  }));

  return { stages, concepts, questions };
}

type SupabaseClient = NonNullable<
  Awaited<ReturnType<typeof createSupabaseServerClient>>
>;

function normalizeProfileRow(raw: Record<string, unknown>): ProfileRow {
  return {
    ...(raw as unknown as ProfileRow),
    role: raw.role === "admin" ? "admin" : "learner",
    onboarding_completed: Boolean(raw.onboarding_completed),
  };
}

export async function ensureUserProfile(
  supabase: SupabaseClient,
  user: User
): Promise<ProfileRow> {
  const { data: existing, error: fetchError } = await supabase
    .from("profiles")
    .select("*")
    .eq("id", user.id)
    .maybeSingle();

  if (fetchError) {
    throw new ServiceError(
      "DATABASE_ERROR",
      `Failed to load user profile: ${fetchError.message}`,
      500
    );
  }

  if (existing) {
    return normalizeProfileRow(existing as Record<string, unknown>);
  }

  const fallbackName =
    typeof user.user_metadata?.full_name === "string"
      ? user.user_metadata.full_name
      : user.email?.split("@")[0] ?? "Learner";

  const { data: created, error: insertError } = await supabase
    .from("profiles")
    .insert({
      id: user.id,
      full_name: fallbackName,
    })
    .select("*")
    .single();

  if (insertError || !created) {
    throw new ServiceError(
      "DATABASE_ERROR",
      `Failed to initialize user profile: ${insertError?.message ?? "Unknown error"}`,
      500
    );
  }

  return normalizeProfileRow(created as Record<string, unknown>);
}

function mapSaveRpcError(
  error: { code?: string; message?: string } | null | undefined,
  entityLabel: "Concept" | "Question"
): ServiceError {
  if (error?.code === "28000") {
    return new ServiceError(
      "UNAUTHORIZED",
      "Sign in to save your progress.",
      401
    );
  }
  if (error?.code === "P0002" || error?.code === "22P02") {
    return new ServiceError("NOT_FOUND", `${entityLabel} not found.`, 404);
  }
  return new ServiceError(
    "DATABASE_ERROR",
    error?.message ?? `Failed to save ${entityLabel.toLowerCase()} progress.`,
    500
  );
}

async function syncUserStreak(
  supabase: SupabaseClient,
  userId: string
): Promise<void> {
  const { data: logs, error } = await supabase
    .from("study_activity_logs")
    .select("activity_date")
    .eq("user_id", userId)
    .order("activity_date", { ascending: false })
    .limit(500);

  if (error) {
    throw new ServiceError(
      "DATABASE_ERROR",
      `Failed to read study logs for streak calculation: ${error.message}`,
      500
    );
  }

  const dates = (logs ?? []).map((row) => row.activity_date as string);
  const streak = calculateStudyStreak(dates, getTodayIsoDate());

  const { error: updateError } = await supabase
    .from("profiles")
    .update({
      current_streak: streak.currentStreak,
      longest_streak: streak.longestStreak,
      last_study_date: streak.lastStudyDate,
    })
    .eq("id", userId);

  if (updateError) {
    throw new ServiceError(
      "DATABASE_ERROR",
      `Failed to update user streak: ${updateError.message}`,
      500
    );
  }
}

function buildCatalogPayload(
  configured: boolean,
  profile: ProfileRow | null = null
): RoadmapPayload {
  const seed = buildCatalogFromSeed();
  const stages = mergeRoadmapData(
    seed.stages,
    seed.concepts,
    seed.questions,
    [],
    [],
    []
  );
  const analytics = computeProgressAnalytics(stages, [], profile, "2026-12-19");
  return {
    configured,
    authenticated: false,
    user: null,
    profile,
    stages,
    recommendedNextTopic: computeRecommendedNextTopic(stages, profile),
    recommendedNext: computeRecommendedNextAction(stages, "2026-12-19", profile),
    recommendedQuestions: computeRecommendedQuestions(stages, "2026-12-19", profile),
    dashboardGuidance: computeDashboardGuidance(
      stages,
      analytics,
      "2026-12-19",
      profile
    ),
    personalization: computeRoadmapPersonalization(stages, profile),
    analytics,
  };
}

export async function getRoadmapPayload(): Promise<RoadmapPayload> {
  if (!process.env.VITEST) {
    await cookies();
  }
  const supabase = await createSupabaseServerClient();

  if (!supabase) {
    return buildCatalogPayload(false, null);
  }

  const {
    data: { user },
  } = await supabase.auth.getUser();

  // Shared curriculum tables grant SELECT exclusively to authenticated users via RLS.
  // Unauthenticated previews gracefully render the public static curriculum catalog without DB access.
  if (!user) {
    return buildCatalogPayload(true, null);
  }

  const [stagesRes, conceptsRes, questionsRes] = await Promise.all([
    supabase.from("roadmap_stages").select("*").order("order_index", { ascending: true }),
    supabase.from("concepts").select("*").order("order_index", { ascending: true }),
    supabase.from("questions").select("*").order("order_index", { ascending: true }),
  ]);

  if (stagesRes.error || conceptsRes.error || questionsRes.error) {
    const message =
      stagesRes.error?.message ||
      conceptsRes.error?.message ||
      questionsRes.error?.message ||
      "Unable to query curriculum catalog from PostgreSQL.";
    throw new ServiceError("DATABASE_ERROR", message, 500);
  }

  const stageRows = ((stagesRes.data ?? []) as RoadmapStageRow[]).map((s) => ({
    ...s,
    phase: s.phase ?? "Phase 1: Foundations",
    subtopics: s.subtopics ?? [],
    prerequisite_slugs: s.prerequisite_slugs ?? [],
  }));
  const conceptRows = ((conceptsRes.data ?? []) as ConceptRow[]).map((c) => ({
    ...c,
    category: c.category ?? "Foundations",
    why_useful: c.why_useful ?? c.intuition,
    worked_example: c.worked_example?.trace ? c.worked_example : {
      title: c.title,
      input: "",
      trace: [],
      output: "",
    },
    when_to_use: c.when_to_use ?? [],
    diagram_type: c.diagram_type ?? "generic",
  }));
  const questionRows = ((questionsRes.data ?? []) as QuestionRow[]).map((q) => ({
    ...q,
    additional_patterns: q.additional_patterns ?? [],
    is_foundational: q.is_foundational ?? false,
  }));

  if (stageRows.length === 0) {
    throw new ServiceError(
      "DATABASE_ERROR",
      "Curriculum tables are empty. Run the SQL migrations in supabase/migrations/ to seed DSA Path.",
      500
    );
  }

  const [
    ensuredProfile,
    cpRes,
    qpRes,
    tpRes,
    bookmarksRes,
    notesRes,
    logsRes,
  ] = await Promise.all([
    ensureUserProfile(supabase, user),
    supabase.from("user_concept_progress").select("*").eq("user_id", user.id),
    supabase.from("user_question_progress").select("*").eq("user_id", user.id),
    supabase.from("user_topic_progress").select("*").eq("user_id", user.id),
    supabase.from("user_bookmarks").select("*").eq("user_id", user.id),
    supabase.from("user_notes").select("*").eq("user_id", user.id),
    supabase
      .from("study_activity_logs")
      .select("*")
      .eq("user_id", user.id)
      .order("activity_date", { ascending: false })
      .order("created_at", { ascending: false })
      .limit(300),
  ]);

  if (cpRes.error || qpRes.error || logsRes.error) {
    throw new ServiceError(
      "DATABASE_ERROR",
      cpRes.error?.message ||
        qpRes.error?.message ||
        logsRes.error?.message ||
        "Failed to load user progress.",
      500
    );
  }

  const profile = ensuredProfile;
  const conceptProgressMap = new Map<string, UserConceptProgressRow>();
  for (const row of (cpRes.data ?? []) as UserConceptProgressRow[]) {
    conceptProgressMap.set(row.concept_id, row);
  }
  const questionProgressMap = new Map<string, UserQuestionProgressRow>();
  for (const row of (qpRes.data ?? []) as UserQuestionProgressRow[]) {
    questionProgressMap.set(row.question_id, row);
  }

  // Merge normalized user_bookmarks rows into concept/question view progress
  if (!bookmarksRes.error) {
    for (const bm of (bookmarksRes.data ?? []) as UserBookmarkRow[]) {
      if (bm.concept_id) {
        const existing = conceptProgressMap.get(bm.concept_id);
        conceptProgressMap.set(
          bm.concept_id,
          existing
            ? { ...existing, bookmarked: true }
            : {
                id: bm.id,
                user_id: user.id,
                concept_id: bm.concept_id,
                status: "not_started",
                notes: "",
                bookmarked: true,
                completed_at: null,
                updated_at: bm.created_at,
              }
        );
      } else if (bm.question_id) {
        const existing = questionProgressMap.get(bm.question_id);
        questionProgressMap.set(
          bm.question_id,
          existing
            ? { ...existing, bookmarked: true }
            : {
                id: bm.id,
                user_id: user.id,
                question_id: bm.question_id,
                status: "todo",
                confidence: null,
                attempts_count: 0,
                time_spent_minutes: 0,
                solution_language: null,
                notes: "",
                bookmarked: true,
                last_practiced_at: null,
                solved_at: null,
                updated_at: bm.created_at,
              }
        );
      }
    }
  }

  // Merge normalized user_notes rows into concept/question view progress
  if (!notesRes.error) {
    for (const note of (notesRes.data ?? []) as UserNoteRow[]) {
      if (note.concept_id) {
        const existing = conceptProgressMap.get(note.concept_id);
        conceptProgressMap.set(
          note.concept_id,
          existing
            ? { ...existing, notes: note.content }
            : {
                id: note.id,
                user_id: user.id,
                concept_id: note.concept_id,
                status: "not_started",
                notes: note.content,
                bookmarked: false,
                completed_at: null,
                updated_at: note.updated_at,
              }
        );
      } else if (note.question_id) {
        const existing = questionProgressMap.get(note.question_id);
        questionProgressMap.set(
          note.question_id,
          existing
            ? { ...existing, notes: note.content }
            : {
                id: note.id,
                user_id: user.id,
                question_id: note.question_id,
                status: "todo",
                confidence: null,
                attempts_count: 0,
                time_spent_minutes: 0,
                solution_language: null,
                notes: note.content,
                bookmarked: false,
                last_practiced_at: null,
                solved_at: null,
                updated_at: note.updated_at,
              }
        );
      }
    }
  }

  const conceptProgress = Array.from(conceptProgressMap.values());
  const questionProgress = Array.from(questionProgressMap.values());
  // Gracefully handle pre-migration DBs if user_topic_progress isn't created yet
  const topicProgress = tpRes.error
    ? []
    : ((tpRes.data ?? []) as UserTopicProgressRow[]);
  const activityLogs = (logsRes.data ?? []) as StudyActivityLogRow[];

  const stages = mergeRoadmapData(
    stageRows,
    conceptRows,
    questionRows,
    conceptProgress,
    questionProgress,
    topicProgress
  );

  const analytics = computeProgressAnalytics(stages, activityLogs, profile);
  return {
    configured: true,
    authenticated: true,
    user: { id: user.id, email: user.email ?? null },
    profile,
    stages,
    recommendedNextTopic: computeRecommendedNextTopic(stages, profile),
    recommendedNext: computeRecommendedNextAction(stages, getTodayIsoDate(), profile),
    recommendedQuestions: computeRecommendedQuestions(stages, getTodayIsoDate(), profile),
    dashboardGuidance: computeDashboardGuidance(
      stages,
      analytics,
      getTodayIsoDate(),
      profile
    ),
    personalization: computeRoadmapPersonalization(stages, profile),
    analytics,
  };
}

export async function getTopicDetail(slug: string): Promise<{
  configured: boolean;
  authenticated: boolean;
  user: { id: string; email: string | null } | null;
  profile: ProfileRow | null;
  topic: StageWithDetails;
  isRecommendedNext: boolean;
  recommendedNextTopic: RecommendedNextTopic | null;
  prevTopic: { slug: string; title: string; orderIndex: number } | null;
  nextTopic: { slug: string; title: string; orderIndex: number } | null;
} | null> {
  const roadmap = await getRoadmapPayload();
  const idx = roadmap.stages.findIndex((s) => s.slug === slug);
  if (idx === -1) return null;

  const topic = roadmap.stages[idx];
  return {
    configured: roadmap.configured,
    authenticated: roadmap.authenticated,
    user: roadmap.user,
    profile: roadmap.profile,
    topic,
    isRecommendedNext: roadmap.recommendedNextTopic?.slug === topic.slug,
    recommendedNextTopic: roadmap.recommendedNextTopic,
    prevTopic:
      idx > 0
        ? {
            slug: roadmap.stages[idx - 1].slug,
            title: roadmap.stages[idx - 1].title,
            orderIndex: roadmap.stages[idx - 1].order_index,
          }
        : null,
    nextTopic:
      idx < roadmap.stages.length - 1
        ? {
            slug: roadmap.stages[idx + 1].slug,
            title: roadmap.stages[idx + 1].title,
            orderIndex: roadmap.stages[idx + 1].order_index,
          }
        : null,
  };
}

export async function getConceptDetail(slug: string): Promise<{
  configured: boolean;
  authenticated: boolean;
  user: { id: string; email: string | null } | null;
  profile: ProfileRow | null;
  concept: ConceptWithProgress;
  relatedQuestions: QuestionWithProgress[];
  prevConcept: { slug: string; title: string } | null;
  nextConcept: { slug: string; title: string } | null;
} | null> {
  const roadmap = await getRoadmapPayload();
  const allConcepts = roadmap.stages.flatMap((s) => s.concepts);
  const idx = allConcepts.findIndex((c) => c.slug === slug);
  if (idx === -1) return null;

  const concept = allConcepts[idx];
  const allQuestions = roadmap.stages.flatMap((s) => s.questions);
  const relatedQuestions = allQuestions.filter((q) => q.concept_id === concept.id);

  return {
    configured: roadmap.configured,
    authenticated: roadmap.authenticated,
    user: roadmap.user,
    profile: roadmap.profile,
    concept,
    relatedQuestions,
    prevConcept:
      idx > 0
        ? { slug: allConcepts[idx - 1].slug, title: allConcepts[idx - 1].title }
        : null,
    nextConcept:
      idx < allConcepts.length - 1
        ? { slug: allConcepts[idx + 1].slug, title: allConcepts[idx + 1].title }
        : null,
  };
}

export async function requireAuthenticatedContext(): Promise<{
  supabase: SupabaseClient;
  user: User;
  profile: ProfileRow;
}> {
  const supabase = await createSupabaseServerClient();
  if (!supabase) {
    throw new ServiceError(
      "SUPABASE_NOT_CONFIGURED",
      "Supabase environment variables are not configured.",
      503
    );
  }

  const {
    data: { user },
    error,
  } = await supabase.auth.getUser();

  if (error || !user) {
    throw new ServiceError(
      "UNAUTHORIZED",
      "You must be signed in to perform this action.",
      401
    );
  }

  const profile = await ensureUserProfile(supabase, user);
  return { supabase, user, profile };
}

export async function updateTopicProgress(
  slug: string,
  status: TopicStatus
): Promise<UserTopicProgressRow> {
  const { supabase, user } = await requireAuthenticatedContext();

  const { data: stage, error: stageErr } = await supabase
    .from("roadmap_stages")
    .select("id, title")
    .eq("slug", slug)
    .maybeSingle();

  if (stageErr) {
    throw new ServiceError("DATABASE_ERROR", stageErr.message, 500);
  }
  if (!stage) {
    throw new ServiceError("NOT_FOUND", "Roadmap topic not found.", 404);
  }

  const { data: existing } = await supabase
    .from("user_topic_progress")
    .select("*")
    .eq("user_id", user.id)
    .eq("stage_id", stage.id)
    .maybeSingle();

  const { data: saved, error: upsertErr } = await supabase
    .from("user_topic_progress")
    .upsert(
      {
        user_id: user.id,
        stage_id: stage.id,
        status,
      },
      { onConflict: "user_id,stage_id" }
    )
    .select("*")
    .single();

  if (upsertErr || !saved) {
    throw new ServiceError(
      "DATABASE_ERROR",
      upsertErr?.message ?? "Failed to update topic progress.",
      500
    );
  }

  if (status !== "not_started" && status !== existing?.status) {
    await supabase.from("study_activity_logs").insert({
      user_id: user.id,
      activity_date: getTodayIsoDate(),
      activity_type: status === "completed" ? "topic_completed" : "topic_started",
      entity_id: stage.id,
      entity_title: stage.title,
      minutes_spent: status === "completed" ? 15 : 5,
    });
    await syncUserStreak(supabase, user.id);
  }

  return saved as UserTopicProgressRow;
}

export async function updateConceptProgress(
  slug: string,
  input: {
    status?: ConceptStatus;
    notes?: string;
    bookmarked?: boolean;
  }
) {
  const { supabase, user } = await requireAuthenticatedContext();

  const { data: saved, error } = await supabase.rpc("save_concept_progress", {
    p_slug: slug,
    p_status: input.status ?? null,
    p_notes: input.notes ?? null,
    p_bookmarked: input.bookmarked ?? null,
  });

  if (error || !saved) {
    throw mapSaveRpcError(error, "Concept");
  }

  if (input.status && input.status !== "not_started") {
    try {
      await syncUserStreak(supabase, user.id);
    } catch (streakErr) {
      // The atomic RPC already committed progress, bookmark, note, and activity log;
      // log instead of failing the response so retrying cannot look like a failed save.
      console.error("[Concept streak sync failed after progress save]", streakErr);
    }
  }

  return saved as UserConceptProgressRow;
}

export async function updateQuestionProgress(
  questionId: string,
  input: {
    status?: QuestionStatus;
    confidence?: number | null;
    timeSpentMinutes?: number;
    incrementAttempt?: boolean;
    solutionLanguage?: ProgrammingLanguage | null;
    notes?: string;
    bookmarked?: boolean;
  }
) {
  const { supabase, user } = await requireAuthenticatedContext();

  const { data: saved, error } = await supabase.rpc("save_question_progress", {
    p_question_id: questionId,
    p_status: input.status ?? null,
    p_confidence: input.confidence ?? null,
    p_has_confidence: input.confidence !== undefined,
    p_time_spent_minutes: input.timeSpentMinutes ?? null,
    p_increment_attempt: Boolean(input.incrementAttempt),
    p_solution_language: input.solutionLanguage ?? null,
    p_has_solution_language: input.solutionLanguage !== undefined,
    p_notes: input.notes ?? null,
    p_bookmarked: input.bookmarked ?? null,
  });

  if (error || !saved) {
    throw mapSaveRpcError(error, "Question");
  }

  const mayHaveLoggedActivity =
    (input.status !== undefined && input.status !== "todo") ||
    (input.timeSpentMinutes ?? 0) > 0 ||
    Boolean(input.incrementAttempt);

  if (mayHaveLoggedActivity) {
    try {
      await syncUserStreak(supabase, user.id);
    } catch (streakErr) {
      // The atomic RPC already committed progress, bookmark, note, and activity log;
      // avoid throwing here so a client retry cannot double-count minutes or attempts.
      console.error("[Question streak sync failed after progress save]", streakErr);
    }
  }

  return saved as UserQuestionProgressRow;
}

export async function updateProfileSettings(input: {
  fullName: string;
  username?: string | null;
  experienceLevel: ProfileRow["experience_level"];
  preferredLanguage: ProfileRow["preferred_language"];
  dailyGoalMinutes: number;
  weeklyQuestionTarget: number;
  themePreference: ProfileRow["theme_preference"];
}): Promise<ProfileRow> {
  const { supabase, user } = await requireAuthenticatedContext();

  const { data, error } = await supabase
    .from("profiles")
    .update({
      full_name: input.fullName,
      username: input.username ?? null,
      experience_level: input.experienceLevel,
      preferred_language: input.preferredLanguage,
      daily_goal_minutes: input.dailyGoalMinutes,
      weekly_question_target: input.weeklyQuestionTarget,
      theme_preference: input.themePreference,
      onboarding_completed: true,
    })
    .eq("id", user.id)
    .select("*")
    .single();

  if (error) {
    if (error.code === "23505") {
      throw new ServiceError(
        "VALIDATION_ERROR",
        "That username is already taken. Please choose another.",
        409
      );
    }
    throw new ServiceError("DATABASE_ERROR", error.message, 500);
  }

  return normalizeProfileRow(data as Record<string, unknown>);
}

export async function saveOnboardingPreferences(input: {
  experienceLevel: ProfileRow["experience_level"];
  dailyGoalMinutes: number;
  weeklyQuestionTarget?: number;
  preferredLanguage?: ProfileRow["preferred_language"];
}): Promise<ProfileRow> {
  const { supabase, user } = await requireAuthenticatedContext();

  const defaultWeeklyTarget =
    input.weeklyQuestionTarget ??
    (input.experienceLevel === "interview_prep"
      ? 10
      : input.experienceLevel === "intermediate"
        ? 7
        : 5);

  const updatePayload: Record<string, unknown> = {
    experience_level: input.experienceLevel,
    daily_goal_minutes: input.dailyGoalMinutes,
    weekly_question_target: defaultWeeklyTarget,
    onboarding_completed: true,
  };
  if (input.preferredLanguage) {
    updatePayload.preferred_language = input.preferredLanguage;
  }

  const { data, error } = await supabase
    .from("profiles")
    .update(updatePayload)
    .eq("id", user.id)
    .select("*")
    .single();

  if (error || !data) {
    throw new ServiceError(
      "DATABASE_ERROR",
      error?.message ?? "Failed to save onboarding preferences.",
      500
    );
  }

  return normalizeProfileRow(data as Record<string, unknown>);
}

export async function resetUserProgress(): Promise<void> {
  const { supabase, user } = await requireAuthenticatedContext();

  const [tpDel, cpDel, qpDel, bmDel, noteDel, logDel, profUpd] = await Promise.all([
    supabase.from("user_topic_progress").delete().eq("user_id", user.id),
    supabase.from("user_concept_progress").delete().eq("user_id", user.id),
    supabase.from("user_question_progress").delete().eq("user_id", user.id),
    supabase.from("user_bookmarks").delete().eq("user_id", user.id),
    supabase.from("user_notes").delete().eq("user_id", user.id),
    supabase.from("study_activity_logs").delete().eq("user_id", user.id),
    supabase
      .from("profiles")
      .update({
        current_streak: 0,
        longest_streak: 0,
        last_study_date: null,
      })
      .eq("id", user.id),
  ]);

  const firstError =
    tpDel.error ||
    cpDel.error ||
    qpDel.error ||
    bmDel.error ||
    noteDel.error ||
    logDel.error ||
    profUpd.error;
  if (firstError) {
    throw new ServiceError("DATABASE_ERROR", firstError.message, 500);
  }
}
