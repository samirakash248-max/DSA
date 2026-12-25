"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useMemo, useState } from "react";
import {
  AlertCircle,
  ArrowRight,
  Award,
  BarChart3,
  Bookmark,
  BookOpen,
  Clock,
  Compass,
  ExternalLink,
  Flame,
  History,
  ListChecks,
  NotebookPen,
  PlayCircle,
  RotateCcw,
  Sparkles,
  Target,
} from "lucide-react";
import { QuestionPracticeDialog } from "@/components/questions/QuestionPracticeDialog";
import { ProgressBar } from "@/components/ui/ProgressBar";
import {
  ConceptStatusBadge,
  DifficultyBadge,
  QuestionStatusBadge,
} from "@/components/ui/StatusBadges";
import {
  computeDashboardGuidance,
  computeProgressAnalytics,
} from "@/lib/domain/progress";
import type { RoadmapPayload } from "@/lib/services/dsa-service";
import type {
  ActivityType,
  QuestionStatus,
  QuestionWithProgress,
} from "@/types/database";

const ACTIVITY_LABELS: Record<ActivityType, string> = {
  concept_completed: "Concept understood",
  concept_started: "Started reading lesson",
  question_solved: "Completed problem",
  question_attempted: "Practiced problem",
  question_review: "Marked for revision",
  topic_started: "Started topic",
  topic_completed: "Completed topic",
};

const WORKFLOW_STEPS = [
  { step: 1, label: "Read the recommended concept" },
  { step: 2, label: "Mark it as understood" },
  { step: 3, label: "Solve recommended questions on LeetCode" },
  { step: 4, label: "Check completed questions" },
  { step: 5, label: "Continue to the next concept" },
] as const;

export function DashboardView({ data }: { data: RoadmapPayload }) {
  const router = useRouter();
  const [statusOverrides, setStatusOverrides] = useState<
    Record<string, QuestionStatus>
  >({});
  const [bookmarkOverrides, setBookmarkOverrides] = useState<
    Record<string, boolean>
  >({});
  const [savingIds, setSavingIds] = useState<Record<string, boolean>>({});
  const [actionError, setActionError] = useState<string | null>(null);
  const [activeQuestionId, setActiveQuestionId] = useState<string | null>(null);

  const effectiveStages = useMemo(() => {
    const hasStatus = Object.keys(statusOverrides).length > 0;
    const hasBm = Object.keys(bookmarkOverrides).length > 0;
    if (!hasStatus && !hasBm) return data.stages;
    return data.stages.map((stage) => {
      const updatedQuestions = stage.questions.map((q) => ({
        ...q,
        progress: {
          ...q.progress,
          status: statusOverrides[q.id] ?? q.progress.status,
          bookmarked: bookmarkOverrides[q.id] ?? q.progress.bookmarked,
        },
      }));
      const solvedQuestions = updatedQuestions.filter(
        (q) => q.progress.status === "solved"
      ).length;
      const attemptedOrReviewQuestions = updatedQuestions.filter(
        (q) => q.progress.status === "attempted" || q.progress.status === "review"
      ).length;
      return {
        ...stage,
        questions: updatedQuestions,
        stats: {
          ...stage.stats,
          solvedQuestions,
          attemptedOrReviewQuestions,
        },
      };
    });
  }, [data.stages, statusOverrides, bookmarkOverrides]);

  const effectiveAnalytics = useMemo(() => {
    if (
      Object.keys(statusOverrides).length === 0 &&
      Object.keys(bookmarkOverrides).length === 0
    ) {
      return data.analytics;
    }
    const lastDate =
      data.analytics.activityHeatmap[data.analytics.activityHeatmap.length - 1]
        ?.date ?? "2026-12-19";
    return computeProgressAnalytics(
      effectiveStages,
      data.analytics.recentActivities,
      data.profile,
      lastDate
    );
  }, [
    effectiveStages,
    data.analytics,
    data.profile,
    statusOverrides,
    bookmarkOverrides,
  ]);

  const guidance = useMemo(() => {
    if (
      Object.keys(statusOverrides).length === 0 &&
      Object.keys(bookmarkOverrides).length === 0
    ) {
      return data.dashboardGuidance;
    }
    const lastDate =
      data.analytics.activityHeatmap[data.analytics.activityHeatmap.length - 1]
        ?.date ?? "2026-12-19";
    return computeDashboardGuidance(
      effectiveStages,
      effectiveAnalytics,
      lastDate
    );
  }, [
    effectiveStages,
    effectiveAnalytics,
    data.dashboardGuidance,
    data.analytics.activityHeatmap,
    statusOverrides,
    bookmarkOverrides,
  ]);

  const allQuestions = useMemo(
    () => effectiveStages.flatMap((s) => s.questions),
    [effectiveStages]
  );

  const activeQuestion = useMemo(
    () =>
      activeQuestionId
        ? allQuestions.find((q) => q.id === activeQuestionId) ?? null
        : null,
    [allQuestions, activeQuestionId]
  );

  const firstName =
    data.profile?.full_name?.trim().split(/\s+/)[0] ||
    data.user?.email?.split("@")[0] ||
    "Learner";

  const activeStage =
    effectiveStages.find((s) => s.stats.stageStatus !== "completed") ??
    effectiveStages[effectiveStages.length - 1];

  const reviewQueue = useMemo(
    () =>
      allQuestions
        .filter(
          (q) =>
            q.progress.status === "review" ||
            (q.progress.confidence !== null && q.progress.confidence <= 2)
        )
        .slice(0, 5),
    [allQuestions]
  );

  const bookmarkedQuestions = useMemo(
    () => allQuestions.filter((q) => q.progress.bookmarked).slice(0, 5),
    [allQuestions]
  );

  const weeklyDays = effectiveAnalytics.activityHeatmap.slice(-7);
  const maxWeeklyMinutes = Math.max(
    effectiveAnalytics.dailyGoalMinutes || 30,
    ...weeklyDays.map((d) => d.minutes),
    1
  );

  async function patchQuestion(
    question: QuestionWithProgress,
    patch: { status?: QuestionStatus; bookmarked?: boolean }
  ) {
    if (!data.authenticated) {
      setActionError(
        `Sign in to save progress, bookmarks, or notes for #${question.leetcode_number} ${question.title}.`
      );
      return;
    }

    const prevStatus = question.progress.status;
    const prevBookmark = question.progress.bookmarked;

    setActionError(null);
    setSavingIds((prev) => ({ ...prev, [question.id]: true }));
    if (patch.status !== undefined) {
      setStatusOverrides((prev) => ({ ...prev, [question.id]: patch.status! }));
    }
    if (patch.bookmarked !== undefined) {
      setBookmarkOverrides((prev) => ({
        ...prev,
        [question.id]: patch.bookmarked!,
      }));
    }

    try {
      const res = await fetch(`/api/questions/${question.id}/progress`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(patch),
      });
      const resJson = await res.json();
      if (!res.ok) {
        if (patch.status !== undefined) {
          setStatusOverrides((prev) => ({ ...prev, [question.id]: prevStatus }));
        }
        if (patch.bookmarked !== undefined) {
          setBookmarkOverrides((prev) => ({
            ...prev,
            [question.id]: prevBookmark,
          }));
        }
        setActionError(resJson?.error ?? "Unable to save question update.");
        return;
      }
      router.refresh();
    } catch {
      if (patch.status !== undefined) {
        setStatusOverrides((prev) => ({ ...prev, [question.id]: prevStatus }));
      }
      if (patch.bookmarked !== undefined) {
        setBookmarkOverrides((prev) => ({
          ...prev,
          [question.id]: prevBookmark,
        }));
      }
      setActionError("Network error while saving question progress.");
    } finally {
      setSavingIds((prev) => {
        const next = { ...prev };
        delete next[question.id];
        return next;
      });
    }
  }

  const nextConcept = guidance.recommendedNextConcept;
  const nextQuestionEntry = guidance.recommendedNextQuestion;
  const focusConcept = guidance.workflowFocusConcept;

  return (
    <div className="min-w-0 space-y-8">
      {/* Header & Quick Navigation */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <p className="text-xs font-semibold uppercase tracking-wider text-brand">
            Study Workspace
          </p>
          <h1 className="mt-0.5 text-2xl font-bold tracking-tight text-ink sm:text-3xl">
            Welcome back, {firstName}
          </h1>
          <p className="dsa-prose mt-1 text-sm text-ink-muted">
            {guidance.learnerStage === "new"
              ? "Start with Fundamentals, understand each concept before coding, and check problems off as you solve them on LeetCode."
              : guidance.learnerStage === "experienced"
                ? "Pick up your highest-priority pattern challenges, clear revision items, or jump to any roadmap node."
                : "Follow the quiet study loop below: read the next concept, mark it understood, and solve the linked drills."}
          </p>
        </div>

        <div className="flex flex-wrap items-center gap-2">
          <Link
            href="/roadmap"
            className="inline-flex min-h-10 items-center gap-1.5 rounded-lg border border-line bg-surface px-3.5 text-sm font-semibold text-ink hover:bg-elevated"
          >
            <span>DSA Roadmap</span>
            <ArrowRight className="h-4 w-4" aria-hidden="true" />
          </Link>
          <Link
            href="/progress"
            className="inline-flex min-h-10 items-center gap-1.5 rounded-lg border border-line bg-surface px-3.5 text-sm font-semibold text-ink hover:bg-elevated"
          >
            <BarChart3 className="h-4 w-4 text-brand" aria-hidden="true" />
            <span>Progress Charts</span>
          </Link>
        </div>
      </div>

      {/* Inline Action Error Alert */}
      {actionError ? (
        <div
          role="alert"
          className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-danger/40 bg-danger-soft px-4 py-3 text-sm text-danger"
        >
          <div className="flex items-center gap-2">
            <AlertCircle className="h-4 w-4 shrink-0" aria-hidden="true" />
            <span>{actionError}</span>
          </div>
          {!data.authenticated ? (
            <Link
              href="/auth/signin"
              className="inline-flex min-h-9 items-center rounded-lg bg-brand px-3 text-xs font-semibold text-brand-ink hover:bg-brand-hover"
            >
              Sign in
            </Link>
          ) : null}
        </div>
      ) : null}

      {/* Hero: Immediate Next Step + 5-Step Guided Study Loop */}
      <section
        aria-labelledby="continue-learning-heading"
        className="dsa-card overflow-hidden rounded-2xl border-brand/30"
      >
        <div className="border-b border-line bg-brand-soft/60 p-6">
          <div className="flex flex-col gap-5 lg:flex-row lg:items-center lg:justify-between">
            <div className="space-y-2.5">
              <div className="inline-flex items-center gap-1.5 rounded-full border border-brand/30 bg-surface px-3 py-1 text-xs font-semibold text-brand">
                <PlayCircle className="h-3.5 w-3.5" aria-hidden="true" />
                <span>
                  Continue Learning · {guidance.continueLearning.statusLabel}
                </span>
              </div>
              <h2
                id="continue-learning-heading"
                className="text-xl font-bold tracking-tight text-ink sm:text-2xl"
              >
                {guidance.continueLearning.title}
              </h2>
              <p className="dsa-prose text-sm leading-relaxed text-ink-secondary">
                {guidance.continueLearning.subtitle}
              </p>
              <div className="flex flex-wrap items-center gap-2 pt-0.5 text-xs text-ink-muted">
                {guidance.continueLearning.stageTitle ? (
                  <span className="rounded-md border border-line bg-surface px-2.5 py-1 font-medium text-ink-secondary">
                    {guidance.continueLearning.stageTitle}
                  </span>
                ) : null}
                {guidance.continueLearning.estimateMinutes ? (
                  <span className="inline-flex items-center gap-1 rounded-md border border-line bg-surface px-2.5 py-1 font-mono tabular-nums">
                    <Clock className="h-3.5 w-3.5" aria-hidden="true" />
                    ~{guidance.continueLearning.estimateMinutes} min
                  </span>
                ) : null}
              </div>
            </div>

            <div className="flex shrink-0 flex-wrap items-center gap-3">
              {guidance.workflowStep === 5 && guidance.workflowNextConcept ? (
                <Link
                  href={`/concepts/${guidance.workflowNextConcept.slug}`}
                  className="inline-flex min-h-11 items-center gap-2 rounded-xl bg-brand px-5 py-2.5 text-sm font-semibold text-brand-ink shadow-sm hover:bg-brand-hover"
                >
                  <span>
                    Continue to Next Concept:{" "}
                    {guidance.workflowNextConcept.title}
                  </span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </Link>
              ) : (
                <Link
                  href={guidance.continueLearning.href}
                  className="inline-flex min-h-11 items-center gap-2 rounded-xl bg-brand px-5 py-2.5 text-sm font-semibold text-brand-ink shadow-sm hover:bg-brand-hover"
                >
                  <span>
                    {guidance.continueLearning.kind === "concept"
                      ? "Open Lesson"
                      : guidance.continueLearning.kind === "question"
                        ? "Open Problem"
                        : "View Progress"}
                  </span>
                  <ArrowRight className="h-4 w-4" aria-hidden="true" />
                </Link>
              )}
            </div>
          </div>
        </div>

        {/* 5-Step Guided Study Cycle */}
        <div className="bg-surface p-6 space-y-4">
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h3 className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-ink-muted">
              <Compass className="h-3.5 w-3.5 text-brand" aria-hidden="true" />
              <span>Your Guided Study Loop</span>
            </h3>
            {focusConcept ? (
              <span className="text-xs font-medium text-ink-secondary">
                Active focus:{" "}
                <Link
                  href={`/concepts/${focusConcept.slug}`}
                  className="font-semibold text-brand hover:underline"
                >
                  {focusConcept.title}
                </Link>
              </span>
            ) : null}
          </div>

          <ol className="grid gap-2.5 sm:grid-cols-5">
            {WORKFLOW_STEPS.map((item) => {
              const isDone = item.step < guidance.workflowStep;
              const isActive = item.step === guidance.workflowStep;
              return (
                <li
                  key={item.step}
                  aria-current={isActive ? "step" : undefined}
                  className={`flex items-start gap-2.5 rounded-xl border p-3 text-xs ${
                    isActive
                      ? "border-brand bg-brand-soft/75 font-semibold text-ink"
                      : isDone
                        ? "border-success/25 bg-success-soft/70 text-success"
                        : "border-line bg-elevated/60 text-ink-muted"
                  }`}
                >
                  <span
                    className={`inline-flex h-5 w-5 shrink-0 items-center justify-center rounded-full font-mono text-[11px] font-bold ${
                      isActive
                        ? "bg-brand text-brand-ink"
                        : isDone
                          ? "bg-success text-brand-ink"
                          : "bg-subtle text-ink-secondary"
                    }`}
                  >
                    {isDone ? "✓" : item.step}
                  </span>
                  <span className="leading-snug">{item.label}</span>
                </li>
              );
            })}
          </ol>

          {/* Associated Practice Checklist for Steps 3 & 4 */}
          {guidance.workflowQuestions.length > 0 ? (
            <div className="space-y-2.5 border-t border-line pt-4">
              <div className="flex flex-wrap items-center justify-between gap-2">
                <p className="text-xs font-semibold text-ink-secondary">
                  Practice questions for {focusConcept?.title ?? "current lesson"}{" "}
                  (solve on LeetCode, then check complete):
                </p>
                {guidance.workflowNextConcept && guidance.workflowStep >= 3 ? (
                  <Link
                    href={`/concepts/${guidance.workflowNextConcept.slug}`}
                    className="inline-flex items-center gap-1 text-xs font-semibold text-brand hover:underline"
                  >
                    <span>Next: {guidance.workflowNextConcept.title}</span>
                    <ArrowRight className="h-3 w-3" aria-hidden="true" />
                  </Link>
                ) : null}
              </div>

              <ul className="grid grid-cols-1 gap-2 md:grid-cols-2">
                {guidance.workflowQuestions.slice(0, 4).map((q) => {
                  const isSolved = q.progress.status === "solved";
                  const isSaving = Boolean(savingIds[q.id]);
                  return (
                    <li
                      key={q.id}
                      className="min-w-0 flex flex-wrap items-center justify-between gap-2 rounded-xl border border-line bg-elevated/65 px-3 py-2 sm:flex-nowrap"
                    >
                      <label className="flex min-w-0 min-h-10 cursor-pointer items-center gap-2.5 text-xs">
                        <input
                          type="checkbox"
                          checked={isSolved}
                          disabled={isSaving}
                          aria-label={`Mark #${q.leetcode_number} ${q.title} as completed`}
                          onChange={(e) =>
                            patchQuestion(q, {
                              status: e.target.checked ? "solved" : "todo",
                            })
                          }
                          className="h-4 w-4 shrink-0 cursor-pointer rounded"
                        />
                        <span
                          className={`truncate font-medium ${
                            isSolved
                              ? "line-through text-ink-muted"
                              : "text-ink"
                          }`}
                        >
                          <span className="font-mono text-ink-muted">
                            #{q.leetcode_number}
                          </span>{" "}
                          {q.title}
                        </span>
                      </label>

                      <div className="flex shrink-0 items-center gap-1">
                        <a
                          href={q.leetcode_url}
                          target="_blank"
                          rel="noopener noreferrer"
                          aria-label={`Open ${q.title} on LeetCode`}
                          className="inline-flex min-h-8 items-center gap-1 rounded-md border border-line bg-surface px-2.5 text-[11px] font-medium text-ink-secondary hover:border-brand hover:text-ink"
                        >
                          <span>Solve</span>
                          <ExternalLink className="h-3 w-3" aria-hidden="true" />
                        </a>
                        <button
                          type="button"
                          onClick={() => setActiveQuestionId(q.id)}
                          aria-label={`Add note or mark revision for ${q.title}`}
                          className="inline-flex min-h-8 items-center rounded-md border border-line bg-surface px-2.5 text-[11px] font-medium text-ink-secondary hover:border-brand hover:text-ink cursor-pointer"
                        >
                          Note
                        </button>
                      </div>
                    </li>
                  );
                })}
              </ul>
            </div>
          ) : null}
        </div>
      </section>

      {/* Recommended Next Concept & Recommended Next Question */}
      <div className="grid gap-6 lg:grid-cols-2">
        <section
          aria-labelledby="rec-concept-heading"
          className="flex flex-col justify-between gap-4 rounded-2xl border border-line bg-surface p-6"
        >
          <div className="space-y-2.5">
            <div className="flex items-center justify-between gap-2">
              <span className="inline-flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-brand">
                <BookOpen className="h-4 w-4" aria-hidden="true" />
                <span>Recommended Next Concept</span>
              </span>
              {nextConcept ? (
                <ConceptStatusBadge status={nextConcept.progress.status} />
              ) : null}
            </div>

            {nextConcept ? (
              <>
                <h2
                  id="rec-concept-heading"
                  className="text-lg font-bold text-ink"
                >
                  {nextConcept.title}
                </h2>
                <p className="text-sm text-ink-secondary">
                  {nextConcept.summary}
                </p>
                <div className="flex flex-wrap items-center gap-2 text-xs text-ink-muted">
                  <span className="rounded bg-elevated px-2 py-0.5 font-medium text-ink-secondary">
                    Topic {nextConcept.stageOrderIndex}:{" "}
                    {nextConcept.stageTitle}
                  </span>
                  <span className="font-mono">
                    {nextConcept.read_time_minutes} min ·{" "}
                    {nextConcept.time_complexity}
                  </span>
                </div>
              </>
            ) : (
              <>
                <h2
                  id="rec-concept-heading"
                  className="text-lg font-bold text-ink"
                >
                  All {data.analytics.totalConcepts} Concept Lessons Understood
                </h2>
                <p className="text-sm text-ink-muted">
                  Every lesson in the Concepts Library is marked understood.
                  Revisit any guide anytime for interview refreshers.
                </p>
              </>
            )}
          </div>

          <div>
            {nextConcept ? (
              <Link
                href={`/concepts/${nextConcept.slug}`}
                className="inline-flex min-h-10 items-center gap-2 rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
              >
                <span>
                  {nextConcept.progress.status === "in_progress"
                    ? "Resume Concept Lesson"
                    : "Study Concept Lesson"}
                </span>
                <ArrowRight className="h-4 w-4" aria-hidden="true" />
              </Link>
            ) : (
              <Link
                href="/concepts"
                className="inline-flex min-h-10 items-center gap-2 rounded-lg border border-line bg-elevated px-4 text-sm font-semibold text-ink hover:border-brand"
              >
                <span>Browse Concepts Library</span>
                <ArrowRight className="h-4 w-4" aria-hidden="true" />
              </Link>
            )}
          </div>
        </section>

        <section
          aria-labelledby="rec-question-heading"
          className="flex flex-col justify-between gap-4 rounded-2xl border border-line bg-surface p-6"
        >
          {nextQuestionEntry ? (
            <>
              <div className="space-y-2.5">
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <span className="inline-flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-brand">
                    <Sparkles className="h-4 w-4" aria-hidden="true" />
                    <span>Recommended Next Question</span>
                  </span>
                  <DifficultyBadge
                    difficulty={nextQuestionEntry.question.difficulty}
                  />
                </div>

                <h2
                  id="rec-question-heading"
                  className="text-lg font-bold text-ink"
                >
                  #{nextQuestionEntry.question.leetcode_number}{" "}
                  {nextQuestionEntry.question.title}
                </h2>
                <p className="text-sm text-ink-secondary">
                  {nextQuestionEntry.priorityReason}{" "}
                  {nextQuestionEntry.question.why_recommended}
                </p>

                <div className="flex flex-wrap items-center gap-1.5 text-xs">
                  <span className="rounded border border-line bg-elevated px-2 py-0.5 font-medium text-ink-secondary">
                    {nextQuestionEntry.question.pattern_name}
                  </span>
                  {nextQuestionEntry.question.additional_patterns
                    .slice(0, 2)
                    .map((pat) => (
                      <span
                        key={pat}
                        className="rounded bg-subtle px-2 py-0.5 text-ink-muted"
                      >
                        {pat}
                      </span>
                    ))}
                </div>
              </div>

              <div className="flex flex-wrap items-center justify-between gap-2 border-t border-line pt-3">
                <label className="inline-flex min-h-10 cursor-pointer items-center gap-2 text-xs font-semibold text-ink">
                  <input
                    type="checkbox"
                    checked={
                      nextQuestionEntry.question.progress.status === "solved"
                    }
                    disabled={Boolean(savingIds[nextQuestionEntry.question.id])}
                    onChange={(e) =>
                      patchQuestion(nextQuestionEntry.question, {
                        status: e.target.checked ? "solved" : "todo",
                      })
                    }
                    className="h-4 w-4 rounded"
                  />
                  <span>Mark completed</span>
                </label>

                <div className="flex flex-wrap items-center gap-2">
                  {!nextQuestionEntry.conceptUnderstood &&
                  nextQuestionEntry.question.conceptSlug ? (
                    <Link
                      href={`/concepts/${nextQuestionEntry.question.conceptSlug}`}
                      className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-brand/40 bg-brand-soft px-3 text-xs font-semibold text-brand hover:bg-brand hover:text-brand-ink transition-colors"
                    >
                      <span>Study concept</span>
                    </Link>
                  ) : null}
                  <a
                    href={nextQuestionEntry.question.leetcode_url}
                    target="_blank"
                    rel="noopener noreferrer"
                    className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-line bg-elevated px-3 text-xs font-semibold text-ink hover:border-brand"
                  >
                    <span>LeetCode</span>
                    <ExternalLink className="h-3 w-3" aria-hidden="true" />
                  </a>
                  <button
                    type="button"
                    onClick={() =>
                      setActiveQuestionId(nextQuestionEntry.question.id)
                    }
                    className="inline-flex min-h-9 items-center rounded-lg bg-brand px-3 text-xs font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
                  >
                    Log / Note
                  </button>
                </div>
              </div>
            </>
          ) : null}
        </section>
      </div>

      {/* Primary KPI Grid */}
      <section
        aria-label="Study summary metrics"
        className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4"
      >
        <div className="dsa-card flex flex-col justify-between gap-3 rounded-2xl p-5">
          <div>
            <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-ink-muted">
              <span>Total Questions Completed</span>
              <ListChecks className="h-4 w-4 text-success" aria-hidden="true" />
            </div>
            <p className="mt-2.5 font-mono text-2xl font-bold tabular-nums text-ink">
              {effectiveAnalytics.solvedQuestions}
              <span className="text-base font-normal text-ink-muted">
                {" "}
                / {effectiveAnalytics.totalQuestions}
              </span>
            </p>
          </div>
          <p className="text-xs text-ink-muted">
            {effectiveAnalytics.attemptedQuestions} attempted ·{" "}
            {effectiveAnalytics.reviewQuestions} in revision
          </p>
        </div>

        <div className="dsa-card flex flex-col justify-between gap-3 rounded-2xl p-5">
          <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-ink-muted">
            <span>Difficulty Completion</span>
            <Target className="h-4 w-4 text-brand" aria-hidden="true" />
          </div>
          <dl className="grid grid-cols-3 gap-2 text-center font-mono text-xs tabular-nums">
            <div className="rounded-lg border border-success/20 bg-success-soft/70 p-2">
              <dt className="text-[10px] font-semibold text-success">EASY</dt>
              <dd className="mt-0.5 font-bold text-ink">
                {effectiveAnalytics.difficultyBreakdown.easy.solved}/
                {effectiveAnalytics.difficultyBreakdown.easy.total}
              </dd>
            </div>
            <div className="rounded-lg border border-warning/20 bg-warning-soft/70 p-2">
              <dt className="text-[10px] font-semibold text-warning">MED</dt>
              <dd className="mt-0.5 font-bold text-ink">
                {effectiveAnalytics.difficultyBreakdown.medium.solved}/
                {effectiveAnalytics.difficultyBreakdown.medium.total}
              </dd>
            </div>
            <div className="rounded-lg border border-brand/20 bg-brand-soft/70 p-2">
              <dt className="text-[10px] font-semibold text-brand">HARD</dt>
              <dd className="mt-0.5 font-bold text-ink">
                {effectiveAnalytics.difficultyBreakdown.hard.solved}/
                {effectiveAnalytics.difficultyBreakdown.hard.total}
              </dd>
            </div>
          </dl>
        </div>

        <div className="dsa-card flex flex-col justify-between gap-3 rounded-2xl p-5">
          <div>
            <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-ink-muted">
              <span>Concepts Understood</span>
              <BookOpen className="h-4 w-4 text-brand" aria-hidden="true" />
            </div>
            <p className="mt-2.5 font-mono text-2xl font-bold tabular-nums text-ink">
              {effectiveAnalytics.completedConcepts}
              <span className="text-base font-normal text-ink-muted">
                {" "}
                / {effectiveAnalytics.totalConcepts}
              </span>
            </p>
          </div>
          <ProgressBar
            label={`${effectiveAnalytics.inProgressConcepts} reading`}
            value={effectiveAnalytics.completedConcepts}
            max={effectiveAnalytics.totalConcepts}
            size="sm"
          />
        </div>

        <div className="dsa-card flex flex-col justify-between gap-3 rounded-2xl p-5">
          <div>
            <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-ink-muted">
              <span>Roadmap Completion</span>
              <Award className="h-4 w-4 text-brand" aria-hidden="true" />
            </div>
            <p className="mt-2.5 font-mono text-2xl font-bold tabular-nums text-ink">
              {effectiveAnalytics.overallCompletionPercent}%
            </p>
          </div>
          <ProgressBar
            label={`${effectiveAnalytics.completedTopics}/${effectiveAnalytics.totalTopics} topics`}
            value={effectiveAnalytics.overallCompletionPercent}
            max={100}
            accent="success"
            size="sm"
          />
        </div>
      </section>

      {/* Weekly Activity & Active Stage Focus */}
      <div className="grid gap-6 lg:grid-cols-3">
        {/* Weekly Activity Card */}
        <section
          aria-labelledby="weekly-activity-heading"
          className="min-w-0 rounded-2xl border border-line bg-surface p-6 space-y-4"
        >
          <div className="flex items-center justify-between gap-2">
            <h2
              id="weekly-activity-heading"
              className="flex items-center gap-2 text-base font-bold text-ink"
            >
              <Flame className="h-4 w-4 text-warning" aria-hidden="true" />
              <span>Weekly Activity</span>
            </h2>
            <span className="font-mono text-xs font-semibold text-brand">
              {effectiveAnalytics.currentStreak}d streak
            </span>
          </div>

          <div className="grid grid-cols-2 gap-3 text-xs">
            <div className="rounded-xl border border-line bg-elevated p-3">
              <p className="text-ink-muted">Solved (7 days)</p>
              <p className="mt-1 font-mono text-lg font-bold text-ink">
                {effectiveAnalytics.weeklySolvedCount} /{" "}
                {effectiveAnalytics.weeklyQuestionTarget}
              </p>
            </div>
            <div className="rounded-xl border border-line bg-elevated p-3">
              <p className="text-ink-muted">Minutes (7 days)</p>
              <p className="mt-1 font-mono text-lg font-bold text-ink">
                {effectiveAnalytics.weeklyMinutesPracticed} min
              </p>
            </div>
          </div>

          {/* 7-Day Visual Bar Chart */}
          <div>
            <p className="mb-2 text-xs font-semibold text-ink-muted">
              Daily study minutes (last 7 days)
            </p>
            <div
              role="img"
              aria-label={`Last 7 days study activity totaling ${effectiveAnalytics.weeklyMinutesPracticed} minutes`}
              className="flex h-24 items-end gap-1.5 rounded-xl border border-line bg-elevated px-2.5 pb-2 pt-3 sm:gap-2 sm:px-3"
            >
              {weeklyDays.map((day) => {
                const pct =
                  day.minutes > 0
                    ? Math.max(
                        12,
                        Math.round((day.minutes / maxWeeklyMinutes) * 100)
                      )
                    : 6;
                return (
                  <div
                    key={day.date}
                    title={`${day.date}: ${day.minutes} min (${day.count} actions)`}
                    className="flex h-full min-w-0 flex-1 flex-col items-center justify-end gap-1"
                  >
                    <div
                      className={`w-full rounded-t motion-safe:transition-[height] ${
                        day.minutes > 0 ? "bg-brand" : "bg-subtle"
                      }`}
                      style={{ height: `${pct}%` }}
                    />
                    <span className="truncate font-mono text-[10px] text-ink-muted">
                      {day.date.slice(5)}
                    </span>
                  </div>
                );
              })}
            </div>
          </div>

          <ProgressBar
            label="Today's study goal (minutes)"
            value={effectiveAnalytics.todayMinutesPracticed}
            max={effectiveAnalytics.dailyGoalMinutes}
            showFraction
            accent="success"
          />
        </section>

        {/* Active Stage Focus */}
        {activeStage ? (
          <section
            aria-labelledby="active-stage-heading"
            className="min-w-0 rounded-2xl border border-line bg-surface p-6 lg:col-span-2 space-y-5"
          >
            <div className="flex flex-wrap items-start justify-between gap-3">
              <div>
                <p className="text-xs font-semibold uppercase tracking-wider text-brand">
                  Current Topic · Topic {activeStage.order_index} of{" "}
                  {effectiveAnalytics.totalTopics}
                </p>
                <h2
                  id="active-stage-heading"
                  className="mt-1 text-lg font-bold text-ink"
                >
                  {activeStage.title}
                </h2>
                <p className="mt-1 text-sm text-ink-muted">
                  {activeStage.subtitle}
                </p>
              </div>
              <Link
                href={`/roadmap/${activeStage.slug}`}
                className="text-sm font-semibold text-brand hover:underline"
              >
                Open Topic
              </Link>
            </div>

            <ProgressBar
              label="Topic completion"
              value={
                activeStage.stats.completedConcepts +
                activeStage.stats.solvedQuestions
              }
              max={
                activeStage.stats.totalConcepts +
                activeStage.stats.totalQuestions
              }
              showFraction
            />

            <div className="grid grid-cols-1 gap-2.5 sm:grid-cols-2">
              {activeStage.concepts.map((concept) => (
                <Link
                  key={concept.id}
                  href={`/concepts/${concept.slug}`}
                  className="flex min-w-0 items-center justify-between gap-2 rounded-xl border border-line bg-elevated p-3 transition-colors hover:border-brand"
                >
                  <span className="truncate text-sm font-semibold text-ink">
                    {concept.title}
                  </span>
                  <ConceptStatusBadge status={concept.progress.status} />
                </Link>
              ))}
            </div>
          </section>
        ) : null}
      </div>

      {/* Bookmarks, Revision Queue & Recent Learning History */}
      <div className="grid gap-6 lg:grid-cols-3">
        {/* Bookmarks & Revision Queue */}
        <section
          aria-labelledby="review-queue-heading"
          className="min-w-0 rounded-2xl border border-line bg-surface p-6 space-y-5"
        >
          <div>
            <div className="mb-3 flex items-center justify-between">
              <h2
                id="review-queue-heading"
                className="flex items-center gap-2 text-base font-bold text-ink"
              >
                <RotateCcw className="h-4 w-4 text-warning" aria-hidden="true" />
                <span>Marked for Revision</span>
              </h2>
              <Link
                href="/questions?status=needs_revision"
                className="text-xs font-semibold text-brand hover:underline"
              >
                See all
              </Link>
            </div>
            {reviewQueue.length === 0 ? (
              <p className="text-xs text-ink-muted">
                No questions marked for revision yet. Use{" "}
                <strong>Mark for revision</strong> on any question to queue it
                for spaced review.
              </p>
            ) : (
              <ul className="space-y-2">
                {reviewQueue.map((q) => (
                  <li key={q.id}>
                    <button
                      type="button"
                      onClick={() => setActiveQuestionId(q.id)}
                      className="flex w-full items-center justify-between gap-2 rounded-xl border border-line bg-elevated px-3 py-2 text-start text-xs hover:border-brand cursor-pointer"
                    >
                      <span className="truncate font-semibold text-ink">
                        #{q.leetcode_number} {q.title}
                      </span>
                      <QuestionStatusBadge status={q.progress.status} />
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </div>

          <div className="border-t border-line pt-4">
            <div className="mb-3 flex items-center justify-between">
              <h3 className="flex items-center gap-2 text-sm font-bold text-ink">
                <Bookmark className="h-4 w-4 text-brand" aria-hidden="true" />
                <span>Bookmarked Questions</span>
              </h3>
              <Link
                href="/progress"
                className="text-xs font-semibold text-brand hover:underline"
              >
                All bookmarks
              </Link>
            </div>
            {bookmarkedQuestions.length === 0 ? (
              <p className="text-xs text-ink-muted">
                Bookmark tricky problems to keep quick links right on your
                dashboard.
              </p>
            ) : (
              <ul className="space-y-2">
                {bookmarkedQuestions.map((q) => (
                  <li key={q.id}>
                    <button
                      type="button"
                      onClick={() => setActiveQuestionId(q.id)}
                      className="flex w-full items-center justify-between gap-2 rounded-xl border border-line bg-elevated px-3 py-2 text-start text-xs hover:border-brand cursor-pointer"
                    >
                      <span className="truncate font-medium text-ink">
                        #{q.leetcode_number} {q.title}
                      </span>
                      {q.progress.notes ? (
                        <NotebookPen
                          className="h-3.5 w-3.5 shrink-0 text-brand"
                          aria-label="Has personal note"
                        />
                      ) : null}
                    </button>
                  </li>
                ))}
              </ul>
            )}
          </div>
        </section>

        {/* Recent Learning History */}
        <section
          aria-labelledby="recent-activity-heading"
          className="min-w-0 rounded-2xl border border-line bg-surface p-6 lg:col-span-2"
        >
          <div className="mb-4 flex items-center justify-between">
            <h2
              id="recent-activity-heading"
              className="flex items-center gap-2 text-base font-bold text-ink"
            >
              <History className="h-4 w-4 text-brand" aria-hidden="true" />
              <span>Recent Learning History</span>
            </h2>
            <Link
              href="/progress"
              className="text-xs font-semibold text-brand hover:underline"
            >
              Full analytics →
            </Link>
          </div>
          {effectiveAnalytics.recentActivities.length === 0 ? (
            <div className="rounded-xl border border-dashed border-line bg-elevated p-5 text-sm text-ink-muted">
              <p className="font-semibold text-ink">
                No study history recorded yet.
              </p>
              <p className="mt-1 text-xs">
                Open your first concept lesson, mark it as understood, or check
                off a completed LeetCode problem—every milestone you save appears
                here in chronological order.
              </p>
            </div>
          ) : (
            <ul className="divide-y divide-line">
              {effectiveAnalytics.recentActivities.slice(0, 7).map((act) => (
                <li
                  key={act.id}
                  className="flex flex-wrap items-center justify-between gap-2 py-3 text-sm"
                >
                  <div className="flex flex-wrap items-center gap-2.5">
                    <span className="rounded-md bg-elevated px-2 py-0.5 font-mono text-xs text-ink-muted">
                      {act.activity_date}
                    </span>
                    <span className="font-semibold text-ink">
                      {act.entity_title}
                    </span>
                    <span className="rounded-full bg-brand-soft px-2.5 py-0.5 text-[11px] font-semibold text-brand">
                      {ACTIVITY_LABELS[act.activity_type] ??
                        act.activity_type.replaceAll("_", " ")}
                    </span>
                  </div>
                  <span className="font-mono text-xs text-ink-muted">
                    +{act.minutes_spent} min
                  </span>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>

      <QuestionPracticeDialog
        question={activeQuestion}
        open={activeQuestion !== null}
        authenticated={data.authenticated}
        defaultLanguage={data.profile?.preferred_language}
        onClose={() => setActiveQuestionId(null)}
        onSaved={() => router.refresh()}
      />
    </div>
  );
}
