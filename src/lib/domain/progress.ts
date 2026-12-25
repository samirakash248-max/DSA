import type {
  ConceptRow,
  ConceptWithProgress,
  DashboardGuidance,
  ExperienceLevel,
  LearnerStage,
  PrerequisiteRef,
  ProfileRow,
  ProgressAnalytics,
  QuestionDifficulty,
  QuestionRow,
  QuestionWithProgress,
  RecommendationBucket,
  RecommendedNextAction,
  RecommendedNextTopic,
  RecommendedQuestionEntry,
  RoadmapPersonalization,
  RoadmapStageRow,
  StageWithDetails,
  StudyActivityLogRow,
  TopicStatus,
  UserConceptProgressRow,
  UserQuestionProgressRow,
  UserTopicProgressRow,
} from "@/types/database";
import {
  dayNumberToIsoDate,
  getTodayIsoDate,
  parseIsoDateToDayNumber,
} from "./streak";

export function mergeRoadmapData(
  stages: RoadmapStageRow[],
  concepts: ConceptRow[],
  questions: QuestionRow[],
  conceptProgressRows: UserConceptProgressRow[],
  questionProgressRows: UserQuestionProgressRow[],
  topicProgressRows: UserTopicProgressRow[] = []
): StageWithDetails[] {
  const sortedStages = [...stages].sort((a, b) => a.order_index - b.order_index);
  const stageById = new Map(sortedStages.map((s) => [s.id, s]));
  const stageBySlug = new Map(sortedStages.map((s) => [s.slug, s]));
  const conceptById = new Map(concepts.map((c) => [c.id, c]));

  const conceptProgressByConceptId = new Map(
    conceptProgressRows.map((p) => [p.concept_id, p])
  );
  const questionProgressByQuestionId = new Map(
    questionProgressRows.map((p) => [p.question_id, p])
  );
  const topicProgressByStageId = new Map(
    topicProgressRows.map((p) => [p.stage_id, p])
  );

  const enrichedConceptsByStage = new Map<string, ConceptWithProgress[]>();
  for (const c of [...concepts].sort((a, b) => a.order_index - b.order_index)) {
    const stage = stageById.get(c.stage_id);
    if (!stage) continue;
    const progress = conceptProgressByConceptId.get(c.id);
    const enriched: ConceptWithProgress = {
      ...c,
      stageSlug: stage.slug,
      stageTitle: stage.title,
      stageOrderIndex: stage.order_index,
      progress: {
        status: progress?.status ?? "not_started",
        notes: progress?.notes ?? "",
        bookmarked: progress?.bookmarked ?? false,
        completedAt: progress?.completed_at ?? null,
        updatedAt: progress?.updated_at ?? null,
      },
    };
    const list = enrichedConceptsByStage.get(c.stage_id) ?? [];
    list.push(enriched);
    enrichedConceptsByStage.set(c.stage_id, list);
  }

  const enrichedQuestionsByStage = new Map<string, QuestionWithProgress[]>();
  for (const q of [...questions].sort((a, b) => a.order_index - b.order_index)) {
    const stage = stageById.get(q.stage_id);
    if (!stage) continue;
    const linkedConcept = q.concept_id ? conceptById.get(q.concept_id) : null;
    const linkedConceptProgress = linkedConcept
      ? conceptProgressByConceptId.get(linkedConcept.id)
      : undefined;
    const progress = questionProgressByQuestionId.get(q.id);
    const enriched: QuestionWithProgress = {
      ...q,
      additional_patterns: q.additional_patterns ?? [],
      is_foundational: q.is_foundational ?? false,
      stageSlug: stage.slug,
      stageTitle: stage.title,
      stageOrderIndex: stage.order_index,
      conceptSlug: linkedConcept?.slug ?? null,
      conceptTitle: linkedConcept?.title ?? null,
      conceptStatus: linkedConceptProgress?.status ?? "not_started",
      progress: {
        status: progress?.status ?? "todo",
        confidence: progress?.confidence ?? null,
        attemptsCount: progress?.attempts_count ?? 0,
        timeSpentMinutes: progress?.time_spent_minutes ?? 0,
        solutionLanguage: progress?.solution_language ?? null,
        notes: progress?.notes ?? "",
        bookmarked: progress?.bookmarked ?? false,
        lastPracticedAt: progress?.last_practiced_at ?? null,
        solvedAt: progress?.solved_at ?? null,
        updatedAt: progress?.updated_at ?? null,
      },
    };
    const list = enrichedQuestionsByStage.get(q.stage_id) ?? [];
    list.push(enriched);
    enrichedQuestionsByStage.set(q.stage_id, list);
  }

  const stageStatsBySlug = new Map<
    string,
    { completionPercent: number; stageStatus: TopicStatus }
  >();

  const preliminary = sortedStages.map((stage) => {
    const stageConcepts = enrichedConceptsByStage.get(stage.id) ?? [];
    const stageQuestions = enrichedQuestionsByStage.get(stage.id) ?? [];

    const completedConcepts = stageConcepts.filter(
      (c) => c.progress.status === "completed"
    ).length;
    const inProgressConcepts = stageConcepts.filter(
      (c) => c.progress.status === "in_progress"
    ).length;
    const solvedQuestions = stageQuestions.filter(
      (q) => q.progress.status === "solved"
    ).length;
    const attemptedOrReviewQuestions = stageQuestions.filter(
      (q) => q.progress.status === "attempted" || q.progress.status === "review"
    ).length;

    const totalItems = stageConcepts.length + stageQuestions.length;
    const completedItems = completedConcepts + solvedQuestions;
    const rawPercent =
      totalItems > 0 ? Math.round((completedItems / totalItems) * 100) : 0;

    let derivedStatus: TopicStatus = "not_started";
    if (totalItems > 0 && completedItems === totalItems) {
      derivedStatus = "completed";
    } else if (
      completedItems > 0 ||
      inProgressConcepts > 0 ||
      attemptedOrReviewQuestions > 0
    ) {
      derivedStatus = "in_progress";
    }

    const manualRow = topicProgressByStageId.get(stage.id);
    const manualStatus = manualRow?.status ?? null;

    let stageStatus: TopicStatus = derivedStatus;
    if (manualStatus === "completed") {
      stageStatus = "completed";
    } else if (manualStatus === "in_progress" && derivedStatus === "not_started") {
      stageStatus = "in_progress";
    }

    const completionPercent =
      stageStatus === "completed" ? 100 : rawPercent;

    stageStatsBySlug.set(stage.slug, { completionPercent, stageStatus });

    const primaryPrereq = stage.prerequisite_stage_id
      ? stageById.get(stage.prerequisite_stage_id) ?? null
      : null;

    const prereqSlugs =
      stage.prerequisite_slugs && stage.prerequisite_slugs.length > 0
        ? stage.prerequisite_slugs
        : primaryPrereq
          ? [primaryPrereq.slug]
          : [];

    const prerequisiteRefs: PrerequisiteRef[] = prereqSlugs
      .map((slug) => stageBySlug.get(slug))
      .filter((s): s is RoadmapStageRow => Boolean(s))
      .map((s) => ({
        slug: s.slug,
        title: s.title,
        orderIndex: s.order_index,
        completed: false,
      }));

    return {
      ...stage,
      prerequisiteStageSlug: primaryPrereq?.slug ?? prerequisiteRefs[0]?.slug ?? null,
      prerequisiteStageTitle:
        primaryPrereq?.title ?? prerequisiteRefs[0]?.title ?? null,
      prerequisites: prerequisiteRefs,
      concepts: stageConcepts,
      questions: stageQuestions,
      stats: {
        totalConcepts: stageConcepts.length,
        completedConcepts,
        totalQuestions: stageQuestions.length,
        solvedQuestions,
        attemptedOrReviewQuestions,
        completionPercent,
        isPrerequisiteMet: true,
        stageStatus,
        manualStatus,
      },
    } satisfies StageWithDetails;
  });

  return preliminary.map((stage) => {
    if (stage.prerequisites.length === 0) {
      return stage;
    }

    const updatedRefs: PrerequisiteRef[] = stage.prerequisites.map((ref) => {
      const st = stageStatsBySlug.get(ref.slug);
      return {
        ...ref,
        completed: st
          ? st.stageStatus === "completed" || st.completionPercent >= 60
          : true,
      };
    });

    const isMet = updatedRefs.every((r) => r.completed);

    return {
      ...stage,
      prerequisites: updatedRefs,
      stats: {
        ...stage.stats,
        isPrerequisiteMet: isMet,
      },
    };
  });
}

export function computeRoadmapPersonalization(
  stages: StageWithDetails[],
  profile?: Pick<
    ProfileRow,
    "experience_level" | "daily_goal_minutes" | "weekly_question_target"
  > | null
): RoadmapPersonalization {
  const experienceLevel: ExperienceLevel =
    profile?.experience_level ?? "beginner";
  const dailyGoalMinutes = Math.max(10, profile?.daily_goal_minutes ?? 45);
  const weeklyQuestionTarget =
    profile?.weekly_question_target ??
    (experienceLevel === "interview_prep"
      ? 10
      : experienceLevel === "intermediate"
        ? 7
        : 5);

  const stageEstimatedDays: Record<string, number> = {};
  let totalRemainingMinutes = 0;

  for (const stage of stages) {
    const stageMinutes = stage.estimated_hours * 60;
    stageEstimatedDays[stage.slug] = Math.max(
      1,
      Math.ceil(stageMinutes / dailyGoalMinutes)
    );
    const remainingRatio = Math.max(0, 100 - stage.stats.completionPercent) / 100;
    totalRemainingMinutes += stageMinutes * remainingRatio;
  }

  const estimatedDaysRemaining = Math.max(
    0,
    Math.ceil(totalRemainingMinutes / dailyGoalMinutes)
  );

  const hasSlug = (slug: string) => stages.some((s) => s.slug === slug);

  if (experienceLevel === "interview_prep") {
    return {
      experienceLevel,
      dailyGoalMinutes,
      weeklyQuestionTarget,
      recommendedStartSlug: hasSlug("binary-search")
        ? "binary-search"
        : stages[0]?.slug ?? "fundamentals",
      pathLabel: "High-Yield Interview Prep Track",
      paceLabel: `${dailyGoalMinutes} min/day · ~${estimatedDaysRemaining} days to finish remaining topics`,
      highlightStageSlugs: [
        "binary-search",
        "trees",
        "heaps",
        "graphs",
        "greedy-algorithms",
        "dynamic-programming",
      ],
      optionalWarmupStageSlugs: ["fundamentals", "sorting"],
      estimatedDaysRemaining,
      stageEstimatedDays,
    };
  }

  if (experienceLevel === "intermediate") {
    return {
      experienceLevel,
      dailyGoalMinutes,
      weeklyQuestionTarget,
      recommendedStartSlug: hasSlug("arrays")
        ? "arrays"
        : stages[0]?.slug ?? "fundamentals",
      pathLabel: "Core Pattern Mastery Track",
      paceLabel: `${dailyGoalMinutes} min/day · ~${estimatedDaysRemaining} days to finish remaining topics`,
      highlightStageSlugs: [
        "arrays",
        "hashing",
        "binary-search",
        "linked-lists",
        "trees",
      ],
      optionalWarmupStageSlugs: ["fundamentals"],
      estimatedDaysRemaining,
      stageEstimatedDays,
    };
  }

  return {
    experienceLevel,
    dailyGoalMinutes,
    weeklyQuestionTarget,
    recommendedStartSlug: hasSlug("fundamentals")
      ? "fundamentals"
      : stages[0]?.slug ?? "fundamentals",
    pathLabel: "Beginner Step-by-Step Foundation Track",
    paceLabel: `${dailyGoalMinutes} min/day · ~${estimatedDaysRemaining} days across full roadmap`,
    highlightStageSlugs: ["fundamentals", "arrays", "strings", "hashing"],
    optionalWarmupStageSlugs: [],
    estimatedDaysRemaining,
    stageEstimatedDays,
  };
}

/**
 * Highlights the single recommended next topic in the 19-topic roadmap:
 * 1. Earliest topic currently "in_progress" whose prerequisites are ready.
 * 2. When no progress has started yet and user selected intermediate/interview_prep,
 *    start at their personalized roadmap entry topic.
 * 3. Otherwise earliest "not_started" topic whose prerequisites are ready.
 * 4. Fallback to earliest incomplete topic in order.
 */
export function computeRecommendedNextTopic(
  stages: StageWithDetails[],
  profile?: Pick<
    ProfileRow,
    "experience_level" | "daily_goal_minutes" | "weekly_question_target"
  > | null
): RecommendedNextTopic | null {
  const inProgressReady = stages.find(
    (s) => s.stats.stageStatus === "in_progress" && s.stats.isPrerequisiteMet
  );
  if (inProgressReady) {
    return {
      slug: inProgressReady.slug,
      title: inProgressReady.title,
      orderIndex: inProgressReady.order_index,
      phase: inProgressReady.phase,
      reason: `You've already started ${inProgressReady.title} (${inProgressReady.stats.completionPercent}% complete). Finish this node next.`,
    };
  }

  const anyProgressStarted = stages.some(
    (s) => s.stats.stageStatus !== "not_started"
  );
  if (
    !anyProgressStarted &&
    profile &&
    (profile.experience_level === "intermediate" ||
      profile.experience_level === "interview_prep")
  ) {
    const personalization = computeRoadmapPersonalization(stages, profile);
    const personalizedStage = stages.find(
      (s) => s.slug === personalization.recommendedStartSlug
    );
    if (personalizedStage) {
      const estDays = personalization.stageEstimatedDays[personalizedStage.slug] ?? 1;
      const expTitle =
        profile.experience_level === "interview_prep"
          ? "Interview Prep"
          : "Intermediate";
      return {
        slug: personalizedStage.slug,
        title: personalizedStage.title,
        orderIndex: personalizedStage.order_index,
        phase: personalizedStage.phase,
        reason: `Personalized start for your ${expTitle} profile (${personalization.dailyGoalMinutes} min/day · ~${estDays} days for this topic).`,
      };
    }
  }

  const nextReady = stages.find(
    (s) => s.stats.stageStatus === "not_started" && s.stats.isPrerequisiteMet
  );
  if (nextReady) {
    const prereqText =
      nextReady.prerequisites.length > 0
        ? `Prerequisites ready (${nextReady.prerequisites.map((p) => p.title).join(", ")}).`
        : "Best starting point for beginners.";
    return {
      slug: nextReady.slug,
      title: nextReady.title,
      orderIndex: nextReady.order_index,
      phase: nextReady.phase,
      reason: `${prereqText} Recommended next topic in your learning order.`,
    };
  }

  const firstIncomplete = stages.find(
    (s) => s.stats.stageStatus !== "completed"
  );
  if (firstIncomplete) {
    return {
      slug: firstIncomplete.slug,
      title: firstIncomplete.title,
      orderIndex: firstIncomplete.order_index,
      phase: firstIncomplete.phase,
      reason:
        firstIncomplete.stats.stageStatus === "in_progress"
          ? `Continue your progress in ${firstIncomplete.title}.`
          : `Earliest remaining topic in the curriculum sequence.`,
    };
  }

  return null;
}

const DIFFICULTY_WEIGHT: Record<QuestionDifficulty, number> = {
  easy: 1,
  medium: 2,
  hard: 3,
};

const PRIORITY_META: Record<
  RecommendationBucket,
  { rank: number; label: string }
> = {
  understood_foundational: {
    rank: 1,
    label: "Priority 1 · Foundational Practice",
  },
  understood_next_pattern: {
    rank: 2,
    label: "Priority 2 · Introduces Next Pattern",
  },
  next_pattern_intro: {
    rank: 3,
    label: "Priority 3 · Next Pattern Starter",
  },
  needs_revision: {
    rank: 4,
    label: "Priority 4 · Needs Revision",
  },
  study_concept_first: {
    rank: 5,
    label: "Study Concept First",
  },
  completed: {
    rank: 6,
    label: "Completed",
  },
};

export function isQuestionRevisionDue(
  question: QuestionWithProgress,
  todayIso: string = getTodayIsoDate()
): boolean {
  if (question.progress.status === "review") {
    return true;
  }
  if (question.progress.status !== "solved") {
    return false;
  }
  if (
    question.progress.confidence !== null &&
    question.progress.confidence <= 3
  ) {
    return true;
  }
  if (question.progress.solvedAt) {
    const solvedDay = parseIsoDateToDayNumber(
      question.progress.solvedAt.slice(0, 10)
    );
    const todayDay = parseIsoDateToDayNumber(todayIso);
    if (
      solvedDay !== null &&
      todayDay !== null &&
      todayDay - solvedDay >= 14
    ) {
      return true;
    }
  }
  return false;
}

/**
 * Ranks all roadmap questions using the 4-tier recommendation priority:
 * 1. Concepts the user has already understood
 * 2. Foundational questions within each concept
 * 3. Questions that introduce the next pattern
 * 4. Previously completed questions that may need revision
 */
export function computeRecommendedQuestions(
  stages: StageWithDetails[],
  todayIso: string = getTodayIsoDate(),
  profile?: Pick<
    ProfileRow,
    "experience_level" | "daily_goal_minutes" | "weekly_question_target"
  > | null
): RecommendedQuestionEntry[] {
  const allConcepts = stages.flatMap((s) => s.concepts);
  const allQuestions = stages.flatMap((s) => s.questions);

  const solvedPatternSet = new Set(
    allQuestions
      .filter((q) => q.progress.status === "solved")
      .map((q) => q.pattern_name)
  );

  const recommendedTopic = computeRecommendedNextTopic(stages, profile);
  const topicConcepts = recommendedTopic
    ? stages.find((s) => s.slug === recommendedTopic.slug)?.concepts ?? []
    : [];
  const nextUncompletedConcept =
    topicConcepts.find((c) => c.progress.status !== "completed") ??
    allConcepts.find((c) => c.progress.status !== "completed") ??
    null;

  let nextPatternIntroQuestionId: string | null = null;
  if (nextUncompletedConcept) {
    const conceptUnsolved = allQuestions
      .filter(
        (q) =>
          q.concept_id === nextUncompletedConcept.id &&
          q.progress.status !== "solved"
      )
      .sort((a, b) => {
        if (a.is_foundational !== b.is_foundational) {
          return a.is_foundational ? -1 : 1;
        }
        const diffDelta =
          DIFFICULTY_WEIGHT[a.difficulty] - DIFFICULTY_WEIGHT[b.difficulty];
        return diffDelta !== 0 ? diffDelta : a.order_index - b.order_index;
      });
    nextPatternIntroQuestionId = conceptUnsolved[0]?.id ?? null;
  }

  const entries: RecommendedQuestionEntry[] = allQuestions.map((q) => {
    const conceptUnderstood = q.conceptStatus === "completed";
    const isSolved = q.progress.status === "solved";
    const needsRevision = isQuestionRevisionDue(q, todayIso);

    let bucket: RecommendationBucket;
    let priorityReason: string;

    if (needsRevision) {
      bucket = "needs_revision";
      if (q.progress.status === "review") {
        priorityReason =
          "Marked for revision—re-solve cleanly from memory to cement this pattern.";
      } else if (q.progress.confidence !== null && q.progress.confidence <= 3) {
        priorityReason = `Solved with ${q.progress.confidence}/5 confidence—recommended for spaced revision.`;
      } else {
        priorityReason =
          "Completed 14+ days ago—revisit briefly for long-term retention.";
      }
    } else if (conceptUnderstood && !isSolved) {
      if (q.is_foundational) {
        bucket = "understood_foundational";
        priorityReason = `You understood ${q.conceptTitle ?? "this concept"}—start with this foundational drill.`;
      } else {
        bucket = "understood_next_pattern";
        priorityReason = solvedPatternSet.has(q.pattern_name)
          ? `You understood ${q.conceptTitle ?? "this concept"}—reinforce ${q.pattern_name} at the next level.`
          : `You understood ${q.conceptTitle ?? "this concept"}—introduces ${q.pattern_name}.`;
      }
    } else if (!conceptUnderstood && !isSolved) {
      if (q.id === nextPatternIntroQuestionId) {
        bucket = "next_pattern_intro";
        priorityReason = `Study ${q.conceptTitle ?? "the linked concept"} to unlock this next pattern (${q.pattern_name}).`;
      } else {
        bucket = "study_concept_first";
        priorityReason = `Study ${q.conceptTitle ?? "the required concept"} first so you recognize ${q.pattern_name}.`;
      }
    } else {
      bucket = "completed";
      priorityReason = "Completed confidently in your study log.";
    }

    const meta = PRIORITY_META[bucket];
    return {
      question: q,
      bucket,
      priorityRank: meta.rank,
      priorityLabel: meta.label,
      priorityReason,
      conceptUnderstood,
      needsRevision,
    };
  });

  return entries.sort((a, b) => {
    if (a.priorityRank !== b.priorityRank) {
      return a.priorityRank - b.priorityRank;
    }

    const qa = a.question;
    const qb = b.question;

    if (
      a.bucket === "understood_foundational" ||
      a.bucket === "understood_next_pattern"
    ) {
      if (a.bucket === "understood_next_pattern") {
        const aUnseen = !solvedPatternSet.has(qa.pattern_name);
        const bUnseen = !solvedPatternSet.has(qb.pattern_name);
        if (aUnseen !== bUnseen) return aUnseen ? -1 : 1;
      }
      const aAttempted = qa.progress.status === "attempted" ? 0 : 1;
      const bAttempted = qb.progress.status === "attempted" ? 0 : 1;
      if (aAttempted !== bAttempted) return aAttempted - bAttempted;

      const diffDelta =
        DIFFICULTY_WEIGHT[qa.difficulty] - DIFFICULTY_WEIGHT[qb.difficulty];
      if (diffDelta !== 0) return diffDelta;

      return qa.order_index - qb.order_index;
    }

    if (a.bucket === "needs_revision") {
      const aFlagged = qa.progress.status === "review" ? 0 : 1;
      const bFlagged = qb.progress.status === "review" ? 0 : 1;
      if (aFlagged !== bFlagged) return aFlagged - bFlagged;

      const aConf = qa.progress.confidence ?? 4;
      const bConf = qb.progress.confidence ?? 4;
      if (aConf !== bConf) return aConf - bConf;

      const aTime = qa.progress.lastPracticedAt ?? qa.progress.solvedAt ?? "";
      const bTime = qb.progress.lastPracticedAt ?? qb.progress.solvedAt ?? "";
      if (aTime !== bTime) return aTime.localeCompare(bTime);

      return qa.order_index - qb.order_index;
    }

    if (a.bucket === "study_concept_first") {
      if (qa.is_foundational !== qb.is_foundational) {
        return qa.is_foundational ? -1 : 1;
      }
      const diffDelta =
        DIFFICULTY_WEIGHT[qa.difficulty] - DIFFICULTY_WEIGHT[qb.difficulty];
      if (diffDelta !== 0) return diffDelta;
    }

    return qa.order_index - qb.order_index;
  });
}

/**
 * Recommends the single highest-impact next action (concept or question)
 * guided by understood concepts first, then the recommended next topic.
 */
export function computeRecommendedNextAction(
  stages: StageWithDetails[],
  todayIso: string = getTodayIsoDate(),
  profile?: Pick<
    ProfileRow,
    "experience_level" | "daily_goal_minutes" | "weekly_question_target"
  > | null
): RecommendedNextAction {
  const recommendedQueue = computeRecommendedQuestions(stages, todayIso, profile);
  const readyQuestionEntry = recommendedQueue.find(
    (entry) =>
      entry.bucket === "understood_foundational" ||
      entry.bucket === "understood_next_pattern"
  );
  if (readyQuestionEntry) {
    const q = readyQuestionEntry.question;
    return {
      kind: "question",
      title: `#${q.leetcode_number} ${q.title}`,
      subtitle: `${readyQuestionEntry.priorityReason} ${q.why_recommended}`,
      href: `/questions?highlight=${q.slug}`,
      stageSlug: q.stageSlug,
      stageTitle: q.stageTitle,
      stageOrderIndex: q.stageOrderIndex,
      difficulty: q.difficulty,
      leetcodeNumber: q.leetcode_number,
      estimatedMinutes: q.estimated_minutes,
    };
  }

  const recommendedTopic = computeRecommendedNextTopic(stages, profile);
  const targetStages = recommendedTopic
    ? [
        ...stages.filter((s) => s.slug === recommendedTopic.slug),
        ...stages.filter((s) => s.slug !== recommendedTopic.slug),
      ]
    : stages;

  for (const stage of targetStages) {
    if (stage.stats.stageStatus === "completed") continue;

    const nextConcept = stage.concepts.find(
      (c) => c.progress.status !== "completed"
    );
    if (nextConcept) {
      return {
        kind: "concept",
        title: nextConcept.title,
        subtitle: `Topic ${stage.order_index} (${stage.title}): learn the mental model first before solving problems.`,
        href: `/concepts/${nextConcept.slug}`,
        stageSlug: stage.slug,
        stageTitle: stage.title,
        stageOrderIndex: stage.order_index,
        estimatedMinutes: nextConcept.read_time_minutes,
      };
    }

    const nextQuestion = stage.questions.find(
      (q) => q.progress.status === "todo" || q.progress.status === "attempted"
    );
    if (nextQuestion) {
      return {
        kind: "question",
        title: `#${nextQuestion.leetcode_number} ${nextQuestion.title}`,
        subtitle: nextQuestion.why_recommended,
        href: `/questions?highlight=${nextQuestion.slug}`,
        stageSlug: stage.slug,
        stageTitle: stage.title,
        stageOrderIndex: stage.order_index,
        difficulty: nextQuestion.difficulty,
        leetcodeNumber: nextQuestion.leetcode_number,
        estimatedMinutes: nextQuestion.estimated_minutes,
      };
    }
  }

  const revisionEntry = recommendedQueue.find(
    (entry) => entry.bucket === "needs_revision"
  );
  if (revisionEntry) {
    const reviewCandidate = revisionEntry.question;
    return {
      kind: "review",
      title: `Review #${reviewCandidate.leetcode_number} ${reviewCandidate.title}`,
      subtitle:
        "Flagged for spaced repetition—solve it cleanly without hints to lock in the pattern.",
      href: `/questions?highlight=${reviewCandidate.slug}`,
      stageSlug: reviewCandidate.stageSlug,
      stageTitle: reviewCandidate.stageTitle,
      stageOrderIndex: reviewCandidate.stageOrderIndex,
      difficulty: reviewCandidate.difficulty,
      leetcodeNumber: reviewCandidate.leetcode_number,
      estimatedMinutes: reviewCandidate.estimated_minutes,
    };
  }

  return {
    kind: "completed",
    title: "All 19 Roadmap Topics Completed",
    subtitle:
      "You have finished every topic, concept, and recommended problem. Revisit review items or deepen advanced patterns.",
    href: "/progress",
  };
}

export function computeProgressAnalytics(
  stages: StageWithDetails[],
  activityLogs: StudyActivityLogRow[],
  profile: Pick<
    ProfileRow,
    "daily_goal_minutes" | "weekly_question_target" | "current_streak" | "longest_streak"
  > | null,
  todayIso: string = getTodayIsoDate()
): ProgressAnalytics {
  const concepts = stages.flatMap((s) => s.concepts);
  const questions = stages.flatMap((s) => s.questions);

  const completedTopics = stages.filter(
    (s) => s.stats.stageStatus === "completed"
  ).length;
  const inProgressTopics = stages.filter(
    (s) => s.stats.stageStatus === "in_progress"
  ).length;

  const completedConcepts = concepts.filter(
    (c) => c.progress.status === "completed"
  ).length;
  const inProgressConcepts = concepts.filter(
    (c) => c.progress.status === "in_progress"
  ).length;

  const solvedQuestions = questions.filter(
    (q) => q.progress.status === "solved"
  ).length;
  const attemptedQuestions = questions.filter(
    (q) => q.progress.status === "attempted"
  ).length;
  const reviewQuestions = questions.filter(
    (q) => q.progress.status === "review"
  ).length;

  const totalItems = concepts.length + questions.length;
  const completedItems = completedConcepts + solvedQuestions;
  const overallCompletionPercent =
    totalItems > 0 ? Math.round((completedItems / totalItems) * 100) : 0;

  const totalMinutesPracticed = questions.reduce(
    (acc, q) => acc + (q.progress.timeSpentMinutes ?? 0),
    0
  );

  const difficultyBreakdown = {
    easy: {
      solved: questions.filter(
        (q) => q.difficulty === "easy" && q.progress.status === "solved"
      ).length,
      total: questions.filter((q) => q.difficulty === "easy").length,
    },
    medium: {
      solved: questions.filter(
        (q) => q.difficulty === "medium" && q.progress.status === "solved"
      ).length,
      total: questions.filter((q) => q.difficulty === "medium").length,
    },
    hard: {
      solved: questions.filter(
        (q) => q.difficulty === "hard" && q.progress.status === "solved"
      ).length,
      total: questions.filter((q) => q.difficulty === "hard").length,
    },
  };

  const todayDay =
    parseIsoDateToDayNumber(todayIso) ?? parseIsoDateToDayNumber(getTodayIsoDate())!;
  const weekStartDay = todayDay - 6;

  const dayStats = new Map<string, { count: number; minutes: number }>();
  let weeklyMinutesPracticed = 0;
  let todayMinutesPracticed = 0;
  const weeklySolvedEntities = new Set<string>();

  for (const log of activityLogs) {
    const existing = dayStats.get(log.activity_date) ?? { count: 0, minutes: 0 };
    existing.count += 1;
    existing.minutes += log.minutes_spent;
    dayStats.set(log.activity_date, existing);

    const logDay = parseIsoDateToDayNumber(log.activity_date);
    if (logDay !== null && logDay >= weekStartDay && logDay <= todayDay) {
      weeklyMinutesPracticed += log.minutes_spent;
      if (log.activity_type === "question_solved") {
        weeklySolvedEntities.add(log.entity_id);
      }
      if (logDay === todayDay) {
        todayMinutesPracticed += log.minutes_spent;
      }
    }
  }

  const activityHeatmap: Array<{ date: string; count: number; minutes: number }> = [];
  for (let d = todayDay - 69; d <= todayDay; d++) {
    const date = dayNumberToIsoDate(d);
    const stat = dayStats.get(date) ?? { count: 0, minutes: 0 };
    activityHeatmap.push({ date, count: stat.count, minutes: stat.minutes });
  }

  return {
    totalTopics: stages.length,
    completedTopics,
    inProgressTopics,
    totalConcepts: concepts.length,
    completedConcepts,
    inProgressConcepts,
    totalQuestions: questions.length,
    solvedQuestions,
    attemptedQuestions,
    reviewQuestions,
    overallCompletionPercent,
    totalMinutesPracticed,
    weeklySolvedCount: weeklySolvedEntities.size,
    weeklyMinutesPracticed,
    weeklyQuestionTarget: profile?.weekly_question_target ?? 5,
    dailyGoalMinutes: profile?.daily_goal_minutes ?? 45,
    todayMinutesPracticed,
    currentStreak: profile?.current_streak ?? 0,
    longestStreak: profile?.longest_streak ?? 0,
    difficultyBreakdown,
    activityHeatmap,
    recentActivities: activityLogs.slice(0, 12),
  };
}

/**
 * Computes personalized Dashboard workflow guidance across:
 * 1. Read the recommended concept
 * 2. Mark it as understood
 * 3. Solve the recommended questions on LeetCode
 * 4. Check completed questions
 * 5. Continue to the next concept
 */
export function computeDashboardGuidance(
  stages: StageWithDetails[],
  analytics: Pick<
    ProgressAnalytics,
    | "completedConcepts"
    | "inProgressConcepts"
    | "solvedQuestions"
    | "attemptedQuestions"
  >,
  todayIso: string = getTodayIsoDate(),
  profile?: Pick<
    ProfileRow,
    "experience_level" | "daily_goal_minutes" | "weekly_question_target"
  > | null
): DashboardGuidance {
  const allConcepts = stages.flatMap((s) => s.concepts);
  const allQuestions = stages.flatMap((s) => s.questions);
  const recommendedTopic = computeRecommendedNextTopic(stages, profile);
  const recommendedQueue = computeRecommendedQuestions(stages, todayIso, profile);

  const recommendedNextQuestion =
    recommendedQueue.find((e) => e.bucket !== "completed") ??
    recommendedQueue[0] ??
    null;

  const targetTopicConcepts = recommendedTopic
    ? stages.find((s) => s.slug === recommendedTopic.slug)?.concepts ?? []
    : [];
  const recommendedNextConcept =
    targetTopicConcepts.find((c) => c.progress.status === "in_progress") ??
    targetTopicConcepts.find((c) => c.progress.status !== "completed") ??
    allConcepts.find((c) => c.progress.status === "in_progress") ??
    allConcepts.find((c) => c.progress.status !== "completed") ??
    null;

  const learnerStage: LearnerStage =
    analytics.completedConcepts === 0 &&
    analytics.inProgressConcepts === 0 &&
    analytics.solvedQuestions === 0 &&
    analytics.attemptedQuestions === 0
      ? "new"
      : analytics.solvedQuestions >= 20 || analytics.completedConcepts >= 8
        ? "experienced"
        : "building";

  const sortConceptQuestions = (conceptId: string) =>
    allQuestions
      .filter((q) => q.concept_id === conceptId)
      .sort((a, b) => {
        if (a.is_foundational !== b.is_foundational) {
          return a.is_foundational ? -1 : 1;
        }
        const diffDelta =
          DIFFICULTY_WEIGHT[a.difficulty] - DIFFICULTY_WEIGHT[b.difficulty];
        return diffDelta !== 0 ? diffDelta : a.order_index - b.order_index;
      });

  const completedWithPendingQuestions = allConcepts
    .filter((c) => c.progress.status === "completed")
    .filter((c) => {
      const qs = allQuestions.filter((q) => q.concept_id === c.id);
      return qs.some((q) => q.progress.status !== "solved");
    })
    .sort((a, b) => {
      const aTime = a.progress.completedAt ?? "";
      const bTime = b.progress.completedAt ?? "";
      if (aTime !== bTime) return bTime.localeCompare(aTime);
      return a.order_index - b.order_index;
    })[0];

  const inProgressConcept =
    allConcepts.find((c) => c.progress.status === "in_progress") ?? null;

  const completedWithAllSolved = allConcepts
    .filter((c) => c.progress.status === "completed")
    .filter((c) => {
      const qs = allQuestions.filter((q) => q.concept_id === c.id);
      return qs.length > 0 && qs.every((q) => q.progress.status === "solved");
    })
    .at(-1);

  let workflowFocusConcept: ConceptWithProgress | null = null;
  let workflowNextConcept: ConceptWithProgress | null = null;
  let workflowQuestions: QuestionWithProgress[] = [];
  let workflowStep: 1 | 2 | 3 | 4 | 5 = 1;

  if (completedWithPendingQuestions) {
    workflowFocusConcept = completedWithPendingQuestions;
    workflowNextConcept = recommendedNextConcept;
    workflowQuestions = sortConceptQuestions(workflowFocusConcept.id);
    const hasPartialProgress = workflowQuestions.some(
      (q) => q.progress.status === "solved" || q.progress.status === "attempted"
    );
    workflowStep = hasPartialProgress ? 4 : 3;
  } else if (inProgressConcept) {
    workflowFocusConcept = inProgressConcept;
    workflowNextConcept =
      allConcepts.find(
        (c) =>
          c.id !== inProgressConcept.id && c.progress.status !== "completed"
      ) ?? null;
    workflowQuestions = sortConceptQuestions(inProgressConcept.id);
    workflowStep = 2;
  } else if (completedWithAllSolved && recommendedNextConcept) {
    workflowFocusConcept = completedWithAllSolved;
    workflowNextConcept = recommendedNextConcept;
    workflowQuestions = sortConceptQuestions(completedWithAllSolved.id);
    workflowStep = 5;
  } else if (recommendedNextConcept) {
    workflowFocusConcept = recommendedNextConcept;
    workflowNextConcept =
      allConcepts.find(
        (c) =>
          c.id !== recommendedNextConcept.id && c.progress.status !== "completed"
      ) ?? null;
    workflowQuestions = sortConceptQuestions(recommendedNextConcept.id);
    workflowStep = 1;
  } else {
    workflowFocusConcept = allConcepts[allConcepts.length - 1] ?? null;
    workflowQuestions = workflowFocusConcept
      ? sortConceptQuestions(workflowFocusConcept.id)
      : [];
    workflowStep = 5;
  }

  const activeQuestionEntry =
    allQuestions.find((q) => q.progress.status === "attempted") ??
    allQuestions.find((q) => q.progress.status === "review") ??
    null;

  let continueLearning: DashboardGuidance["continueLearning"];
  if (inProgressConcept) {
    continueLearning = {
      kind: "concept",
      title: inProgressConcept.title,
      subtitle:
        "Pick up where you left off in this lesson and mark it as understood once clear.",
      href: `/concepts/${inProgressConcept.slug}`,
      stageTitle: inProgressConcept.stageTitle,
      statusLabel: "In Progress",
      estimateMinutes: inProgressConcept.read_time_minutes,
    };
  } else if (activeQuestionEntry) {
    continueLearning = {
      kind: "question",
      title: `#${activeQuestionEntry.leetcode_number} ${activeQuestionEntry.title}`,
      subtitle:
        activeQuestionEntry.progress.status === "review"
          ? "You marked this problem for revision—re-solve it on LeetCode and check it complete."
          : "You started this problem—finish it on LeetCode and check it complete.",
      href: `/questions?highlight=${activeQuestionEntry.slug}`,
      stageTitle: activeQuestionEntry.stageTitle,
      statusLabel:
        activeQuestionEntry.progress.status === "review"
          ? "Marked for Revision"
          : "Attempted",
      estimateMinutes: activeQuestionEntry.estimated_minutes,
    };
  } else if (
    recommendedNextQuestion &&
    (recommendedNextQuestion.bucket === "understood_foundational" ||
      recommendedNextQuestion.bucket === "understood_next_pattern")
  ) {
    const q = recommendedNextQuestion.question;
    continueLearning = {
      kind: "question",
      title: `#${q.leetcode_number} ${q.title}`,
      subtitle: recommendedNextQuestion.priorityReason,
      href: `/questions?highlight=${q.slug}`,
      stageTitle: q.stageTitle,
      statusLabel: "Ready from Understood Concept",
      estimateMinutes: q.estimated_minutes,
    };
  } else if (recommendedNextConcept) {
    continueLearning = {
      kind: "concept",
      title: recommendedNextConcept.title,
      subtitle:
        learnerStage === "new"
          ? "Your starting lesson: build core intuition before solving your first easy LeetCode problems."
          : recommendedNextConcept.summary,
      href: `/concepts/${recommendedNextConcept.slug}`,
      stageTitle: recommendedNextConcept.stageTitle,
      statusLabel: learnerStage === "new" ? "Start Here" : "Recommended Next",
      estimateMinutes: recommendedNextConcept.read_time_minutes,
    };
  } else {
    continueLearning = {
      kind: "completed",
      title: "Full Roadmap Completed",
      subtitle:
        "All 19 topics, 26 concepts, and 166 LeetCode problems completed. Keep practicing review items anytime.",
      href: "/progress",
      statusLabel: "Completed",
    };
  }

  return {
    learnerStage,
    continueLearning,
    recommendedNextConcept,
    recommendedNextQuestion,
    workflowFocusConcept,
    workflowNextConcept,
    workflowQuestions,
    workflowStep,
  };
}
