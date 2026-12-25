"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  BookOpen,
  CheckCircle2,
  Clock,
  ExternalLink,
  GitBranch,
  Layers,
  Sparkles,
} from "lucide-react";
import { QuestionPracticeDialog } from "@/components/questions/QuestionPracticeDialog";
import { ProgressBar } from "@/components/ui/ProgressBar";
import {
  ConceptStatusBadge,
  DifficultyBadge,
  QuestionStatusBadge,
  StageBandBadge,
  TopicStatusBadge,
} from "@/components/ui/StatusBadges";
import type {
  ProfileRow,
  QuestionWithProgress,
  StageWithDetails,
  TopicStatus,
} from "@/types/database";

interface TopicDetailViewProps {
  authenticated: boolean;
  profile: ProfileRow | null;
  topic: StageWithDetails;
  isRecommendedNext: boolean;
  prevTopic: { slug: string; title: string; orderIndex: number } | null;
  nextTopic: { slug: string; title: string; orderIndex: number } | null;
}

const TOPIC_STATUS_OPTIONS: Array<{ value: TopicStatus; label: string }> = [
  { value: "not_started", label: "Not Started" },
  { value: "in_progress", label: "In Progress" },
  { value: "completed", label: "Completed" },
];

export function TopicDetailView({
  authenticated,
  profile,
  topic,
  isRecommendedNext,
  prevTopic,
  nextTopic,
}: TopicDetailViewProps) {
  const router = useRouter();
  const [topicStatus, setTopicStatus] = useState<TopicStatus>(
    topic.stats.stageStatus
  );
  const [savingStatus, setSavingStatus] = useState(false);
  const [statusFeedback, setStatusFeedback] = useState<string | null>(null);
  const [statusError, setStatusError] = useState<string | null>(null);
  const [activeQuestion, setActiveQuestion] =
    useState<QuestionWithProgress | null>(null);

  async function handleStatusUpdate(next: TopicStatus) {
    if (!authenticated) {
      setStatusError("Sign in to save topic completion status.");
      return;
    }

    setSavingStatus(true);
    setStatusError(null);
    setStatusFeedback(null);

    try {
      const res = await fetch(`/api/roadmap/${topic.slug}/progress`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ status: next }),
      });
      const data = await res.json();
      if (!res.ok) {
        setStatusError(data?.error ?? "Unable to update topic status.");
        return;
      }

      setTopicStatus(next);
      setStatusFeedback(
        next === "completed"
          ? `${topic.title} marked as Completed.`
          : next === "in_progress"
            ? `${topic.title} marked as In Progress.`
            : `${topic.title} reset to Not Started.`
      );
      router.refresh();
    } catch {
      setStatusError("Network error while saving topic status.");
    } finally {
      setSavingStatus(false);
    }
  }

  const unmetPrereqs = topic.prerequisites.filter((p) => !p.completed);

  return (
    <div className="space-y-8">
      {/* Breadcrumb */}
      <nav
        aria-label="Breadcrumb"
        className="flex flex-wrap items-center gap-2 text-xs font-medium text-ink-muted"
      >
        <Link href="/roadmap" className="hover:text-ink hover:underline">
          DSA Roadmap
        </Link>
        <span aria-hidden="true">/</span>
        <span>{topic.phase}</span>
        <span aria-hidden="true">/</span>
        <span className="text-ink">
          Topic {topic.order_index}: {topic.title}
        </span>
      </nav>

      {/* Topic Header */}
      <header className="rounded-2xl border border-line bg-surface p-6">
        <div className="flex flex-col gap-5 lg:flex-row lg:items-start lg:justify-between">
          <div className="space-y-2.5">
            <div className="flex flex-wrap items-center gap-2">
              <span className="inline-flex items-center gap-1.5 rounded-lg bg-brand-soft px-2.5 py-1 font-mono text-xs font-bold text-brand">
                <Layers className="h-3.5 w-3.5" aria-hidden="true" />
                Topic {topic.order_index} of 19
              </span>
              <StageBandBadge band={topic.difficulty_band} />
              <TopicStatusBadge status={topicStatus} />
              <span className="inline-flex items-center gap-1 rounded-full border border-line bg-elevated px-2.5 py-0.5 font-mono text-xs text-ink-secondary">
                <Clock className="h-3 w-3" aria-hidden="true" />
                ~{topic.estimated_hours} hrs
              </span>
              {isRecommendedNext ? (
                <span className="inline-flex items-center gap-1 rounded-full bg-brand px-2.5 py-0.5 text-xs font-semibold text-brand-ink">
                  <Sparkles className="h-3 w-3" aria-hidden="true" />
                  <span>Recommended Next</span>
                </span>
              ) : null}
            </div>

            <h1 className="text-2xl font-bold tracking-tight text-ink sm:text-3xl">
              {topic.title}
            </h1>
            <p className="max-w-3xl text-base text-ink-secondary">
              {topic.description}
            </p>

            {/* Subtopics */}
            {topic.subtopics.length > 0 ? (
              <div className="pt-2">
                <p className="mb-1.5 text-xs font-semibold uppercase tracking-wider text-ink-muted">
                  Subtopics Covered
                </p>
                <ul className="flex flex-wrap gap-1.5">
                  {topic.subtopics.map((sub) => (
                    <li
                      key={sub}
                      className="rounded-md border border-line bg-elevated px-2.5 py-1 text-xs font-medium text-ink"
                    >
                      {sub}
                    </li>
                  ))}
                </ul>
              </div>
            ) : null}
          </div>

          {/* Explicit Status Switcher + Overall Progress */}
          <div className="w-full shrink-0 space-y-4 lg:w-72">
            <ProgressBar
              label={`${topic.stats.completedConcepts}/${topic.stats.totalConcepts} concepts · ${topic.stats.solvedQuestions}/${topic.stats.totalQuestions} solved`}
              value={topic.stats.completionPercent}
              max={100}
              accent={topicStatus === "completed" ? "success" : "brand"}
            />

            <fieldset className="space-y-1.5">
              <legend className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
                Topic Status
              </legend>
              <div className="grid grid-cols-3 gap-1.5">
                {TOPIC_STATUS_OPTIONS.map((opt) => (
                  <button
                    key={opt.value}
                    type="button"
                    aria-pressed={topicStatus === opt.value}
                    disabled={savingStatus}
                    onClick={() => handleStatusUpdate(opt.value)}
                    className={`min-h-9 rounded-lg border px-2 text-xs font-semibold transition-colors cursor-pointer disabled:opacity-60 ${
                      topicStatus === opt.value
                        ? "border-brand bg-brand text-brand-ink"
                        : "border-line bg-elevated text-ink-secondary hover:bg-subtle hover:text-ink"
                    }`}
                  >
                    {opt.label}
                  </button>
                ))}
              </div>
            </fieldset>
          </div>
        </div>

        {/* Feedback / Error */}
        <div className="mt-4 space-y-2">
          <div role="status" aria-live="polite">
            {statusFeedback ? (
              <p className="rounded-lg border border-success/40 bg-success-soft px-3 py-2 text-xs font-semibold text-success">
                {statusFeedback}
              </p>
            ) : null}
          </div>
          {statusError ? (
            <div
              role="alert"
              className="flex items-start gap-2 rounded-lg border border-danger/40 bg-danger-soft px-3 py-2 text-xs font-medium text-danger"
            >
              <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
              <span>{statusError}</span>
            </div>
          ) : null}
        </div>
      </header>

      {/* Prerequisites Panel (Never blocks access!) */}
      <section
        aria-labelledby="prerequisites-heading"
        className="rounded-2xl border border-line bg-surface p-5"
      >
        <div className="flex flex-col gap-3 sm:flex-row sm:items-center sm:justify-between">
          <div>
            <h2
              id="prerequisites-heading"
              className="flex items-center gap-2 text-sm font-bold text-ink"
            >
              <GitBranch className="h-4 w-4 text-brand" aria-hidden="true" />
              <span>Recommended Prerequisites</span>
            </h2>
            <p className="mt-0.5 text-xs text-ink-muted">
              {topic.prerequisites.length === 0
                ? "This is a root foundational topic—no prior prerequisites required."
                : unmetPrereqs.length === 0
                  ? "All recommended prerequisites are ready."
                  : "Earlier prerequisites are still incomplete, and you are free to study this topic right now."}
            </p>
          </div>

          <div className="flex flex-wrap gap-2">
            {topic.prerequisites.length === 0 ? (
              <span className="inline-flex items-center gap-1 rounded-full border border-success/30 bg-success-soft px-3 py-1 text-xs font-semibold text-success">
                <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />
                <span>Starting Topic</span>
              </span>
            ) : (
              topic.prerequisites.map((pre) => (
                <Link
                  key={pre.slug}
                  href={`/roadmap/${pre.slug}`}
                  className={`inline-flex min-h-9 items-center gap-1.5 rounded-lg border px-3 text-xs font-semibold transition-colors hover:border-brand ${
                    pre.completed
                      ? "border-success/30 bg-success-soft text-success"
                      : "border-line bg-elevated text-ink-secondary hover:text-ink"
                  }`}
                >
                  <span>
                    #{pre.orderIndex} {pre.title}
                  </span>
                  {pre.completed ? (
                    <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />
                  ) : null}
                </Link>
              ))
            )}
          </div>
        </div>
      </section>

      {/* Step 1: Concepts */}
      <section
        aria-labelledby="topic-concepts-heading"
        className="rounded-2xl border border-line bg-surface p-6"
      >
        <h2
          id="topic-concepts-heading"
          className="flex items-center gap-2 text-lg font-bold text-ink"
        >
          <BookOpen className="h-5 w-5 text-brand" aria-hidden="true" />
          <span>Step 1 — Learn Topic Concepts</span>
        </h2>
        <p className="mt-1 text-sm text-ink-muted">
          Read the concept guide, trace the walkthrough, and review the Java
          pattern templates.
        </p>

        <div className="mt-4 grid grid-cols-1 gap-4 md:grid-cols-2">
          {topic.concepts.map((concept) => (
            <Link
              key={concept.id}
              href={`/concepts/${concept.slug}`}
              className="group flex min-w-0 flex-col justify-between gap-2 rounded-xl border border-line bg-elevated p-4 transition-colors hover:border-brand"
            >
              <div className="flex items-start justify-between gap-2">
                <h3 className="font-bold text-ink group-hover:text-brand">
                  {concept.title}
                </h3>
                <ConceptStatusBadge status={concept.progress.status} />
              </div>
              <p className="text-sm text-ink-secondary">{concept.summary}</p>
              <div className="flex items-center justify-between pt-1 font-mono text-xs text-ink-muted">
                <span>
                  {concept.read_time_minutes} min · {concept.time_complexity}
                </span>
                <span className="font-sans font-semibold text-brand">
                  Study Guide →
                </span>
              </div>
            </Link>
          ))}
        </div>
      </section>

      {/* Step 2: Recommended Problems */}
      <section
        aria-labelledby="topic-questions-heading"
        className="rounded-2xl border border-line bg-surface p-6"
      >
        <h2 id="topic-questions-heading" className="text-lg font-bold text-ink">
          Step 2 — Solve Ordered Practice Problems
        </h2>
        <p className="mt-1 text-sm text-ink-muted">
          Solve these curated LeetCode problems in sequence and log your
          confidence & notes.
        </p>

        <ol className="mt-4 divide-y divide-line rounded-xl border border-line">
          {topic.questions.map((q) => (
            <li
              key={q.id}
              className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between"
            >
              <div className="min-w-0 space-y-1">
                <div className="flex flex-wrap items-center gap-2">
                  <span className="inline-flex h-6 min-w-6 items-center justify-center rounded-md bg-elevated px-1.5 font-mono text-xs font-bold text-ink-secondary">
                    {q.order_index}
                  </span>
                  <span className="font-mono text-xs text-ink-muted">
                    LC #{q.leetcode_number}
                  </span>
                  <span className="font-semibold text-ink">{q.title}</span>
                  <DifficultyBadge difficulty={q.difficulty} />
                  <QuestionStatusBadge status={q.progress.status} />
                </div>
                <p className="text-xs text-ink-secondary">{q.why_recommended}</p>
                <p className="text-xs text-ink-muted">
                  Pattern: <strong>{q.pattern_name}</strong> · Time:{" "}
                  <span className="font-mono">{q.expected_time_complexity}</span>{" "}
                  · Est. {q.estimated_minutes}m
                </p>
              </div>

              <div className="flex shrink-0 flex-wrap items-center gap-2">
                <a
                  href={q.leetcode_url}
                  target="_blank"
                  rel="noopener noreferrer"
                  className="inline-flex min-h-9 items-center gap-1 rounded-lg border border-line bg-surface px-3 text-xs font-medium text-ink-secondary hover:bg-elevated hover:text-ink"
                >
                  <span>LeetCode</span>
                  <ExternalLink className="h-3 w-3" aria-hidden="true" />
                </a>
                <button
                  type="button"
                  onClick={() => setActiveQuestion(q)}
                  className="inline-flex min-h-9 items-center rounded-lg bg-brand px-3.5 text-xs font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
                >
                  {q.progress.status === "todo" ? "Log Practice" : "Edit Log"}
                </button>
              </div>
            </li>
          ))}
        </ol>
      </section>

      {/* Previous / Next Topic Navigation */}
      <nav
        aria-label="Topic sequence navigation"
        className="flex flex-wrap items-center justify-between gap-4 border-t border-line pt-6"
      >
        {prevTopic ? (
          <Link
            href={`/roadmap/${prevTopic.slug}`}
            className="inline-flex min-h-11 items-center gap-2 rounded-xl border border-line bg-surface px-4 text-sm font-semibold text-ink hover:bg-elevated"
          >
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
            <span>
              #{prevTopic.orderIndex} {prevTopic.title}
            </span>
          </Link>
        ) : (
          <Link
            href="/roadmap"
            className="inline-flex min-h-11 items-center gap-2 rounded-xl border border-line bg-surface px-4 text-sm font-semibold text-ink hover:bg-elevated"
          >
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
            <span>Back to Roadmap</span>
          </Link>
        )}

        {nextTopic ? (
          <Link
            href={`/roadmap/${nextTopic.slug}`}
            className="inline-flex min-h-11 items-center gap-2 rounded-xl bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
          >
            <span>
              Next: #{nextTopic.orderIndex} {nextTopic.title}
            </span>
            <ArrowRight className="h-4 w-4" aria-hidden="true" />
          </Link>
        ) : null}
      </nav>

      <QuestionPracticeDialog
        question={activeQuestion}
        open={activeQuestion !== null}
        authenticated={authenticated}
        defaultLanguage={profile?.preferred_language}
        onClose={() => setActiveQuestion(null)}
        onSaved={() => router.refresh()}
      />
    </div>
  );
}
