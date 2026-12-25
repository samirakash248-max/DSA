"use client";

import Link from "next/link";
import { useMemo, useState } from "react";
import {
  ArrowRight,
  BookOpen,
  CheckCircle2,
  Clock,
  Compass,
  GitBranch,
  ListChecks,
  RotateCcw,
  Search,
  Sparkles,
} from "lucide-react";
import { ProgressBar } from "@/components/ui/ProgressBar";
import {
  StageBandBadge,
  TopicStatusBadge,
} from "@/components/ui/StatusBadges";
import type { RoadmapPayload } from "@/lib/services/dsa-service";
import type { StageWithDetails, TopicStatus } from "@/types/database";

type TopicFilter =
  | "all"
  | TopicStatus
  | "beginner"
  | "intermediate"
  | "advanced";

export function RoadmapView({ data }: { data: RoadmapPayload }) {
  const [filter, setFilter] = useState<TopicFilter>("all");
  const [query, setQuery] = useState("");

  const { stages, recommendedNextTopic, analytics, personalization } = data;

  const filteredTopics = useMemo(() => {
    const q = query.trim().toLowerCase();
    return stages.filter((topic) => {
      if (
        (filter === "not_started" ||
          filter === "in_progress" ||
          filter === "completed") &&
        topic.stats.stageStatus !== filter
      ) {
        return false;
      }
      if (
        (filter === "beginner" ||
          filter === "intermediate" ||
          filter === "advanced") &&
        topic.difficulty_band !== filter
      ) {
        return false;
      }
      if (q) {
        const matchesTitle = topic.title.toLowerCase().includes(q);
        const matchesSub = topic.subtitle.toLowerCase().includes(q);
        const matchesSubtopic = topic.subtopics.some((sub) =>
          sub.toLowerCase().includes(q)
        );
        if (!matchesTitle && !matchesSub && !matchesSubtopic) {
          return false;
        }
      }
      return true;
    });
  }, [stages, filter, query]);

  const groupedPhases = useMemo(() => {
    const groups = new Map<string, StageWithDetails[]>();
    for (const topic of filteredTopics) {
      const list = groups.get(topic.phase) ?? [];
      list.push(topic);
      groups.set(topic.phase, list);
    }
    return Array.from(groups.entries());
  }, [filteredTopics]);

  const filterButtons: Array<{ id: TopicFilter; label: string }> = [
    { id: "all", label: `All Topics (${stages.length})` },
    { id: "not_started", label: "Not Started" },
    { id: "in_progress", label: "In Progress" },
    { id: "completed", label: "Completed" },
    { id: "beginner", label: "Beginner" },
    { id: "intermediate", label: "Intermediate" },
    { id: "advanced", label: "Advanced" },
  ];

  return (
    <div className="space-y-8">
      {/* Header & Overall Mastery */}
      <section className="dsa-card rounded-2xl p-6">
        <div className="flex flex-col gap-5 lg:flex-row lg:items-center lg:justify-between">
          <div>
            <p className="text-xs font-semibold uppercase tracking-wider text-brand">
              Structured Curriculum
            </p>
            <h1 className="mt-0.5 text-2xl font-bold tracking-tight text-ink sm:text-3xl">
              DSA Learning Roadmap
            </h1>
            <p className="dsa-prose mt-1 text-sm text-ink-muted">
              19 sequential topics from complexity fundamentals to Segment Trees
              and Dynamic Programming. Open any node anytime—even if earlier
              topics are still incomplete.
            </p>
          </div>
          <div className="w-full max-w-xs space-y-2 rounded-xl border border-line bg-elevated/60 p-4">
            <ProgressBar
              label="Topics completed"
              value={analytics.completedTopics}
              max={analytics.totalTopics}
              showFraction
              accent="success"
            />
            <p className="font-mono text-xs tabular-nums text-ink-muted">
              {analytics.completedConcepts}/{analytics.totalConcepts} concepts ·{" "}
              {analytics.solvedQuestions}/{analytics.totalQuestions} solved
            </p>
          </div>
        </div>

        {/* Search & Filter Bar */}
        <search className="mt-5 space-y-3 border-t border-line pt-5">
          <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
            <div className="relative flex flex-1 items-center max-w-md">
              <label htmlFor="roadmap-search" className="visually-hidden">
                Search roadmap topics or subtopics
              </label>
              <Search
                className="pointer-events-none absolute start-3 h-4 w-4 text-ink-muted"
                aria-hidden="true"
              />
              <input
                id="roadmap-search"
                type="search"
                value={query}
                onChange={(e) => setQuery(e.target.value)}
                placeholder="Search topics or subtopics (e.g. Trie, Fenwick, Two pointers)..."
                className="dsa-input w-full ps-9"
              />
            </div>

            {(filter !== "all" || query !== "") ? (
              <button
                type="button"
                onClick={() => {
                  setFilter("all");
                  setQuery("");
                }}
                className="inline-flex min-h-10 items-center gap-1.5 rounded-lg border border-line bg-elevated px-3.5 text-xs font-semibold text-ink-secondary hover:text-ink cursor-pointer"
              >
                <RotateCcw className="h-3.5 w-3.5" aria-hidden="true" />
                <span>Reset Filters</span>
              </button>
            ) : null}
          </div>

          <div
            role="group"
            aria-label="Filter roadmap topics"
            className="flex flex-wrap gap-2"
          >
            {filterButtons.map((btn) => (
              <button
                key={btn.id}
                type="button"
                aria-pressed={filter === btn.id}
                onClick={() => setFilter(btn.id)}
                className={`min-h-9 rounded-full border px-3.5 text-xs font-semibold transition-colors cursor-pointer ${
                  filter === btn.id
                    ? "border-brand bg-brand text-brand-ink"
                    : "border-line bg-elevated text-ink-secondary hover:bg-subtle hover:text-ink"
                }`}
              >
                {btn.label}
              </button>
            ))}
          </div>
        </search>
      </section>

      {/* Personalized Study Track & Pacing */}
      <section
        aria-label="Personalized study plan"
        className="dsa-card flex flex-wrap items-center justify-between gap-3 rounded-2xl px-5 py-3.5"
      >
        <div className="flex flex-wrap items-center gap-3 text-sm">
          <span className="inline-flex min-h-6 items-center gap-1.5 rounded-full border border-brand/25 bg-brand-soft px-3 py-0.5 text-xs font-semibold text-brand">
            <Compass className="h-3.5 w-3.5" aria-hidden="true" />
            <span>{personalization.pathLabel}</span>
          </span>
          <span className="text-xs text-ink-secondary sm:text-sm">
            Pace:{" "}
            <strong className="font-mono tabular-nums text-ink">
              {personalization.paceLabel}
            </strong>
          </span>
        </div>

        <Link
          href="/onboarding"
          className="inline-flex min-h-9 items-center gap-1.5 rounded-lg border border-line bg-elevated px-3 text-xs font-semibold text-ink transition-colors hover:border-brand hover:text-brand"
        >
          <span>Update Onboarding</span>
        </Link>
      </section>

      {/* Highlighted Recommended Next Topic */}
      {recommendedNextTopic ? (
        <section
          aria-labelledby="recommended-topic-heading"
          className="dsa-card rounded-2xl border-brand/40 bg-brand-soft/60 p-5 sm:p-6"
        >
          <div className="flex flex-col gap-4 sm:flex-row sm:items-center sm:justify-between">
            <div className="space-y-1.5">
              <div className="inline-flex items-center gap-1.5 rounded-full bg-brand px-3 py-1 text-xs font-semibold text-brand-ink">
                <Sparkles className="h-3.5 w-3.5" aria-hidden="true" />
                <span>
                  Recommended Next Topic · #{recommendedNextTopic.orderIndex}
                </span>
              </div>
              <h2
                id="recommended-topic-heading"
                className="text-xl font-bold text-ink"
              >
                {recommendedNextTopic.title}
              </h2>
              <p className="text-sm text-ink-secondary">
                {recommendedNextTopic.reason}
              </p>
            </div>

            <Link
              href={`/roadmap/${recommendedNextTopic.slug}`}
              className="inline-flex min-h-11 shrink-0 items-center gap-2 rounded-xl bg-brand px-5 text-sm font-semibold text-brand-ink shadow-sm hover:bg-brand-hover"
            >
              <span>Open {recommendedNextTopic.title}</span>
              <ArrowRight className="h-4 w-4" aria-hidden="true" />
            </Link>
          </div>
        </section>
      ) : (
        <section
          aria-labelledby="completed-roadmap-heading"
          className="rounded-2xl border border-success/40 bg-success-soft p-6"
        >
          <div className="flex items-center gap-3">
            <CheckCircle2 className="h-6 w-6 text-success" aria-hidden="true" />
            <div>
              <h2 id="completed-roadmap-heading" className="text-lg font-bold text-ink">
                All 19 Roadmap Topics Completed
              </h2>
              <p className="text-sm text-ink-secondary">
                Explore any topic node below to review notes, concepts, or revisit practice problems.
              </p>
            </div>
          </div>
        </section>
      )}

      {/* Phased Clickable Node Map */}
      {groupedPhases.length === 0 ? (
        <div className="rounded-2xl border border-line bg-surface p-8 text-center">
          <p className="text-sm text-ink-muted">
            No roadmap topics match your current filter.
          </p>
          <button
            type="button"
            onClick={() => {
              setFilter("all");
              setQuery("");
            }}
            className="mt-3 inline-flex min-h-10 items-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink cursor-pointer"
          >
            Show all 19 topics
          </button>
        </div>
      ) : (
        <div className="space-y-12">
          {groupedPhases.map(([phaseName, topics], phaseIndex) => {
            const phaseCompleted = topics.filter(
              (t) => t.stats.stageStatus === "completed"
            ).length;
            return (
              <section
                key={phaseName}
                aria-labelledby={`phase-${phaseName.replace(/\W+/g, "-").toLowerCase()}`}
                className="space-y-4"
              >
                <div className="flex flex-wrap items-center justify-between gap-3 border-b border-line pb-3">
                  <div className="flex items-center gap-2.5">
                    <span className="inline-flex h-6 min-w-6 items-center justify-center rounded-full bg-elevated px-2 font-mono text-xs font-bold text-ink-secondary border border-line">
                      {phaseIndex + 1}
                    </span>
                    <h2
                      id={`phase-${phaseName.replace(/\W+/g, "-").toLowerCase()}`}
                      className="text-lg font-bold tracking-tight text-ink"
                    >
                      {phaseName}
                    </h2>
                  </div>
                  <span className="rounded-full border border-line bg-elevated px-2.5 py-0.5 font-mono text-xs tabular-nums text-ink-secondary">
                    {phaseCompleted}/{topics.length} completed
                  </span>
                </div>

                <ol className="relative space-y-4 border-s-2 border-line/80 ps-4 md:grid md:grid-cols-2 md:gap-4 md:space-y-0 md:border-s-0 md:ps-0">
                  {topics.map((topic) => {
                    const isRecommended =
                      recommendedNextTopic?.slug === topic.slug;
                    const isStarterTopic =
                      personalization.recommendedStartSlug === topic.slug;
                    const isHighYield =
                      personalization.highlightStageSlugs.includes(topic.slug);
                    const isOptionalWarmup =
                      personalization.optionalWarmupStageSlugs.includes(topic.slug);
                    const estimatedDays =
                      personalization.stageEstimatedDays[topic.slug];
                    const isCompleted = topic.stats.stageStatus === "completed";

                    const priorityLabel = isRecommended
                      ? "Recommended Next"
                      : isStarterTopic
                        ? "Recommended Start"
                        : isHighYield
                          ? "High-Yield"
                          : isOptionalWarmup
                            ? "Optional Warmup"
                            : null;

                    return (
                      <li key={topic.id}>
                        <article
                          className={`dsa-node-card flex h-full flex-col justify-between rounded-2xl border bg-surface p-5 ${
                            isRecommended
                              ? "border-brand border-s-4 border-s-brand ring-1 ring-brand/15"
                              : isCompleted
                                ? "border-line border-s-4 border-s-success"
                                : "border-line"
                          }`}
                        >
                          <div className="space-y-3">
                            {/* Node Meta Header */}
                            <div className="flex flex-wrap items-center justify-between gap-2">
                              <div className="flex flex-wrap items-center gap-2">
                                <span
                                  className={`inline-flex min-h-7 min-w-7 items-center justify-center rounded-lg px-2 font-mono text-xs font-bold tabular-nums ${
                                    isRecommended
                                      ? "bg-brand text-brand-ink"
                                      : isCompleted
                                        ? "bg-success-soft text-success"
                                        : "bg-brand-soft text-brand"
                                  }`}
                                >
                                  {String(topic.order_index).padStart(2, "0")}
                                </span>
                                <StageBandBadge band={topic.difficulty_band} />
                                {priorityLabel ? (
                                  <span
                                    className={`inline-flex min-h-6 items-center gap-1 rounded-full px-2.5 py-0.5 text-[11px] font-semibold ${
                                      isRecommended
                                        ? "bg-brand text-brand-ink"
                                        : isStarterTopic
                                          ? "border border-brand/30 bg-brand-soft text-brand"
                                          : isHighYield
                                            ? "border border-line bg-elevated text-ink"
                                            : "bg-subtle text-ink-muted"
                                    }`}
                                  >
                                    {isRecommended ? (
                                      <Sparkles className="h-3 w-3" aria-hidden="true" />
                                    ) : null}
                                    <span>{priorityLabel}</span>
                                  </span>
                                ) : null}
                              </div>

                              <TopicStatusBadge status={topic.stats.stageStatus} />
                            </div>

                            {/* Clickable Node Link */}
                            <div>
                              <h3 className="text-lg font-bold tracking-tight text-ink">
                                <Link
                                  href={`/roadmap/${topic.slug}`}
                                  className="dsa-card-link inline-flex items-center gap-1.5 text-ink hover:text-brand"
                                >
                                  <span>{topic.title}</span>
                                  <ArrowRight
                                    className="h-4 w-4 text-ink-muted"
                                    aria-hidden="true"
                                  />
                                </Link>
                              </h3>
                              <p className="mt-1 text-sm leading-relaxed text-ink-secondary">
                                {topic.subtitle}
                              </p>
                            </div>

                            {/* Subtopics */}
                            {topic.subtopics.length > 0 ? (
                              <ul
                                aria-label={`${topic.title} subtopics`}
                                className="flex flex-wrap gap-1.5"
                              >
                                {topic.subtopics.map((sub) => (
                                  <li
                                    key={sub}
                                    className="rounded-md bg-elevated px-2 py-0.5 text-xs font-medium text-ink-secondary"
                                  >
                                    {sub}
                                  </li>
                                ))}
                              </ul>
                            ) : null}

                            {/* Prerequisites */}
                            <div className="flex flex-wrap items-center gap-1.5 pt-0.5 text-xs">
                              <span className="inline-flex items-center gap-1 font-medium text-ink-muted">
                                <GitBranch className="h-3.5 w-3.5" aria-hidden="true" />
                                <span>Prerequisites:</span>
                              </span>
                              {topic.prerequisites.length === 0 ? (
                                <span className="rounded-md bg-success-soft px-2 py-0.5 font-semibold text-success">
                                  None (Start here)
                                </span>
                              ) : (
                                topic.prerequisites.map((pre) => (
                                  <Link
                                    key={pre.slug}
                                    href={`/roadmap/${pre.slug}`}
                                    className={`inline-flex items-center gap-1 rounded-md border px-2 py-0.5 font-medium transition-colors hover:border-brand ${
                                      pre.completed
                                        ? "border-success/25 bg-success-soft text-success"
                                        : "border-line bg-elevated/80 text-ink-secondary hover:text-ink"
                                    }`}
                                  >
                                    <span>
                                      #{pre.orderIndex} {pre.title}
                                    </span>
                                    {pre.completed ? (
                                      <CheckCircle2
                                        className="h-3 w-3"
                                        aria-hidden="true"
                                      />
                                    ) : null}
                                  </Link>
                                ))
                              )}
                            </div>
                          </div>

                          {/* Node Footer Metrics & Progress */}
                          <div className="mt-4 space-y-3 border-t border-line pt-3.5">
                            <div className="flex flex-wrap items-center justify-between gap-2 text-xs text-ink-muted">
                              <span className="inline-flex items-center gap-1">
                                <BookOpen className="h-3.5 w-3.5" aria-hidden="true" />
                                {topic.stats.completedConcepts}/
                                {topic.stats.totalConcepts} concepts
                              </span>
                              <span className="inline-flex items-center gap-1">
                                <ListChecks className="h-3.5 w-3.5" aria-hidden="true" />
                                {topic.stats.solvedQuestions}/
                                {topic.stats.totalQuestions} problems
                              </span>
                              <span className="inline-flex items-center gap-1 font-mono tabular-nums">
                                <Clock className="h-3.5 w-3.5" aria-hidden="true" />
                                ~{topic.estimated_hours}h
                                {estimatedDays ? ` (~${estimatedDays}d)` : ""}
                              </span>
                            </div>

                            <ProgressBar
                              label={`${topic.title} completion`}
                              value={topic.stats.completionPercent}
                              max={100}
                              size="sm"
                              accent={
                                topic.stats.stageStatus === "completed"
                                  ? "success"
                                  : "brand"
                              }
                            />
                          </div>
                        </article>
                      </li>
                    );
                  })}
                </ol>
              </section>
            );
          })}
        </div>
      )}
    </div>
  );
}
