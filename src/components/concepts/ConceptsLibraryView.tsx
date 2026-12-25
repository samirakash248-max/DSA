"use client";

import Link from "next/link";
import { useMemo, useState } from "react";
import { ArrowRight, BookOpen, Clock, RotateCcw, Search } from "lucide-react";
import {
  BookmarkBadge,
  ConceptStatusBadge,
} from "@/components/ui/StatusBadges";
import type { RoadmapPayload } from "@/lib/services/dsa-service";

export function ConceptsLibraryView({ data }: { data: RoadmapPayload }) {
  const [query, setQuery] = useState("");
  const [categoryFilter, setCategoryFilter] = useState("all");
  const [stageFilter, setStageFilter] = useState("all");
  const [statusFilter, setStatusFilter] = useState("all");
  const [bookmarkedOnly, setBookmarkedOnly] = useState(false);

  const allConcepts = useMemo(
    () => data.stages.flatMap((s) => s.concepts),
    [data.stages]
  );

  const categories = useMemo(
    () => Array.from(new Set(allConcepts.map((c) => c.category))),
    [allConcepts]
  );

  const filtered = useMemo(() => {
    const q = query.trim().toLowerCase();
    return allConcepts.filter((c) => {
      if (categoryFilter !== "all" && c.category !== categoryFilter)
        return false;
      if (stageFilter !== "all" && c.stageSlug !== stageFilter) return false;
      if (statusFilter !== "all" && c.progress.status !== statusFilter)
        return false;
      if (bookmarkedOnly && !c.progress.bookmarked) return false;
      if (
        q &&
        !c.title.toLowerCase().includes(q) &&
        !c.summary.toLowerCase().includes(q) &&
        !c.overview.toLowerCase().includes(q) &&
        !c.category.toLowerCase().includes(q) &&
        !c.stageTitle.toLowerCase().includes(q) &&
        !c.when_to_use.some((w) => w.toLowerCase().includes(q))
      ) {
        return false;
      }
      return true;
    });
  }, [
    allConcepts,
    query,
    categoryFilter,
    stageFilter,
    statusFilter,
    bookmarkedOnly,
  ]);

  function resetFilters() {
    setQuery("");
    setCategoryFilter("all");
    setStageFilter("all");
    setStatusFilter("all");
    setBookmarkedOnly(false);
  }

  const hasFilters =
    query !== "" ||
    categoryFilter !== "all" ||
    stageFilter !== "all" ||
    statusFilter !== "all" ||
    bookmarkedOnly;

  return (
    <div className="space-y-6">
      <div className="flex flex-col gap-2 sm:flex-row sm:items-end sm:justify-between">
        <div>
          <h1 className="text-2xl font-bold tracking-tight text-ink sm:text-3xl">
            Concepts Library
          </h1>
          <p className="mt-1 text-sm text-ink-muted">
            Concise, beginner-friendly lessons with visual diagrams, worked
            examples, Java templates, and LeetCode recognition cues.
          </p>
        </div>
        <p className="font-mono text-sm text-ink-secondary">
          {data.analytics.completedConcepts}/{data.analytics.totalConcepts}{" "}
          understood
        </p>
      </div>

      {/* Filter Bar */}
      <search className="rounded-2xl border border-line bg-surface p-4 sm:p-5 space-y-4">
        <div className="grid gap-3 md:grid-cols-4">
          <div className="flex flex-col gap-1 md:col-span-2">
            <label
              htmlFor="concept-search"
              className="text-xs font-semibold text-ink-secondary"
            >
              Search concepts or problem cues
            </label>
            <div className="relative flex items-center">
              <Search
                className="pointer-events-none absolute start-3 h-4 w-4 text-ink-muted"
                aria-hidden="true"
              />
              <input
                id="concept-search"
                type="search"
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="Search Big-O, Sliding Window, Linked List, Fenwick..."
                className="dsa-input w-full ps-9"
              />
            </div>
          </div>

          <div className="flex flex-col gap-1">
            <label
              htmlFor="concept-stage"
              className="text-xs font-semibold text-ink-secondary"
            >
              Roadmap topic
            </label>
            <select
              id="concept-stage"
              value={stageFilter}
              onChange={(e) => setStageFilter(e.target.value)}
              className="dsa-input w-full"
            >
              <option value="all">All {data.stages.length} topics</option>
              {data.stages.map((s) => (
                <option key={s.id} value={s.slug}>
                  Topic {s.order_index}: {s.title}
                </option>
              ))}
            </select>
          </div>

          <div className="flex flex-col gap-1">
            <label
              htmlFor="concept-status"
              className="text-xs font-semibold text-ink-secondary"
            >
              Learning status
            </label>
            <select
              id="concept-status"
              value={statusFilter}
              onChange={(e) => setStatusFilter(e.target.value)}
              className="dsa-input w-full"
            >
              <option value="all">All statuses</option>
              <option value="not_started">Not Started</option>
              <option value="in_progress">In Progress</option>
              <option value="completed">Understood</option>
            </select>
          </div>
        </div>

        {/* Category Filter Pills */}
        <div className="space-y-1.5">
          <span className="text-xs font-semibold text-ink-secondary">
            Category
          </span>
          <div
            role="group"
            aria-label="Filter concepts by category"
            className="flex flex-wrap gap-2"
          >
            <button
              type="button"
              aria-pressed={categoryFilter === "all"}
              onClick={() => setCategoryFilter("all")}
              className={`min-h-9 rounded-full border px-3.5 text-xs font-semibold transition-colors cursor-pointer ${
                categoryFilter === "all"
                  ? "border-brand bg-brand text-brand-ink"
                  : "border-line bg-elevated text-ink-secondary hover:bg-subtle hover:text-ink"
              }`}
            >
              All Categories
            </button>
            {categories.map((cat) => (
              <button
                key={cat}
                type="button"
                aria-pressed={categoryFilter === cat}
                onClick={() => setCategoryFilter(cat)}
                className={`min-h-9 rounded-full border px-3.5 text-xs font-semibold transition-colors cursor-pointer ${
                  categoryFilter === cat
                    ? "border-brand bg-brand text-brand-ink"
                    : "border-line bg-elevated text-ink-secondary hover:bg-subtle hover:text-ink"
                }`}
              >
                {cat}
              </button>
            ))}
          </div>
        </div>

        <div className="flex flex-wrap items-center justify-between gap-3 border-t border-line pt-3">
          <label className="inline-flex min-h-9 cursor-pointer items-center gap-2 text-sm font-medium text-ink-secondary">
            <input
              type="checkbox"
              checked={bookmarkedOnly}
              onChange={(e) => setBookmarkedOnly(e.target.checked)}
              className="h-4 w-4 rounded"
            />
            <span>Bookmarked lessons only</span>
          </label>

          <div className="flex items-center gap-3">
            <span role="status" className="text-xs font-medium text-ink-muted">
              Showing {filtered.length} of {allConcepts.length} lessons
            </span>
            {hasFilters ? (
              <button
                type="button"
                onClick={resetFilters}
                className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-line bg-elevated px-3 text-xs font-semibold text-ink-secondary hover:text-ink cursor-pointer"
              >
                <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
                <span>Reset</span>
              </button>
            ) : null}
          </div>
        </div>
      </search>

      {/* Concept Cards Grid */}
      {filtered.length === 0 ? (
        <div className="rounded-2xl border border-line bg-surface p-8 text-center">
          <p className="text-sm text-ink-muted">
            No lessons matched your current filters.
          </p>
          <button
            type="button"
            onClick={resetFilters}
            className="mt-3 inline-flex min-h-10 items-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink cursor-pointer"
          >
            Clear filters
          </button>
        </div>
      ) : (
        <div className="grid gap-4 md:grid-cols-2">
          {filtered.map((concept) => (
            <article
              key={concept.id}
              className="dsa-card flex flex-col justify-between rounded-2xl p-5 transition-colors hover:border-brand/60"
            >
              <div>
                <div className="flex flex-wrap items-center justify-between gap-2">
                  <div className="flex flex-wrap items-center gap-1.5">
                    <span className="rounded bg-elevated px-2 py-0.5 text-[11px] font-semibold text-ink-secondary">
                      {concept.category}
                    </span>
                    <span className="text-xs font-semibold text-brand">
                      Topic {concept.stageOrderIndex} · {concept.stageTitle}
                    </span>
                  </div>
                  <div className="flex items-center gap-1.5">
                    <BookmarkBadge active={concept.progress.bookmarked} />
                    <ConceptStatusBadge status={concept.progress.status} />
                  </div>
                </div>

                <h2 className="mt-2.5 text-lg font-bold text-ink">
                  <Link
                    href={`/concepts/${concept.slug}`}
                    className="hover:text-brand hover:underline underline-offset-2"
                  >
                    {concept.order_index}. {concept.title}
                  </Link>
                </h2>
                <p className="mt-1.5 text-sm text-ink-secondary">
                  {concept.summary}
                </p>
              </div>

              <div className="mt-5 flex flex-wrap items-center justify-between gap-3 border-t border-line pt-4">
                <div className="flex flex-wrap items-center gap-2 font-mono text-xs text-ink-muted">
                  <span className="inline-flex items-center gap-1">
                    <Clock className="h-3.5 w-3.5" aria-hidden="true" />
                    {concept.read_time_minutes} min
                  </span>
                  <span aria-hidden="true">·</span>
                  <span>Time: {concept.time_complexity}</span>
                </div>

                <Link
                  href={`/concepts/${concept.slug}`}
                  className="inline-flex min-h-9 items-center gap-1.5 rounded-lg bg-brand-soft px-3 text-xs font-semibold text-brand hover:bg-brand hover:text-brand-ink transition-colors"
                >
                  <BookOpen className="h-3.5 w-3.5" aria-hidden="true" />
                  <span>
                    {concept.progress.status === "completed"
                      ? "Revisit Lesson"
                      : "Study Lesson"}
                  </span>
                  <ArrowRight className="h-3.5 w-3.5" aria-hidden="true" />
                </Link>
              </div>
            </article>
          ))}
        </div>
      )}
    </div>
  );
}
