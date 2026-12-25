"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useMemo, useState } from "react";
import {
  Award,
  BarChart3,
  Bookmark,
  BookOpen,
  CalendarDays,
  CheckCircle2,
  Clock,
  ExternalLink,
  Flame,
  NotebookPen,
  RotateCcw,
} from "lucide-react";
import { QuestionPracticeDialog } from "@/components/questions/QuestionPracticeDialog";
import { ProgressBar } from "@/components/ui/ProgressBar";
import {
  ConceptStatusBadge,
  DifficultyBadge,
  QuestionStatusBadge,
} from "@/components/ui/StatusBadges";
import { isQuestionRevisionDue } from "@/lib/domain/progress";
import type { RoadmapPayload } from "@/lib/services/dsa-service";
import type { ActivityType, QuestionWithProgress } from "@/types/database";

const ACTIVITY_LABELS: Record<ActivityType, string> = {
  concept_completed: "Concept understood",
  concept_started: "Started reading lesson",
  question_solved: "Completed problem",
  question_attempted: "Practiced problem",
  question_review: "Marked for revision",
  topic_started: "Started topic",
  topic_completed: "Completed topic",
};

export function ProgressView({ data }: { data: RoadmapPayload }) {
  const router = useRouter();
  const [activeQuestion, setActiveQuestion] =
    useState<QuestionWithProgress | null>(null);
  const { analytics, stages } = data;

  const allConcepts = useMemo(
    () => stages.flatMap((s) => s.concepts),
    [stages]
  );
  const allQuestions = useMemo(
    () => stages.flatMap((s) => s.questions),
    [stages]
  );

  const bookmarkedConcepts = useMemo(
    () => allConcepts.filter((c) => c.progress.bookmarked),
    [allConcepts]
  );
  const bookmarkedQuestions = useMemo(
    () => allQuestions.filter((q) => q.progress.bookmarked),
    [allQuestions]
  );

  const todayIso =
    analytics.activityHeatmap[analytics.activityHeatmap.length - 1]?.date ??
    "2026-12-19";

  const reviewQuestions = useMemo(
    () => allQuestions.filter((q) => isQuestionRevisionDue(q, todayIso)),
    [allQuestions, todayIso]
  );

  const conceptsWithNotes = useMemo(
    () => allConcepts.filter((c) => c.progress.notes.trim().length > 0),
    [allConcepts]
  );
  const questionsWithNotes = useMemo(
    () => allQuestions.filter((q) => q.progress.notes.trim().length > 0),
    [allQuestions]
  );

  const weeklyDays = analytics.activityHeatmap.slice(-7);
  const maxWeeklyMinutes = Math.max(
    analytics.dailyGoalMinutes || 30,
    ...weeklyDays.map((d) => d.minutes),
    1
  );

  const totalSolvedOrZero =
    analytics.difficultyBreakdown.easy.solved +
    analytics.difficultyBreakdown.medium.solved +
    analytics.difficultyBreakdown.hard.solved;

  function getHeatmapTone(count: number): string {
    if (count === 0) return "bg-elevated border-line";
    if (count === 1) return "bg-brand-soft border-brand/55";
    if (count <= 3) return "bg-brand/60 border-brand";
    return "bg-brand border-brand";
  }

  return (
    <div className="space-y-8">
      {/* Header */}
      <div className="flex flex-col gap-2 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-ink sm:text-3xl">
            My Progress &amp; Analytics
          </h1>
          <p className="mt-1 text-sm text-ink-muted">
            All metrics below are computed directly from your saved concepts,
            completed questions, notes, bookmarks, and study sessions.
          </p>
        </div>
        <Link
          href="/dashboard"
          className="inline-flex min-h-10 shrink-0 whitespace-nowrap items-center rounded-lg border border-line bg-surface px-3.5 text-sm font-semibold text-ink hover:bg-elevated"
        >
          Back to Dashboard
        </Link>
      </div>

      {/* Top Metrics */}
      <section
        aria-label="Progress totals"
        className="grid gap-4 sm:grid-cols-2 lg:grid-cols-4"
      >
        <div className="rounded-xl border border-line bg-surface p-5">
          <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-ink-muted">
            <span>Roadmap Completion</span>
            <Award className="h-4 w-4 text-brand" aria-hidden="true" />
          </div>
          <p className="mt-2 font-mono text-2xl font-bold text-ink">
            {analytics.overallCompletionPercent}%
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            {analytics.completedTopics}/{analytics.totalTopics} topics completed ·{" "}
            {analytics.completedConcepts + analytics.solvedQuestions} of{" "}
            {analytics.totalConcepts + analytics.totalQuestions} items
          </p>
        </div>

        <div className="rounded-xl border border-line bg-surface p-5">
          <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-ink-muted">
            <span>Concepts Understood</span>
            <BookOpen className="h-4 w-4 text-brand" aria-hidden="true" />
          </div>
          <p className="mt-2 font-mono text-2xl font-bold text-ink">
            {analytics.completedConcepts} / {analytics.totalConcepts}
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            {analytics.inProgressConcepts} in progress
          </p>
        </div>

        <div className="rounded-xl border border-line bg-surface p-5">
          <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-ink-muted">
            <span>Weekly Activity</span>
            <CheckCircle2 className="h-4 w-4 text-success" aria-hidden="true" />
          </div>
          <p className="mt-2 font-mono text-2xl font-bold text-ink">
            {analytics.weeklySolvedCount} / {analytics.weeklyQuestionTarget}
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            Questions solved · {analytics.weeklyMinutesPracticed} min (7d)
          </p>
        </div>

        <div className="rounded-xl border border-line bg-surface p-5">
          <div className="flex items-center justify-between text-xs font-semibold uppercase tracking-wider text-ink-muted">
            <span>Study Streak</span>
            <Flame className="h-4 w-4 text-warning" aria-hidden="true" />
          </div>
          <p className="mt-2 font-mono text-2xl font-bold text-ink">
            {analytics.currentStreak} days
          </p>
          <p className="mt-1 text-xs text-ink-muted">
            Best streak: {analytics.longestStreak} days · Total:{" "}
            {analytics.totalMinutesPracticed} min
          </p>
        </div>
      </section>

      {/* Visual Charts Row: Difficulty Breakdown + 7-Day Weekly Activity Chart + 10-Week Heatmap */}
      <div className="grid gap-6 lg:grid-cols-3">
        {/* Difficulty Breakdown Chart */}
        <section
          aria-labelledby="difficulty-breakdown-heading"
          className="rounded-2xl border border-line bg-surface p-6 space-y-4"
        >
          <div>
            <h2
              id="difficulty-breakdown-heading"
              className="text-base font-bold text-ink"
            >
              Solved by Difficulty
            </h2>
            <p className="mt-0.5 text-xs text-ink-muted">
              {analytics.solvedQuestions} of {analytics.totalQuestions} problems
              completed ({analytics.attemptedQuestions} attempted)
            </p>
          </div>

          {/* Stacked visual difficulty bar with accessible data list */}
          <div
            role="img"
            aria-label={`Difficulty mix of ${totalSolvedOrZero} solved questions: ${analytics.difficultyBreakdown.easy.solved} Easy, ${analytics.difficultyBreakdown.medium.solved} Medium, ${analytics.difficultyBreakdown.hard.solved} Hard.`}
            className="flex h-3 w-full overflow-hidden rounded-full bg-subtle"
          >
            {totalSolvedOrZero > 0 ? (
              <>
                <div
                  className="bg-success h-full"
                  style={{
                    width: `${
                      (analytics.difficultyBreakdown.easy.solved /
                        totalSolvedOrZero) *
                      100
                    }%`,
                  }}
                />
                <div
                  className="bg-warning h-full"
                  style={{
                    width: `${
                      (analytics.difficultyBreakdown.medium.solved /
                        totalSolvedOrZero) *
                      100
                    }%`,
                  }}
                />
                <div
                  className="bg-brand h-full"
                  style={{
                    width: `${
                      (analytics.difficultyBreakdown.hard.solved /
                        totalSolvedOrZero) *
                      100
                    }%`,
                  }}
                />
              </>
            ) : null}
          </div>

          <div className="space-y-3.5 pt-1">
            <ProgressBar
              label="Easy Problems"
              value={analytics.difficultyBreakdown.easy.solved}
              max={analytics.difficultyBreakdown.easy.total}
              showFraction
              accent="success"
            />
            <ProgressBar
              label="Medium Problems"
              value={analytics.difficultyBreakdown.medium.solved}
              max={analytics.difficultyBreakdown.medium.total}
              showFraction
              accent="warning"
            />
            <ProgressBar
              label="Hard Capstone Problems"
              value={analytics.difficultyBreakdown.hard.solved}
              max={analytics.difficultyBreakdown.hard.total}
              showFraction
              accent="brand"
            />
          </div>
        </section>

        {/* Weekly Activity Bar Chart */}
        <section
          aria-labelledby="weekly-chart-heading"
          className="rounded-2xl border border-line bg-surface p-6 space-y-4"
        >
          <div className="flex items-center justify-between gap-2">
            <h2
              id="weekly-chart-heading"
              className="flex items-center gap-2 text-base font-bold text-ink"
            >
              <BarChart3 className="h-4 w-4 text-brand" aria-hidden="true" />
              <span>7-Day Study Chart</span>
            </h2>
            <span className="font-mono text-xs text-ink-muted">
              {analytics.weeklyMinutesPracticed} min
            </span>
          </div>

          <div
            role="img"
            aria-label={`Weekly study bar chart showing ${analytics.weeklyMinutesPracticed} total minutes across the past 7 days`}
            className="flex h-36 items-end gap-2 rounded-xl border border-line bg-elevated px-3 pb-2.5 pt-4"
          >
            {weeklyDays.map((day) => {
              const barHeight =
                day.minutes > 0
                  ? Math.max(
                      12,
                      Math.round((day.minutes / maxWeeklyMinutes) * 100)
                    )
                  : 5;
              return (
                <div
                  key={day.date}
                  title={`${day.date}: ${day.minutes} min (${day.count} actions)`}
                  className="flex flex-1 flex-col items-center justify-end gap-1 h-full"
                >
                  {day.minutes > 0 ? (
                    <span className="font-mono text-[10px] font-semibold text-brand">
                      {day.minutes}
                    </span>
                  ) : null}
                  <div
                    className={`w-full rounded-t transition-all ${
                      day.minutes > 0 ? "bg-brand" : "bg-subtle"
                    }`}
                    style={{ height: `${barHeight}%` }}
                  />
                  <span className="whitespace-nowrap font-mono text-[10px] tracking-tight text-ink-muted">
                    {day.date.slice(5)}
                  </span>
                </div>
              );
            })}
          </div>

          <p className="text-xs text-ink-muted">
            Goal target: {analytics.dailyGoalMinutes} min/day · Today:{" "}
            {analytics.todayMinutesPracticed} min
          </p>
        </section>

        {/* 10-Week Consistency Grid */}
        <section
          aria-labelledby="consistency-heading"
          className="rounded-2xl border border-line bg-surface p-6 space-y-4"
        >
          <div className="flex items-center justify-between gap-2">
            <h2
              id="consistency-heading"
              className="flex items-center gap-2 text-base font-bold text-ink"
            >
              <CalendarDays className="h-4 w-4 text-brand" aria-hidden="true" />
              <span>10-Week Activity Grid</span>
            </h2>
            <span className="text-xs text-ink-muted">70 days</span>
          </div>

          <div
            role="img"
            aria-label={`Study activity over the last 70 days: ${analytics.activityHeatmap.filter((d) => d.count > 0).length} active study days.`}
            className="grid grid-cols-10 gap-1.5"
          >
            {analytics.activityHeatmap.map((day) => (
              <div
                key={day.date}
                title={`${day.date}: ${day.count} actions (${day.minutes} min)`}
                className={`aspect-square rounded border text-[10px] font-mono flex items-center justify-center ${getHeatmapTone(day.count)}`}
              >
                {day.count > 0 ? (
                  <span
                    className={
                      day.count >= 2
                        ? "text-brand-ink font-bold"
                        : "text-brand font-semibold"
                    }
                  >
                    {day.count}
                  </span>
                ) : null}
              </div>
            ))}
          </div>

          <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-ink-muted">
            <span>Counts reflect logged study milestones per day.</span>
            <Clock className="h-3.5 w-3.5" aria-hidden="true" />
          </div>
        </section>
      </div>

      {/* Visual Topic-Level Completion Chart + Mastery Table */}
      <section aria-labelledby="stage-mastery-heading" className="space-y-4">
        <div className="flex flex-wrap items-end justify-between gap-2">
          <div>
            <h2 id="stage-mastery-heading" className="text-lg font-bold text-ink">
              Topic-Level Completion ({stages.length} Roadmap Topics)
            </h2>
            <p className="text-xs text-ink-muted">
              Tracks concepts understood and LeetCode questions completed per
              roadmap topic.
            </p>
          </div>
          <Link
            href="/roadmap"
            className="text-xs font-semibold text-brand hover:underline"
          >
            Open Interactive Roadmap →
          </Link>
        </div>

        {/* Visual Bar Chart Cards for All 19 Topics */}
        <div className="grid gap-3 sm:grid-cols-2 lg:grid-cols-3">
          {stages.map((s) => (
            <Link
              key={s.id}
              href={`/roadmap/${s.slug}`}
              className="rounded-xl border border-line bg-surface p-3.5 transition-colors hover:border-brand space-y-2"
            >
              <div className="flex items-center justify-between gap-2 text-xs">
                <span className="truncate font-semibold text-ink">
                  {s.order_index}. {s.title}
                </span>
                <span className="shrink-0 font-mono text-ink-muted">
                  C {s.stats.completedConcepts}/{s.stats.totalConcepts} · Q{" "}
                  {s.stats.solvedQuestions}/{s.stats.totalQuestions}
                </span>
              </div>
              <ProgressBar
                label={`${s.title} completion`}
                value={s.stats.completionPercent}
                max={100}
                accent={
                  s.stats.stageStatus === "completed" ? "success" : "brand"
                }
              />
            </Link>
          ))}
        </div>
      </section>

      {/* Review Queue, Bookmarks & Personal Notes */}
      <div className="grid gap-6 lg:grid-cols-3">
        {/* Marked for Revision */}
        <section
          aria-labelledby="progress-review-heading"
          className="rounded-2xl border border-line bg-surface p-6"
        >
          <h2
            id="progress-review-heading"
            className="flex items-center gap-2 text-base font-bold text-ink"
          >
            <RotateCcw className="h-4 w-4 text-warning" aria-hidden="true" />
            <span>Revision Queue ({reviewQuestions.length})</span>
          </h2>
          {reviewQuestions.length === 0 ? (
            <p className="mt-3 text-sm text-ink-muted">
              Problems marked for revision, solved with low confidence (1–3), or
              solved 14+ days ago appear here.
            </p>
          ) : (
            <ul className="mt-4 divide-y divide-line">
              {reviewQuestions.map((q) => (
                <li
                  key={q.id}
                  className="flex items-center justify-between gap-2 py-2.5"
                >
                  <div className="min-w-0">
                    <p className="truncate text-sm font-semibold text-ink">
                      #{q.leetcode_number} {q.title}
                    </p>
                    <div className="mt-1 flex flex-wrap items-center gap-1.5">
                      <DifficultyBadge difficulty={q.difficulty} />
                      <QuestionStatusBadge status={q.progress.status} />
                    </div>
                  </div>
                  <div className="flex shrink-0 items-center gap-1.5">
                    <a
                      href={q.leetcode_url}
                      target="_blank"
                      rel="noopener noreferrer"
                      aria-label={`Open ${q.title} on LeetCode`}
                      className="inline-flex min-h-8 items-center rounded border border-line bg-elevated px-2 text-xs text-ink-secondary hover:text-ink"
                    >
                      <ExternalLink className="h-3.5 w-3.5" aria-hidden="true" />
                    </a>
                    <button
                      type="button"
                      onClick={() => setActiveQuestion(q)}
                      className="rounded-lg bg-brand px-3 py-1.5 text-xs font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
                    >
                      Revisit
                    </button>
                  </div>
                </li>
              ))}
            </ul>
          )}
        </section>

        {/* Bookmarks */}
        <section
          aria-labelledby="bookmarks-heading"
          className="rounded-2xl border border-line bg-surface p-6"
        >
          <h2
            id="bookmarks-heading"
            className="flex items-center gap-2 text-base font-bold text-ink"
          >
            <Bookmark className="h-4 w-4 text-brand" aria-hidden="true" />
            <span>
              Bookmarks ({bookmarkedConcepts.length + bookmarkedQuestions.length})
            </span>
          </h2>
          {bookmarkedConcepts.length === 0 && bookmarkedQuestions.length === 0 ? (
            <p className="mt-3 text-sm text-ink-muted">
              Bookmark concepts or LeetCode problems while studying to pin them
              here for quick access.
            </p>
          ) : (
            <ul className="mt-4 divide-y divide-line">
              {bookmarkedConcepts.map((c) => (
                <li
                  key={c.id}
                  className="flex items-center justify-between gap-2 py-2.5"
                >
                  <Link
                    href={`/concepts/${c.slug}`}
                    className="inline-flex items-center gap-2 text-sm font-semibold text-brand hover:underline"
                  >
                    <BookOpen className="h-4 w-4" aria-hidden="true" />
                    <span>{c.title}</span>
                  </Link>
                  <ConceptStatusBadge status={c.progress.status} />
                </li>
              ))}
              {bookmarkedQuestions.map((q) => (
                <li
                  key={q.id}
                  className="flex items-center justify-between gap-2 py-2.5"
                >
                  <button
                    type="button"
                    onClick={() => setActiveQuestion(q)}
                    className="truncate text-start text-sm font-semibold text-ink hover:text-brand cursor-pointer"
                  >
                    #{q.leetcode_number} {q.title}
                  </button>
                  <QuestionStatusBadge status={q.progress.status} />
                </li>
              ))}
            </ul>
          )}
        </section>

        {/* Saved Personal Notes (Questions & Concepts) */}
        <section
          aria-labelledby="saved-notes-heading"
          className="rounded-2xl border border-line bg-surface p-6"
        >
          <h2
            id="saved-notes-heading"
            className="flex items-center gap-2 text-base font-bold text-ink"
          >
            <NotebookPen className="h-4 w-4 text-brand" aria-hidden="true" />
            <span>
              Study Notes ({conceptsWithNotes.length + questionsWithNotes.length})
            </span>
          </h2>
          {conceptsWithNotes.length === 0 && questionsWithNotes.length === 0 ? (
            <p className="mt-3 text-sm text-ink-muted">
              Add optional key-takeaway notes inside any concept lesson or
              question practice log to review them here.
            </p>
          ) : (
            <ul className="mt-4 divide-y divide-line">
              {conceptsWithNotes.map((c) => (
                <li key={c.id} className="space-y-1 py-2.5">
                  <Link
                    href={`/concepts/${c.slug}`}
                    className="text-xs font-bold text-brand hover:underline"
                  >
                    Concept · {c.title}
                  </Link>
                  <p className="text-xs text-ink-secondary line-clamp-2">
                    {c.progress.notes}
                  </p>
                </li>
              ))}
              {questionsWithNotes.map((q) => (
                <li key={q.id} className="space-y-1 py-2.5">
                  <button
                    type="button"
                    onClick={() => setActiveQuestion(q)}
                    className="text-start text-xs font-bold text-ink hover:text-brand cursor-pointer"
                  >
                    LC #{q.leetcode_number} {q.title}
                  </button>
                  <p className="text-xs text-ink-secondary line-clamp-2">
                    {q.progress.notes}
                  </p>
                </li>
              ))}
            </ul>
          )}
        </section>
      </div>

      {/* Recent Activity Log */}
      <section
        aria-labelledby="activity-log-heading"
        className="rounded-2xl border border-line bg-surface p-6"
      >
        <h2 id="activity-log-heading" className="text-base font-bold text-ink">
          Recent Learning History
        </h2>
        {analytics.recentActivities.length === 0 ? (
          <p className="mt-3 text-sm text-ink-muted">
            Your logged concept completions and LeetCode sessions will appear
            here as soon as you save progress.
          </p>
        ) : (
          <ul className="mt-4 divide-y divide-line">
            {analytics.recentActivities.map((act) => (
              <li
                key={act.id}
                className="flex flex-wrap items-center justify-between gap-2 py-2.5 text-sm"
              >
                <div className="flex flex-wrap items-center gap-2">
                  <span className="rounded bg-elevated px-2 py-0.5 font-mono text-xs text-ink-muted">
                    {act.activity_date}
                  </span>
                  <span className="font-medium text-ink">
                    {act.entity_title}
                  </span>
                  <span className="rounded-full bg-brand-soft px-2 py-0.5 text-xs font-medium text-brand">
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

      <QuestionPracticeDialog
        question={activeQuestion}
        open={activeQuestion !== null}
        authenticated={data.authenticated}
        defaultLanguage={data.profile?.preferred_language}
        onClose={() => setActiveQuestion(null)}
        onSaved={() => router.refresh()}
      />
    </div>
  );
}
