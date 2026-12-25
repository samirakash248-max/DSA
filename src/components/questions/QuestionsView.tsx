"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useMemo, useState } from "react";
import {
  AlertCircle,
  ArrowDown,
  ArrowUp,
  ArrowUpDown,
  Bookmark,
  BookOpen,
  CheckCircle2,
  ExternalLink,
  RotateCcw,
  Search,
  Sparkles,
} from "lucide-react";
import { QuestionPracticeDialog } from "@/components/questions/QuestionPracticeDialog";
import {
  BookmarkBadge,
  DifficultyBadge,
  QuestionStatusBadge,
} from "@/components/ui/StatusBadges";
import { computeRecommendedQuestions } from "@/lib/domain/progress";
import type { RoadmapPayload } from "@/lib/services/dsa-service";
import type {
  QuestionStatus,
  QuestionWithProgress,
  RecommendationBucket,
} from "@/types/database";

type SortColumn = "recommended" | "order" | "title" | "difficulty" | "status";
type SortDirection = "ascending" | "descending";
type OrderFilterMode =
  | "all_smart"
  | "sequence"
  | "understood"
  | "foundational"
  | "next_pattern"
  | "revision"
  | "early"
  | "core"
  | "advanced";

const DIFFICULTY_RANK: Record<QuestionWithProgress["difficulty"], number> = {
  easy: 1,
  medium: 2,
  hard: 3,
};

const STATUS_RANK: Record<QuestionStatus, number> = {
  todo: 1,
  attempted: 2,
  review: 3,
  solved: 4,
};

const BUCKET_BADGE_STYLES: Record<
  RecommendationBucket,
  { text: string; classes: string }
> = {
  understood_foundational: {
    text: "Ready · Foundational",
    classes: "border-success/40 bg-success-soft text-success",
  },
  understood_next_pattern: {
    text: "Ready · Next Pattern",
    classes: "border-brand/40 bg-brand-soft text-brand",
  },
  next_pattern_intro: {
    text: "Next Pattern Unlock",
    classes: "border-brand/30 bg-elevated text-brand",
  },
  needs_revision: {
    text: "Needs Revision",
    classes: "border-warning/40 bg-warning-soft text-warning",
  },
  study_concept_first: {
    text: "Study Concept First",
    classes: "border-line bg-elevated text-ink-muted",
  },
  completed: {
    text: "Completed",
    classes: "border-success/30 bg-success-soft text-success",
  },
};

const collator = new Intl.Collator(undefined, {
  numeric: true,
  sensitivity: "base",
});

export function QuestionsView({
  data,
  initialStatus = "all",
  initialConcept,
  initialTopic = "all",
  highlightSlug,
}: {
  data: RoadmapPayload;
  initialStatus?: string;
  initialConcept?: string;
  initialTopic?: string;
  highlightSlug?: string;
}) {
  const router = useRouter();
  const [query, setQuery] = useState("");
  const [stageFilter, setStageFilter] = useState(initialTopic);
  const [conceptFilter, setConceptFilter] = useState(initialConcept ?? "all");
  const [difficultyFilter, setDifficultyFilter] = useState("all");
  const [statusFilter, setStatusFilter] = useState(initialStatus);
  const [orderFilter, setOrderFilter] = useState<OrderFilterMode>("all_smart");
  const [bookmarkedOnly, setBookmarkedOnly] = useState(false);

  const [sortColumn, setSortColumn] = useState<SortColumn>("recommended");
  const [sortDirection, setSortDirection] =
    useState<SortDirection>("ascending");
  const [visibleLimit, setVisibleLimit] = useState(40);
  const [liveAnnouncement, setLiveAnnouncement] = useState("");

  const [statusOverrides, setStatusOverrides] = useState<
    Record<string, QuestionStatus>
  >({});
  const [bookmarkOverrides, setBookmarkOverrides] = useState<
    Record<string, boolean>
  >({});
  const [savingIds, setSavingIds] = useState<Record<string, boolean>>({});
  const [toggleError, setToggleError] = useState<string | null>(null);
  const [lastFailedToggle, setLastFailedToggle] = useState<{
    question: QuestionWithProgress;
    patch: { status?: QuestionStatus; bookmarked?: boolean };
    announcementText: string;
  } | null>(null);

  const effectiveStages = useMemo(() => {
    const hasStatus = Object.keys(statusOverrides).length > 0;
    const hasBm = Object.keys(bookmarkOverrides).length > 0;
    if (!hasStatus && !hasBm) return data.stages;
    return data.stages.map((stage) => ({
      ...stage,
      questions: stage.questions.map((q) => {
        const statusOverride = statusOverrides[q.id];
        const bookmarkOverride = bookmarkOverrides[q.id];
        if (statusOverride === undefined && bookmarkOverride === undefined) {
          return q;
        }
        return {
          ...q,
          progress: {
            ...q.progress,
            status: statusOverride ?? q.progress.status,
            bookmarked: bookmarkOverride ?? q.progress.bookmarked,
          },
        };
      }),
    }));
  }, [data.stages, statusOverrides, bookmarkOverrides]);

  const recommendedEntries = useMemo(
    () => computeRecommendedQuestions(effectiveStages),
    [effectiveStages]
  );

  const allConcepts = useMemo(
    () => effectiveStages.flatMap((s) => s.concepts),
    [effectiveStages]
  );

  const selectedConceptObj = useMemo(
    () =>
      conceptFilter === "all"
        ? null
        : allConcepts.find((c) => c.slug === conceptFilter) ?? null,
    [allConcepts, conceptFilter]
  );

  const [activeQuestionId, setActiveQuestionId] = useState<string | null>(() => {
    if (!highlightSlug) return null;
    const match = recommendedEntries.find(
      (e) => e.question.slug === highlightSlug
    );
    return match?.question.id ?? null;
  });

  const activeQuestion = useMemo(() => {
    if (!activeQuestionId) return null;
    return (
      recommendedEntries.find((e) => e.question.id === activeQuestionId)
        ?.question ?? null
    );
  }, [recommendedEntries, activeQuestionId]);

  const stats = useMemo(() => {
    const readyFromUnderstood = recommendedEntries.filter(
      (e) =>
        e.bucket === "understood_foundational" ||
        e.bucket === "understood_next_pattern"
    ).length;
    const foundationalTotal = recommendedEntries.filter(
      (e) => e.question.is_foundational
    ).length;
    const needsRevisionCount = recommendedEntries.filter(
      (e) => e.needsRevision
    ).length;
    const solvedCount = recommendedEntries.filter(
      (e) => e.question.progress.status === "solved"
    ).length;
    return {
      total: recommendedEntries.length,
      readyFromUnderstood,
      foundationalTotal,
      needsRevisionCount,
      solvedCount,
    };
  }, [recommendedEntries]);

  const topSpotlight = useMemo(() => {
    const actionable = recommendedEntries.filter(
      (e) => e.bucket !== "completed"
    );
    return (actionable.length > 0 ? actionable : recommendedEntries).slice(0, 3);
  }, [recommendedEntries]);

  const filteredAndSorted = useMemo(() => {
    const qLower = query.trim().toLowerCase();

    const filtered = recommendedEntries.filter((entry) => {
      const item = entry.question;

      if (stageFilter !== "all" && item.stageSlug !== stageFilter) return false;
      if (conceptFilter !== "all" && item.conceptSlug !== conceptFilter) {
        return false;
      }
      if (difficultyFilter !== "all" && item.difficulty !== difficultyFilter) {
        return false;
      }

      if (statusFilter !== "all") {
        if (statusFilter === "incomplete") {
          if (item.progress.status === "solved") return false;
        } else if (statusFilter === "needs_revision") {
          if (!entry.needsRevision) return false;
        } else if (item.progress.status !== statusFilter) {
          return false;
        }
      }

      switch (orderFilter) {
        case "understood":
          if (
            entry.bucket !== "understood_foundational" &&
            entry.bucket !== "understood_next_pattern"
          ) {
            return false;
          }
          break;
        case "foundational":
          if (!item.is_foundational) return false;
          break;
        case "next_pattern":
          if (
            entry.bucket !== "understood_next_pattern" &&
            entry.bucket !== "next_pattern_intro"
          ) {
            return false;
          }
          break;
        case "revision":
          if (!entry.needsRevision) return false;
          break;
        case "early":
          if (item.order_index > 55) return false;
          break;
        case "core":
          if (item.order_index < 56 || item.order_index > 112) return false;
          break;
        case "advanced":
          if (item.order_index < 113) return false;
          break;
        default:
          break;
      }

      if (bookmarkedOnly && !item.progress.bookmarked) return false;

      if (
        qLower &&
        !item.title.toLowerCase().includes(qLower) &&
        !item.pattern_name.toLowerCase().includes(qLower) &&
        !item.why_recommended.toLowerCase().includes(qLower) &&
        !(item.conceptTitle?.toLowerCase().includes(qLower) ?? false) &&
        !item.additional_patterns.some((p) => p.toLowerCase().includes(qLower)) &&
        !String(item.leetcode_number).includes(qLower) &&
        !item.tags.some((t) => t.toLowerCase().includes(qLower))
      ) {
        return false;
      }

      return true;
    });

    if (orderFilter === "sequence" && sortColumn === "recommended") {
      return [...filtered].sort(
        (a, b) => a.question.order_index - b.question.order_index
      );
    }

    const factor = sortDirection === "ascending" ? 1 : -1;
    const rankById = new Map(
      recommendedEntries.map((entry, idx) => [entry.question.id, idx])
    );

    return [...filtered].sort((a, b) => {
      switch (sortColumn) {
        case "recommended":
          return (
            factor *
            ((rankById.get(a.question.id) ?? 0) -
              (rankById.get(b.question.id) ?? 0))
          );
        case "order":
          return factor * (a.question.order_index - b.question.order_index);
        case "title":
          return factor * collator.compare(a.question.title, b.question.title);
        case "difficulty":
          return (
            factor *
            (DIFFICULTY_RANK[a.question.difficulty] -
              DIFFICULTY_RANK[b.question.difficulty])
          );
        case "status":
          return (
            factor *
            (STATUS_RANK[a.question.progress.status] -
              STATUS_RANK[b.question.progress.status])
          );
      }
    });
  }, [
    recommendedEntries,
    query,
    stageFilter,
    conceptFilter,
    difficultyFilter,
    statusFilter,
    orderFilter,
    bookmarkedOnly,
    sortColumn,
    sortDirection,
  ]);

  const displayedRows = useMemo(
    () => filteredAndSorted.slice(0, visibleLimit),
    [filteredAndSorted, visibleLimit]
  );

  function handleSort(column: SortColumn, label: string) {
    const nextDir: SortDirection =
      sortColumn === column && sortDirection === "ascending"
        ? "descending"
        : "ascending";
    setSortColumn(column);
    setSortDirection(nextDir);
    setLiveAnnouncement(
      `Sorted by ${label}, ${nextDir}, ${filteredAndSorted.length} problems`
    );
  }

  function handleOrderFilterChange(nextOrder: OrderFilterMode) {
    setOrderFilter(nextOrder);
    if (nextOrder === "sequence") {
      setSortColumn("order");
      setSortDirection("ascending");
    } else if (sortColumn === "order" && nextOrder === "all_smart") {
      setSortColumn("recommended");
      setSortDirection("ascending");
    }
  }

  function resetFilters() {
    setQuery("");
    setStageFilter("all");
    setConceptFilter("all");
    setDifficultyFilter("all");
    setStatusFilter("all");
    setOrderFilter("all_smart");
    setBookmarkedOnly(false);
    setSortColumn("recommended");
    setSortDirection("ascending");
    setVisibleLimit(40);
    setLiveAnnouncement(
      `Reset filters to smart recommendation priority, ${stats.total} problems`
    );
  }

  async function handlePatchQuestion(
    question: QuestionWithProgress,
    patch: { status?: QuestionStatus; bookmarked?: boolean },
    announcementText: string
  ) {
    if (!data.authenticated) {
      setToggleError(
        `Sign in to save changes for #${question.leetcode_number} ${question.title}.`
      );
      return;
    }

    const previousStatus = question.progress.status;
    const previousBookmark = question.progress.bookmarked;

    setToggleError(null);
    setLastFailedToggle(null);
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
      const resData = await res.json().catch(() => null);
      if (!res.ok) {
        if (patch.status !== undefined) {
          setStatusOverrides((prev) => ({
            ...prev,
            [question.id]: previousStatus,
          }));
        }
        if (patch.bookmarked !== undefined) {
          setBookmarkOverrides((prev) => ({
            ...prev,
            [question.id]: previousBookmark,
          }));
        }
        setLastFailedToggle({ question, patch, announcementText });
        setToggleError(resData?.error ?? "Unable to save question update. Please retry.");
        return;
      }

      setLiveAnnouncement(announcementText);
      router.refresh();
    } catch {
      if (patch.status !== undefined) {
        setStatusOverrides((prev) => ({
          ...prev,
          [question.id]: previousStatus,
        }));
      }
      if (patch.bookmarked !== undefined) {
        setBookmarkOverrides((prev) => ({
          ...prev,
          [question.id]: previousBookmark,
        }));
      }
      setLastFailedToggle({ question, patch, announcementText });
      setToggleError("Network error while saving question progress. Please retry.");
    } finally {
      setSavingIds((prev) => {
        const next = { ...prev };
        delete next[question.id];
        return next;
      });
    }
  }

  function handleToggleSolved(question: QuestionWithProgress, checked: boolean) {
    const nextStatus: QuestionStatus = checked ? "solved" : "todo";
    return handlePatchQuestion(
      question,
      { status: nextStatus },
      checked
        ? `Marked #${question.leetcode_number} ${question.title} as completed.`
        : `Unmarked #${question.leetcode_number} ${question.title} back to To Do.`
    );
  }

  function renderSortIcon(col: SortColumn) {
    if (sortColumn !== col) {
      return (
        <ArrowUpDown
          className="h-3.5 w-3.5 text-ink-muted"
          aria-hidden="true"
        />
      );
    }
    return sortDirection === "ascending" ? (
      <ArrowUp className="h-3.5 w-3.5 text-brand" aria-hidden="true" />
    ) : (
      <ArrowDown className="h-3.5 w-3.5 text-brand" aria-hidden="true" />
    );
  }

  const hasActiveFilter =
    query !== "" ||
    stageFilter !== "all" ||
    conceptFilter !== "all" ||
    difficultyFilter !== "all" ||
    statusFilter !== "all" ||
    orderFilter !== "all_smart" ||
    bookmarkedOnly ||
    sortColumn !== "recommended" ||
    sortDirection !== "ascending";

  return (
    <div className="space-y-6">
      {/* Page Heading & Self-Tracking Clarity */}
      <div className="flex flex-col gap-3 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-ink sm:text-3xl">
            Recommended Questions
          </h1>
          <p className="mt-1 max-w-3xl text-sm text-ink-muted">
            {stats.total} real LeetCode problems sequenced across{" "}
            {effectiveStages.length} topics from easy foundations to medium and
            hard patterns. Mark questions manually as you complete them—DSA Path
            uses your self-tracked progress and never claims to auto-detect
            external LeetCode submissions.
          </p>
        </div>
        <p className="shrink-0 font-mono text-sm font-semibold text-ink-secondary">
          {stats.solvedCount}/{stats.total} completed
        </p>
      </div>

      {/* Priority Overview Cards */}
      <section
        aria-label="Recommendation priority summary"
        className="grid gap-3 sm:grid-cols-2 lg:grid-cols-4"
      >
        <div className="rounded-xl border border-line bg-surface p-4">
          <p className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
            Ready (Concepts Understood)
          </p>
          <p className="mt-1 font-mono text-2xl font-bold tabular-nums text-brand">
            {stats.readyFromUnderstood}
          </p>
          <p className="mt-0.5 text-xs text-ink-muted">
            Prioritized right after you understand a lesson
          </p>
        </div>

        <div className="rounded-xl border border-line bg-surface p-4">
          <p className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
            Foundational Sequence
          </p>
          <p className="mt-1 font-mono text-2xl font-bold tabular-nums text-ink">
            {stats.foundationalTotal}
          </p>
          <p className="mt-0.5 text-xs text-ink-muted">
            Core starter drills across all {data.analytics.totalConcepts} lessons
          </p>
        </div>

        <div className="rounded-xl border border-line bg-surface p-4">
          <p className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
            Needs Revision
          </p>
          <p className="mt-1 font-mono text-2xl font-bold tabular-nums text-warning">
            {stats.needsRevisionCount}
          </p>
          <p className="mt-0.5 text-xs text-ink-muted">
            Review-flagged, low confidence, or 14d+ older solves
          </p>
        </div>

        <div className="rounded-xl border border-line bg-surface p-4">
          <p className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
            Manually Completed
          </p>
          <p className="mt-1 font-mono text-2xl font-bold tabular-nums text-success">
            {stats.solvedCount}
            <span className="text-sm font-normal text-ink-muted">
              {" "}
              / {stats.total}
            </span>
          </p>
          <p className="mt-0.5 text-xs text-ink-muted">
            Saved directly to your account when checked
          </p>
        </div>
      </section>

      {/* Recommended Next Practice Queue Spotlight */}
      <section
        aria-labelledby="priority-queue-heading"
        className="dsa-card rounded-2xl border-brand/30 bg-brand-soft/50 p-5 space-y-4"
      >
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2
              id="priority-queue-heading"
              className="flex items-center gap-2 text-base font-bold text-ink"
            >
              <Sparkles className="h-4 w-4 text-brand" aria-hidden="true" />
              <span>Recommended Practice Queue</span>
            </h2>
            <p className="text-xs text-ink-secondary">
              Prioritizes understood concepts → foundational drills → next
              patterns → problems needing revision.
            </p>
          </div>
          {stats.readyFromUnderstood > 0 ? (
            <button
              type="button"
              onClick={() => handleOrderFilterChange("understood")}
              className="inline-flex min-h-9 items-center rounded-lg border border-brand/40 bg-surface px-3 text-xs font-semibold text-brand hover:bg-elevated cursor-pointer"
            >
              Filter ready problems ({stats.readyFromUnderstood})
            </button>
          ) : null}
        </div>

        <div className="grid gap-3 lg:grid-cols-3">
          {topSpotlight.map((entry) => {
            const q = entry.question;
            const isSolved = q.progress.status === "solved";
            const badgeStyle = BUCKET_BADGE_STYLES[entry.bucket];
            const isSaving = Boolean(savingIds[q.id]);

            return (
              <article
                key={q.id}
                className="flex flex-col justify-between gap-3 rounded-xl border border-line bg-surface p-4"
              >
                <div className="space-y-2">
                  <div className="flex flex-wrap items-center justify-between gap-2">
                    <span
                      className={`rounded-full border px-2.5 py-0.5 text-[11px] font-semibold ${badgeStyle.classes}`}
                    >
                      {badgeStyle.text}
                    </span>
                    <span className="font-mono text-xs text-ink-muted">
                      Order #{q.order_index}
                    </span>
                  </div>

                  <div className="flex items-start justify-between gap-2">
                    <div>
                      <p className="font-mono text-xs font-semibold text-ink-muted">
                        LeetCode #{q.leetcode_number}
                      </p>
                      <h3 className="text-sm font-bold text-ink">{q.title}</h3>
                    </div>
                    <DifficultyBadge difficulty={q.difficulty} />
                  </div>

                  <p className="text-xs text-ink-secondary">
                    {entry.priorityReason}
                  </p>
                </div>

                <div className="flex flex-wrap items-center justify-between gap-2 border-t border-line pt-3">
                  <label className="inline-flex min-h-11 cursor-pointer items-center gap-2 text-xs font-semibold text-ink">
                    <input
                      type="checkbox"
                      checked={isSolved}
                      disabled={isSaving}
                      onChange={(e) => handleToggleSolved(q, e.target.checked)}
                      className="h-4 w-4 rounded border-line-strong"
                    />
                    <span>{isSolved ? "Completed" : "Mark solved"}</span>
                  </label>

                  <div className="flex items-center gap-2">
                    {!entry.conceptUnderstood && q.conceptSlug ? (
                      <Link
                        href={`/concepts/${q.conceptSlug}`}
                        className="inline-flex min-h-9 items-center gap-1 rounded-lg bg-brand-soft px-2.5 text-xs font-semibold text-brand hover:bg-brand hover:text-brand-ink transition-colors"
                      >
                        <BookOpen className="h-3.5 w-3.5" aria-hidden="true" />
                        <span>Study concept</span>
                      </Link>
                    ) : null}
                    <a
                      href={q.leetcode_url}
                      target="_blank"
                      rel="noopener noreferrer"
                      className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-line bg-elevated px-2.5 text-xs font-semibold text-ink hover:border-brand"
                    >
                      <span>LeetCode</span>
                      <ExternalLink className="h-3 w-3" aria-hidden="true" />
                    </a>
                  </div>
                </div>
              </article>
            );
          })}
        </div>
      </section>

      {/* Error Alert for Manual Toggle */}
      {toggleError ? (
        <div
          role="alert"
          className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-danger/40 bg-danger-soft px-4 py-3 text-sm text-danger"
        >
          <div className="flex items-center gap-2">
            <AlertCircle className="h-4 w-4 shrink-0" aria-hidden="true" />
            <span>{toggleError}</span>
          </div>
          {!data.authenticated ? (
            <Link
              href="/auth/signin"
              className="inline-flex min-h-9 items-center rounded-lg bg-brand px-3 text-xs font-semibold text-brand-ink hover:bg-brand-hover"
            >
              Sign in
            </Link>
          ) : lastFailedToggle ? (
            <button
              type="button"
              disabled={Boolean(savingIds[lastFailedToggle.question.id])}
              onClick={() =>
                void handlePatchQuestion(
                  lastFailedToggle.question,
                  lastFailedToggle.patch,
                  lastFailedToggle.announcementText
                )
              }
              className="inline-flex min-h-9 items-center rounded-lg border border-danger/40 bg-surface px-3 text-xs font-semibold text-danger hover:bg-elevated disabled:opacity-60 cursor-pointer"
            >
              Retry
            </button>
          ) : null}
        </div>
      ) : null}

      {/* Filter Bar */}
      <search className="dsa-card space-y-3 rounded-2xl p-4 sm:p-5">
        <div className="flex min-w-0 flex-col gap-1">
          <label
            htmlFor="question-search"
            className="text-xs font-semibold text-ink-secondary"
          >
            Search problem, #number, concept, or pattern
          </label>
          <div className="relative flex items-center">
            <Search
              className="pointer-events-none absolute start-3 h-4 w-4 text-ink-muted"
              aria-hidden="true"
            />
            <input
              id="question-search"
              type="search"
              value={query}
              onChange={(e) => setQuery(e.target.value)}
              placeholder="e.g. Two Sum, 217, sliding window, DP..."
              className="dsa-input w-full ps-9"
            />
          </div>
        </div>

        <div className="grid grid-cols-1 gap-3 sm:grid-cols-2 lg:grid-cols-4">

          <div className="flex min-w-0 flex-col gap-1">
            <label
              htmlFor="question-difficulty"
              className="text-xs font-semibold text-ink-secondary"
            >
              Difficulty
            </label>
            <select
              id="question-difficulty"
              value={difficultyFilter}
              onChange={(e) => setDifficultyFilter(e.target.value)}
              className="dsa-input w-full"
            >
              <option value="all">All difficulties</option>
              <option value="easy">Easy</option>
              <option value="medium">Medium</option>
              <option value="hard">Hard</option>
            </select>
          </div>

          <div className="flex min-w-0 flex-col gap-1">
            <label
              htmlFor="question-topic"
              className="text-xs font-semibold text-ink-secondary"
            >
              Topic
            </label>
            <select
              id="question-topic"
              value={stageFilter}
              onChange={(e) => setStageFilter(e.target.value)}
              className="dsa-input w-full"
            >
              <option value="all">All {effectiveStages.length} topics</option>
              {effectiveStages.map((s) => (
                <option key={s.id} value={s.slug}>
                  Topic {s.order_index}: {s.title}
                </option>
              ))}
            </select>
          </div>

          <div className="flex min-w-0 flex-col gap-1">
            <label
              htmlFor="question-status"
              className="text-xs font-semibold text-ink-secondary"
            >
              Completion status
            </label>
            <select
              id="question-status"
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
              className="dsa-input w-full"
            >
              <option value="all">All statuses</option>
              <option value="incomplete">Incomplete (To Do / Attempted)</option>
              <option value="todo">To Do</option>
              <option value="attempted">Attempted</option>
              <option value="solved">Completed (Solved)</option>
              <option value="needs_revision">Needs Revision</option>
            </select>
          </div>

          <div className="flex min-w-0 flex-col gap-1">
            <label
              htmlFor="question-order-filter"
              className="text-xs font-semibold text-ink-secondary"
            >
              Recommended order
            </label>
            <select
              id="question-order-filter"
              value={orderFilter}
              onChange={(e) =>
                handleOrderFilterChange(e.target.value as OrderFilterMode)
              }
              className="dsa-input w-full"
            >
              <option value="all_smart">Smart Priority</option>
              <option value="sequence">Curriculum (1 → {stats.total})</option>
              <option value="understood">Ready (Understood)</option>
              <option value="foundational">Foundational Questions</option>
              <option value="next_pattern">Next Pattern Builders</option>
              <option value="revision">Needs Revision</option>
              <option value="early">Early Order (Steps 1–55)</option>
              <option value="core">Core Order (Steps 56–112)</option>
              <option value="advanced">Advanced Order (Steps 113–{stats.total})</option>
            </select>
          </div>
        </div>

        <div className="mt-3 flex flex-wrap items-center justify-between gap-3 border-t border-line pt-3">
          <div className="flex flex-wrap items-center gap-3">
            <label className="inline-flex min-h-11 cursor-pointer items-center gap-2 text-sm font-medium text-ink-secondary">
              <input
                type="checkbox"
                checked={bookmarkedOnly}
                onChange={(e) => setBookmarkedOnly(e.target.checked)}
                className="h-4 w-4 rounded"
              />
              <span>Bookmarked only</span>
            </label>

            {selectedConceptObj ? (
              <button
                type="button"
                onClick={() => setConceptFilter("all")}
                className="inline-flex min-h-9 items-center gap-1.5 rounded-full border border-brand/40 bg-brand-soft px-3 text-xs font-semibold text-brand cursor-pointer"
              >
                <span>Concept: {selectedConceptObj.title}</span>
                <span aria-hidden="true">×</span>
              </button>
            ) : null}
          </div>

          <div className="flex items-center gap-3">
            <span className="text-xs font-medium text-ink-muted">
              {filteredAndSorted.length > displayedRows.length
                ? `Showing ${displayedRows.length} of ${filteredAndSorted.length} (${stats.total} total)`
                : `Showing ${filteredAndSorted.length} of ${stats.total} problems`}
            </span>
            {hasActiveFilter ? (
              <button
                type="button"
                onClick={resetFilters}
                className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-line bg-elevated px-3 text-xs font-semibold text-ink-secondary hover:text-ink cursor-pointer"
              >
                <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
                <span>Reset filters</span>
              </button>
            ) : null}
          </div>
        </div>
      </search>

      {/* Single live status announcer */}
      <div role="status" aria-live="polite" className="visually-hidden">
        {liveAnnouncement}
      </div>

      {/* Responsive Sortable Data Table */}
      {filteredAndSorted.length === 0 ? (
        <div className="rounded-2xl border border-line bg-surface p-8 text-center">
          <p className="text-sm text-ink-muted">
            No questions match your current filters.
          </p>
          <button
            type="button"
            onClick={resetFilters}
            className="mt-3 inline-flex min-h-10 items-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink cursor-pointer"
          >
            Reset filters
          </button>
        </div>
      ) : (
        <div
          tabIndex={0}
          role="region"
          aria-labelledby="questions-table-caption"
          className="dsa-table-region"
        >
          <table className="dsa-table">
            <caption id="questions-table-caption" className="visually-hidden">
              Recommended LeetCode DSA Questions in Study Sequence
            </caption>
            <thead>
              <tr>
                <th scope="col">Done</th>
                <th
                  scope="col"
                  aria-sort={sortColumn === "order" ? sortDirection : undefined}
                >
                  <button
                    type="button"
                    onClick={() => handleSort("order", "Recommended Order")}
                  >
                    <span>Order</span>
                    <span className="visually-hidden"> (sortable)</span>
                    {renderSortIcon("order")}
                  </button>
                </th>
                <th
                  scope="col"
                  aria-sort={sortColumn === "title" ? sortDirection : undefined}
                >
                  <button
                    type="button"
                    onClick={() => handleSort("title", "Problem")}
                  >
                    <span>Problem & Why Recommended</span>
                    <span className="visually-hidden"> (sortable)</span>
                    {renderSortIcon("title")}
                  </button>
                </th>
                <th scope="col">Main Concept & Patterns</th>
                <th
                  scope="col"
                  aria-sort={
                    sortColumn === "difficulty" ? sortDirection : undefined
                  }
                >
                  <button
                    type="button"
                    onClick={() => handleSort("difficulty", "Difficulty")}
                  >
                    <span>Difficulty</span>
                    <span className="visually-hidden"> (sortable)</span>
                    {renderSortIcon("difficulty")}
                  </button>
                </th>
                <th
                  scope="col"
                  aria-sort={
                    sortColumn === "status" ? sortDirection : undefined
                  }
                >
                  <button
                    type="button"
                    onClick={() => handleSort("status", "Status")}
                  >
                    <span>Status</span>
                    <span className="visually-hidden"> (sortable)</span>
                    {renderSortIcon("status")}
                  </button>
                </th>
                <th scope="col">Actions</th>
              </tr>
            </thead>
            <tbody>
              {displayedRows.map((entry) => {
                const q = entry.question;
                const isSolved = q.progress.status === "solved";
                const isSaving = Boolean(savingIds[q.id]);
                const badgeStyle = BUCKET_BADGE_STYLES[entry.bucket];

                return (
                  <tr
                    key={q.id}
                    className={isSolved ? "bg-elevated/35" : undefined}
                  >
                    <td data-label="Completed">
                      <div className="flex items-center justify-start sm:justify-center">
                        <label className="inline-flex min-h-11 min-w-11 cursor-pointer items-center justify-center rounded-lg transition-colors hover:bg-subtle">
                          <input
                            type="checkbox"
                            checked={isSolved}
                            disabled={isSaving}
                            aria-label={`Mark #${q.leetcode_number} ${q.title} as completed`}
                            onChange={(e) =>
                              handleToggleSolved(q, e.target.checked)
                            }
                            className="h-4.5 w-4.5 cursor-pointer rounded border-line-strong"
                          />
                        </label>
                      </div>
                    </td>

                    <td data-label="Order">
                      <div className="flex max-w-[7rem] flex-col items-start gap-1">
                        <span className="font-mono text-xs font-bold tabular-nums text-ink">
                          #{q.order_index}
                        </span>
                        <span
                          className={`inline-flex items-center rounded-full border px-2 py-0.5 text-[10px] font-semibold leading-tight ${badgeStyle.classes}`}
                        >
                          {badgeStyle.text}
                        </span>
                      </div>
                    </td>

                    <th scope="row" className="text-start font-normal">
                      <div className="flex max-w-[16.5rem] flex-col gap-1">
                        <div className="flex flex-wrap items-baseline gap-1.5">
                          <span className="inline-flex shrink-0 rounded bg-elevated px-1.5 py-0.5 font-mono text-[11px] font-semibold tabular-nums text-ink-muted">
                            #{q.leetcode_number}
                          </span>
                          <a
                            href={q.leetcode_url}
                            target="_blank"
                            rel="noopener noreferrer"
                            className={`text-sm font-semibold leading-snug hover:text-brand hover:underline ${
                              isSolved ? "text-ink-secondary" : "text-ink"
                            }`}
                          >
                            {q.title}
                          </a>
                          <BookmarkBadge active={q.progress.bookmarked} />
                        </div>
                        <p className="dsa-prose text-xs leading-relaxed text-ink-muted">
                          {q.why_recommended}
                        </p>
                      </div>
                    </th>

                    <td data-label="Concept & Patterns">
                      <div className="flex max-w-[13rem] flex-col gap-1.5 text-xs">
                        {q.conceptSlug && q.conceptTitle ? (
                          <div className="flex flex-wrap items-center gap-1.5">
                            <Link
                              href={`/concepts/${q.conceptSlug}`}
                              className="font-semibold text-brand hover:underline"
                            >
                              {q.conceptTitle}
                            </Link>
                            {entry.conceptUnderstood ? (
                              <span
                                className="inline-flex items-center gap-0.5 rounded-full bg-success-soft px-1.5 py-0.5 text-[10px] font-semibold text-success"
                                title="Concept marked as understood"
                              >
                                <CheckCircle2
                                  className="h-3 w-3"
                                  aria-hidden="true"
                                />
                                <span>Understood</span>
                              </span>
                            ) : null}
                          </div>
                        ) : null}

                        <div className="flex flex-wrap items-center gap-1">
                          <span className="rounded bg-elevated px-1.5 py-0.5 font-medium text-ink-secondary border border-line">
                            {q.pattern_name}
                          </span>
                          {q.is_foundational ? (
                            <span className="rounded bg-brand-soft px-1.5 py-0.5 text-[11px] font-semibold text-brand">
                              Foundational
                            </span>
                          ) : null}
                        </div>

                        {q.additional_patterns.length > 0 ? (
                          <div className="hidden flex-wrap items-center gap-1 xl:flex">
                            {q.additional_patterns.map((pat) => (
                              <span
                                key={pat}
                                className="rounded bg-subtle px-1.5 py-0.5 text-[11px] text-ink-muted"
                              >
                                {pat}
                              </span>
                            ))}
                          </div>
                        ) : null}
                      </div>
                    </td>

                    <td data-label="Difficulty">
                      <div className="flex flex-col items-start gap-1">
                        <DifficultyBadge difficulty={q.difficulty} />
                        <span className="font-mono text-[11px] text-ink-muted">
                          {q.expected_time_complexity}
                        </span>
                      </div>
                    </td>

                    <td data-label="Status">
                      <div className="flex flex-col items-start gap-1">
                        <QuestionStatusBadge status={q.progress.status} />
                        <Link
                          href={`/roadmap/${q.stageSlug}`}
                          className="text-[11px] text-ink-muted hover:text-brand hover:underline"
                        >
                          Topic {q.stageOrderIndex}
                        </Link>
                      </div>
                    </td>

                    <td data-label="Actions">
                      <div className="flex max-w-[12.5rem] flex-wrap items-center gap-1.5">
                        {!entry.conceptUnderstood && q.conceptSlug ? (
                          <Link
                            href={`/concepts/${q.conceptSlug}`}
                            className="inline-flex min-h-9 shrink-0 items-center gap-1 whitespace-nowrap rounded-lg border border-brand/40 bg-brand-soft px-2 text-xs font-semibold text-brand hover:bg-brand hover:text-brand-ink transition-colors"
                          >
                            <BookOpen
                              className="h-3.5 w-3.5"
                              aria-hidden="true"
                            />
                            <span>Study concept</span>
                          </Link>
                        ) : null}

                        <a
                          href={q.leetcode_url}
                          target="_blank"
                          rel="noopener noreferrer"
                          aria-label={`Open ${q.title} on LeetCode in a new tab`}
                          className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-line bg-surface px-2.5 text-xs font-medium text-ink-secondary hover:bg-elevated hover:text-ink"
                        >
                          <span>LeetCode</span>
                          <ExternalLink className="h-3 w-3" aria-hidden="true" />
                        </a>

                        <button
                          type="button"
                          disabled={isSaving}
                          aria-pressed={q.progress.bookmarked}
                          aria-label={
                            q.progress.bookmarked
                              ? `Remove bookmark for ${q.title}`
                              : `Bookmark ${q.title}`
                          }
                          title={
                            q.progress.bookmarked
                              ? "Remove bookmark"
                              : "Bookmark question"
                          }
                          onClick={() =>
                            handlePatchQuestion(
                              q,
                              { bookmarked: !q.progress.bookmarked },
                              q.progress.bookmarked
                                ? `Removed bookmark for ${q.title}.`
                                : `Bookmarked ${q.title}.`
                            )
                          }
                          className={`inline-flex h-9 w-9 items-center justify-center rounded-lg border transition-colors cursor-pointer ${
                            q.progress.bookmarked
                              ? "border-brand bg-brand-soft text-brand"
                              : "border-line bg-surface text-ink-muted hover:border-brand hover:text-ink"
                          }`}
                        >
                          <Bookmark
                            className={`h-3.5 w-3.5 ${
                              q.progress.bookmarked ? "fill-current" : ""
                            }`}
                            aria-hidden="true"
                          />
                        </button>

                        <button
                          type="button"
                          disabled={isSaving}
                          aria-pressed={q.progress.status === "review"}
                          aria-label={
                            q.progress.status === "review"
                              ? `Unmark revision for ${q.title}`
                              : `Mark ${q.title} for revision`
                          }
                          title={
                            q.progress.status === "review"
                              ? "Marked for revision"
                              : "Mark for revision"
                          }
                          onClick={() => {
                            const nextRev: QuestionStatus =
                              q.progress.status === "review"
                                ? "todo"
                                : "review";
                            return handlePatchQuestion(
                              q,
                              { status: nextRev },
                              nextRev === "review"
                                ? `Marked ${q.title} for revision.`
                                : `Cleared revision flag for ${q.title}.`
                            );
                          }}
                          className={`inline-flex h-9 w-9 items-center justify-center rounded-lg border transition-colors cursor-pointer ${
                            q.progress.status === "review"
                              ? "border-warning/50 bg-warning-soft text-warning"
                              : "border-line bg-surface text-ink-muted hover:border-warning hover:text-ink"
                          }`}
                        >
                          <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
                        </button>

                        <button
                          type="button"
                          onClick={() => setActiveQuestionId(q.id)}
                          className="inline-flex min-h-9 items-center rounded-lg bg-brand px-3 text-xs font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
                        >
                          {q.progress.status === "todo" ? "Log / Note" : "Edit"}
                        </button>
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>

          {filteredAndSorted.length > displayedRows.length ? (
            <div className="flex flex-wrap items-center justify-between gap-3 border-t border-line bg-elevated px-4 py-3">
              <span className="text-xs font-medium text-ink-muted">
                Showing {displayedRows.length} of {filteredAndSorted.length} matching problems
              </span>
              <div className="flex items-center gap-2">
                <button
                  type="button"
                  onClick={() => setVisibleLimit((n) => n + 40)}
                  className="inline-flex min-h-9 items-center rounded-lg border border-line bg-surface px-3 text-xs font-semibold text-ink hover:border-brand cursor-pointer"
                >
                  Show 40 more ({filteredAndSorted.length - displayedRows.length} remaining)
                </button>
                <button
                  type="button"
                  onClick={() => setVisibleLimit(filteredAndSorted.length)}
                  className="inline-flex min-h-9 items-center rounded-lg bg-brand px-3 text-xs font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
                >
                  Show all ({filteredAndSorted.length})
                </button>
              </div>
            </div>
          ) : null}
        </div>
      )}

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
