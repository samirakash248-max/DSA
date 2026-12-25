"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useState } from "react";
import {
  AlertCircle,
  ArrowLeft,
  ArrowRight,
  Bookmark,
  Check,
  CheckCircle2,
  Clock,
  Compass,
  Copy,
  ExternalLink,
  Lightbulb,
  ListChecks,
  Save,
  ShieldAlert,
  Sparkles,
} from "lucide-react";
import { ConceptDiagram } from "@/components/concepts/ConceptDiagram";
import { QuestionPracticeDialog } from "@/components/questions/QuestionPracticeDialog";
import { DsaTutorPanel } from "@/components/tutor/DsaTutorPanel";
import { ModalDialog } from "@/components/ui/ModalDialog";
import {
  ConceptStatusBadge,
  DifficultyBadge,
  QuestionStatusBadge,
} from "@/components/ui/StatusBadges";
import type {
  ConceptStatus,
  ConceptWithProgress,
  ProfileRow,
  ProgrammingLanguage,
  QuestionWithProgress,
} from "@/types/database";

const LANGUAGE_REGISTRY: Array<{ key: ProgrammingLanguage; label: string }> = [
  { key: "java", label: "Java" },
  { key: "python", label: "Python" },
  { key: "typescript", label: "TypeScript" },
  { key: "cpp", label: "C++" },
];

interface ConceptDetailViewProps {
  authenticated: boolean;
  profile: ProfileRow | null;
  concept: ConceptWithProgress;
  relatedQuestions: QuestionWithProgress[];
  prevConcept: { slug: string; title: string } | null;
  nextConcept: { slug: string; title: string } | null;
}

export function ConceptDetailView({
  authenticated,
  profile,
  concept,
  relatedQuestions,
  prevConcept,
  nextConcept,
}: ConceptDetailViewProps) {
  const router = useRouter();

  const availableLanguages = LANGUAGE_REGISTRY.filter((lang) => {
    const snippet = concept.code_snippets?.[lang.key];
    return typeof snippet === "string" && snippet.trim().length > 0;
  });

  const preferredLang = profile?.preferred_language ?? "java";
  const initialLang: ProgrammingLanguage = availableLanguages.some(
    (l) => l.key === preferredLang
  )
    ? preferredLang
    : availableLanguages[0]?.key ?? "java";

  const [status, setStatus] = useState<ConceptStatus>(concept.progress.status);
  const [bookmarked, setBookmarked] = useState<boolean>(
    concept.progress.bookmarked
  );
  const [notes, setNotes] = useState<string>(concept.progress.notes);
  const [activeTab, setActiveTab] = useState<ProgrammingLanguage>(initialLang);
  const [copied, setCopied] = useState(false);
  const [saving, setSaving] = useState(false);
  const [feedback, setFeedback] = useState<string | null>(null);
  const [error, setError] = useState<string | null>(null);
  const [errorScope, setErrorScope] = useState<"header" | "notes">("header");
  const [retryAction, setRetryAction] = useState<(() => Promise<void>) | null>(
    null
  );

  const [practiceModalOpen, setPracticeModalOpen] = useState(false);
  const [activeQuestion, setActiveQuestion] =
    useState<QuestionWithProgress | null>(null);

  async function persistPatch(
    payload: {
      status?: ConceptStatus;
      bookmarked?: boolean;
      notes?: string;
    },
    successMsg: string,
    scope: "header" | "notes" = "header"
  ): Promise<boolean> {
    if (!authenticated) {
      setErrorScope(scope);
      setRetryAction(null);
      setError("Sign in to save your concept progress and study notes.");
      return false;
    }

    setSaving(true);
    setError(null);
    setFeedback(null);
    setRetryAction(null);

    try {
      const res = await fetch(`/api/concepts/${concept.slug}/progress`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
      const data = await res.json().catch(() => null);
      if (!res.ok) {
        setErrorScope(scope);
        setError(data?.error ?? "Unable to save concept progress. Please retry.");
        return false;
      }
      setFeedback(successMsg);
      router.refresh();
      return true;
    } catch {
      setErrorScope(scope);
      setError("Network error while saving concept progress. Please retry.");
      return false;
    } finally {
      setSaving(false);
    }
  }

  async function handleStatusChange(next: ConceptStatus) {
    const prev = status;
    const ok = await persistPatch(
      { status: next },
      next === "completed"
        ? "Lesson marked as understood! You can revisit this lesson anytime."
        : next === "in_progress"
          ? "Lesson set to In Progress for review."
          : "Lesson reset to Not Started.",
      "header"
    );
    if (ok) {
      setStatus(next);
    } else {
      setStatus(prev);
      setRetryAction(() => () => handleStatusChange(next));
    }
  }

  async function saveBookmarkAttempt(next: boolean, prev: boolean) {
    const ok = await persistPatch(
      { bookmarked: next },
      next ? "Added to bookmarked lessons." : "Removed bookmark.",
      "header"
    );
    if (ok) {
      setBookmarked(next);
    } else {
      setBookmarked(prev);
      setRetryAction(() => () => saveBookmarkAttempt(next, prev));
    }
  }

  async function handleBookmarkToggle() {
    const prev = bookmarked;
    await saveBookmarkAttempt(!prev, prev);
  }

  async function saveNotesAttempt(draft: string) {
    const ok = await persistPatch({ notes: draft }, "Study notes saved.", "notes");
    if (!ok) {
      setRetryAction(() => () => saveNotesAttempt(draft));
    }
  }

  async function handleNotesSave(e: React.FormEvent) {
    e.preventDefault();
    await saveNotesAttempt(notes);
  }

  async function handleCopyCode() {
    const code = concept.code_snippets[activeTab] ?? concept.code_snippets.java;
    try {
      await navigator.clipboard.writeText(code);
      setCopied(true);
      setTimeout(() => setCopied(false), 1800);
    } catch {
      setError("Unable to access clipboard in this browser.");
    }
  }

  function handleTabKeyDown(e: React.KeyboardEvent<HTMLButtonElement>) {
    if (availableLanguages.length <= 1) return;
    const currentIndex = availableLanguages.findIndex((l) => l.key === activeTab);
    if (e.key === "ArrowRight") {
      e.preventDefault();
      const next = availableLanguages[(currentIndex + 1) % availableLanguages.length];
      setActiveTab(next.key);
    } else if (e.key === "ArrowLeft") {
      e.preventDefault();
      const prev =
        availableLanguages[
          (currentIndex - 1 + availableLanguages.length) % availableLanguages.length
        ];
      setActiveTab(prev.key);
    }
  }

  const activeCode =
    concept.code_snippets[activeTab] ?? concept.code_snippets.java;

  return (
    <article className="mx-auto max-w-[74ch] space-y-8">
      {/* Breadcrumb */}
      <nav
        aria-label="Breadcrumb"
        className="flex flex-wrap items-center gap-2 text-xs font-medium text-ink-muted"
      >
        <Link href="/concepts" className="hover:text-ink hover:underline">
          Concepts Library
        </Link>
        <span aria-hidden="true">/</span>
        <Link
          href={`/roadmap/${concept.stageSlug}`}
          className="hover:text-ink hover:underline"
        >
          Topic {concept.stageOrderIndex}: {concept.stageTitle}
        </Link>
        <span aria-hidden="true">/</span>
        <span className="text-ink">{concept.title}</span>
      </nav>

      {/* Lesson Header & Unmistakable Study Completion Action */}
      <header className="dsa-card rounded-2xl p-6 sm:p-7">
        <div className="space-y-4">
          <div className="flex flex-wrap items-center gap-2">
            <span className="rounded-md border border-line bg-elevated px-2.5 py-0.5 text-xs font-semibold text-ink-secondary">
              {concept.category}
            </span>
            <span className="rounded-md bg-brand-soft px-2.5 py-0.5 text-xs font-semibold text-brand">
              Topic {concept.stageOrderIndex}: {concept.stageTitle}
            </span>
            <ConceptStatusBadge status={status} />
            <span className="inline-flex items-center gap-1 rounded-full border border-line bg-elevated px-2.5 py-0.5 font-mono text-xs tabular-nums text-ink-secondary">
              <Clock className="h-3 w-3" aria-hidden="true" />
              {concept.read_time_minutes} min read
            </span>
          </div>

          <div className="space-y-2">
            <h1 className="text-2xl font-bold tracking-tight text-ink sm:text-3xl">
              {concept.title}
            </h1>
            <p className="dsa-prose text-base leading-relaxed text-ink-secondary">
              {concept.summary}
            </p>
          </div>

          {/* Primary Action Bar */}
          <div className="flex flex-wrap items-center gap-2.5 border-t border-line pt-4">
            {status !== "completed" ? (
              <button
                type="button"
                disabled={saving}
                onClick={() => handleStatusChange("completed")}
                className="inline-flex min-h-11 items-center gap-2 rounded-xl bg-brand px-5 text-sm font-semibold text-brand-ink shadow-sm hover:bg-brand-hover disabled:opacity-60 cursor-pointer"
              >
                <CheckCircle2 className="h-4 w-4" aria-hidden="true" />
                <span>Mark as understood</span>
              </button>
            ) : (
              <button
                type="button"
                disabled={saving}
                onClick={() => handleStatusChange("in_progress")}
                className="inline-flex min-h-11 items-center gap-2 rounded-xl border border-success/40 bg-success-soft px-5 text-sm font-semibold text-success hover:opacity-90 disabled:opacity-60 cursor-pointer"
              >
                <CheckCircle2 className="h-4 w-4" aria-hidden="true" />
                <span>Understood (Review again)</span>
              </button>
            )}

            <button
              type="button"
              onClick={() => setPracticeModalOpen(true)}
              className="inline-flex min-h-11 items-center gap-1.5 rounded-xl border border-brand/35 bg-brand-soft px-4 text-sm font-semibold text-brand hover:bg-brand hover:text-brand-ink transition-colors cursor-pointer"
            >
              <ListChecks className="h-4 w-4" aria-hidden="true" />
              <span>Practice this concept</span>
            </button>

            <button
              type="button"
              aria-pressed={bookmarked}
              aria-label={bookmarked ? "Remove bookmark" : "Bookmark lesson"}
              disabled={saving}
              onClick={handleBookmarkToggle}
              className={`inline-flex min-h-11 min-w-11 items-center justify-center rounded-xl border transition-colors cursor-pointer ${
                bookmarked
                  ? "border-brand bg-brand-soft text-brand"
                  : "border-line bg-surface text-ink-secondary hover:bg-elevated hover:text-ink"
              }`}
            >
              <Bookmark
                className={`h-4 w-4 ${bookmarked ? "fill-current" : ""}`}
                aria-hidden="true"
              />
            </button>
          </div>
        </div>

        <div className="mt-4 space-y-2">
          <div role="status" aria-live="polite">
            {feedback ? (
              <p className="rounded-lg border border-success/40 bg-success-soft px-3 py-2 text-xs font-semibold text-success">
                {feedback}
              </p>
            ) : null}
          </div>
          {error && errorScope === "header" ? (
            <div
              role="alert"
              className="flex flex-wrap items-center justify-between gap-2 rounded-lg border border-danger/40 bg-danger-soft px-3 py-2 text-xs font-medium text-danger"
            >
              <div className="flex items-start gap-2">
                <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
                <span>{error}</span>
              </div>
              {retryAction ? (
                <button
                  type="button"
                  disabled={saving}
                  onClick={() => void retryAction()}
                  className="inline-flex min-h-8 items-center rounded-md border border-danger/40 bg-surface px-2.5 text-xs font-semibold text-danger hover:bg-elevated disabled:opacity-60 cursor-pointer"
                >
                  Retry
                </button>
              ) : null}
            </div>
          ) : null}
        </div>
      </header>

      {/* 1. What It Means */}
      <section
        aria-labelledby="what-it-means-heading"
        className="dsa-card rounded-2xl p-6 sm:p-7 space-y-4"
      >
        <h2
          id="what-it-means-heading"
          className="text-lg font-bold tracking-tight text-ink"
        >
          What the concept means
        </h2>
        <p className="dsa-prose text-[15px] leading-[1.7] text-ink-secondary sm:text-base sm:leading-[1.7]">
          {concept.overview}
        </p>
        <div className="rounded-xl border border-brand/25 bg-brand-soft/65 p-4">
          <p className="flex items-center gap-1.5 text-xs font-bold uppercase tracking-wider text-brand">
            <Lightbulb className="h-3.5 w-3.5" aria-hidden="true" />
            <span>Mental Model</span>
          </p>
          <p className="dsa-prose mt-1.5 text-sm leading-relaxed text-ink-secondary">
            {concept.intuition}
          </p>
        </div>
      </section>

      {/* 2. Why It Is Useful & Complexity */}
      <section
        aria-labelledby="why-useful-heading"
        className="dsa-card rounded-2xl p-6 sm:p-7 space-y-5"
      >
        <div>
          <h2
            id="why-useful-heading"
            className="text-lg font-bold tracking-tight text-ink"
          >
            Why it is useful
          </h2>
          <p className="dsa-prose mt-2.5 text-[15px] leading-[1.7] text-ink-secondary sm:text-base sm:leading-[1.7]">
            {concept.why_useful}
          </p>
        </div>

        <div className="grid grid-cols-1 gap-3 border-t border-line pt-4 sm:grid-cols-2">
          <div className="rounded-xl border border-line bg-elevated/70 p-3.5">
            <p className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
              Time Complexity
            </p>
            <p className="mt-1 font-mono text-sm font-bold text-ink">
              {concept.time_complexity}
            </p>
          </div>
          <div className="rounded-xl border border-line bg-elevated/70 p-3.5">
            <p className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
              Space Complexity
            </p>
            <p className="mt-1 font-mono text-sm font-bold text-ink">
              {concept.space_complexity}
            </p>
          </div>
        </div>
      </section>

      {/* Visual Diagram + How It Works Step by Step */}
      <section
        aria-labelledby="step-by-step-heading"
        className="dsa-card rounded-2xl p-6 sm:p-7 space-y-5"
      >
        <h2
          id="step-by-step-heading"
          className="text-lg font-bold tracking-tight text-ink"
        >
          How it works step by step
        </h2>

        <ConceptDiagram type={concept.diagram_type} title={concept.title} />

        <ol className="space-y-3">
          {concept.walkthrough_steps.map((step, index) => (
            <li
              key={step.title}
              className="rounded-xl border border-line bg-elevated/60 p-4"
            >
              <div className="flex items-start gap-3">
                <span className="inline-flex h-6 w-6 shrink-0 items-center justify-center rounded-full bg-brand font-mono text-xs font-bold text-brand-ink">
                  {index + 1}
                </span>
                <div className="min-w-0 flex-1 space-y-2">
                  <h3 className="text-sm font-bold text-ink">{step.title}</h3>
                  <p className="dsa-prose text-sm leading-relaxed text-ink-secondary">
                    {step.detail}
                  </p>
                  {step.visual ? (
                    <pre className="code-surface overflow-x-auto rounded-lg border border-line/40 p-3.5 font-mono text-xs leading-6">
                      <code>{step.visual}</code>
                    </pre>
                  ) : null}
                </div>
              </div>
            </li>
          ))}
        </ol>
      </section>

      {/* Small Worked Example */}
      {concept.worked_example?.trace?.length > 0 ? (
        <section
          aria-labelledby="worked-example-heading"
          className="dsa-card rounded-2xl p-6 sm:p-7 space-y-4"
        >
          <div className="flex flex-wrap items-center justify-between gap-2">
            <h2
              id="worked-example-heading"
              className="text-lg font-bold tracking-tight text-ink"
            >
              Small worked example
            </h2>
            <span className="rounded-md bg-brand-soft px-2.5 py-0.5 text-xs font-semibold text-brand">
              {concept.worked_example.title}
            </span>
          </div>

          <div className="rounded-xl border border-line bg-elevated/65 p-4 space-y-3">
            <p className="font-mono text-xs text-ink">
              <strong className="text-ink-muted uppercase">Input: </strong>
              {concept.worked_example.input}
            </p>
            <ol className="space-y-1.5 border-s-2 border-brand ps-4 font-mono text-xs leading-6 text-ink-secondary">
              {concept.worked_example.trace.map((line, i) => (
                <li key={i}>{line}</li>
              ))}
            </ol>
            <p className="font-mono text-xs text-success">
              <strong className="uppercase">Output: </strong>
              {concept.worked_example.output}
            </p>
          </div>
        </section>
      ) : null}

      {/* Code Example (Readable Chrome + Tabbed Languages) */}
      <section
        aria-labelledby="code-example-heading"
        className="dsa-card rounded-2xl p-6 sm:p-7 space-y-4"
      >
        <div className="flex flex-wrap items-center justify-between gap-2">
          <div>
            <h2
              id="code-example-heading"
              className="text-lg font-bold tracking-tight text-ink"
            >
              Code example
            </h2>
            <p className="mt-0.5 text-xs text-ink-muted">
              {availableLanguages.length === 1
                ? "Java reference implementation — additional languages are not yet available."
                : "Select a language tab to compare implementations."}
            </p>
          </div>
        </div>

        <div className="code-surface overflow-hidden rounded-xl border border-stone-700/75">
          <div className="flex flex-wrap items-center justify-between gap-2 border-b border-stone-700/80 bg-stone-950/60 px-4 py-2.5">
            {availableLanguages.length > 1 ? (
              <div
                role="tablist"
                aria-label="Code language"
                className="flex flex-wrap items-center gap-1"
              >
                {availableLanguages.map((lang) => (
                  <button
                    key={lang.key}
                    type="button"
                    role="tab"
                    id={`tab-${lang.key}`}
                    aria-selected={activeTab === lang.key}
                    tabIndex={activeTab === lang.key ? 0 : -1}
                    onClick={() => setActiveTab(lang.key)}
                    onKeyDown={handleTabKeyDown}
                    className={`min-h-8 rounded-md px-3 text-xs font-semibold transition-colors cursor-pointer ${
                      activeTab === lang.key
                        ? "bg-teal-500/20 text-teal-200 ring-1 ring-inset ring-teal-400/50"
                        : "text-stone-300 hover:bg-stone-800/90 hover:text-stone-50"
                    }`}
                  >
                    {lang.label}
                  </button>
                ))}
              </div>
            ) : (
              <span className="rounded-md bg-stone-800 px-2.5 py-1 font-mono text-xs font-semibold text-stone-200">
                {availableLanguages[0]?.label ?? "Java"}
              </span>
            )}

            <button
              type="button"
              onClick={handleCopyCode}
              className="inline-flex min-h-8 items-center gap-1.5 rounded-md border border-stone-600/80 bg-stone-800/85 px-3 text-xs font-semibold text-stone-200 hover:bg-stone-700 hover:text-stone-50 cursor-pointer"
            >
              {copied ? (
                <>
                  <Check className="h-3.5 w-3.5 text-teal-300" aria-hidden="true" />
                  <span>Copied</span>
                </>
              ) : (
                <>
                  <Copy className="h-3.5 w-3.5" aria-hidden="true" />
                  <span>Copy</span>
                </>
              )}
            </button>
          </div>

          <div
            role={availableLanguages.length > 1 ? "tabpanel" : undefined}
            aria-labelledby={
              availableLanguages.length > 1 ? `tab-${activeTab}` : undefined
            }
          >
            <pre className="overflow-x-auto p-5 font-mono text-[13px] leading-[1.65] text-stone-100 sm:text-sm">
              <code>{activeCode}</code>
            </pre>
          </div>
        </div>
      </section>

      {/* Common Mistakes & How to Recognize in LeetCode */}
      <div className="grid gap-6 sm:grid-cols-2">
        <section
          aria-labelledby="common-mistakes-heading"
          className="dsa-card rounded-2xl p-6"
        >
          <h2
            id="common-mistakes-heading"
            className="flex items-center gap-2 text-base font-bold text-ink"
          >
            <ShieldAlert className="h-5 w-5 text-warning" aria-hidden="true" />
            <span>Common mistakes</span>
          </h2>
          <ul className="mt-3 list-disc space-y-2 ps-5 text-sm leading-relaxed text-ink-secondary">
            {concept.common_pitfalls.map((item) => (
              <li key={item}>{item}</li>
            ))}
          </ul>
        </section>

        <section
          aria-labelledby="leetcode-signals-heading"
          className="dsa-card rounded-2xl p-6"
        >
          <h2
            id="leetcode-signals-heading"
            className="flex items-center gap-2 text-base font-bold text-ink"
          >
            <Compass className="h-5 w-5 text-brand" aria-hidden="true" />
            <span>How to recognize when to use it in LeetCode</span>
          </h2>
          <ul className="mt-3 space-y-2 text-sm leading-relaxed text-ink-secondary">
            {concept.when_to_use.map((signal) => (
              <li key={signal} className="flex items-start gap-2">
                <Sparkles
                  className="mt-0.5 h-4 w-4 shrink-0 text-brand"
                  aria-hidden="true"
                />
                <span>{signal}</span>
              </li>
            ))}
          </ul>
        </section>
      </div>

      {/* Optional AI Study Tutor */}
      <DsaTutorPanel
        contextType="concept"
        targetSlug={concept.slug}
        targetTitle={concept.title}
        authenticated={authenticated}
        fallbackMentalModel={concept.intuition}
        fallbackComplexity={`Time: ${concept.time_complexity} · Space: ${concept.space_complexity}`}
      />

      {/* Bottom Study Completion Callout */}
      <section
        aria-label="Lesson study completion"
        className="dsa-card flex flex-col gap-4 rounded-2xl border-brand/30 bg-brand-soft/50 p-5 sm:flex-row sm:items-center sm:justify-between"
      >
        <div className="space-y-1">
          <p className="text-sm font-bold text-ink">
            {status === "completed"
              ? "Lesson completed"
              : "Finished reading this guide?"}
          </p>
          <p className="text-xs text-ink-secondary">
            {status === "completed"
              ? "This concept is marked as understood. Jump straight into related problems below."
              : "Save your progress to unlock prioritized LeetCode problems for this concept."}
          </p>
        </div>
        <div className="flex shrink-0 flex-wrap items-center gap-2.5">
          {status !== "completed" ? (
            <button
              type="button"
              disabled={saving}
              onClick={() => handleStatusChange("completed")}
              className="inline-flex min-h-10 items-center gap-1.5 rounded-xl bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover disabled:opacity-60 cursor-pointer"
            >
              <CheckCircle2 className="h-4 w-4" aria-hidden="true" />
              <span>Complete this lesson</span>
            </button>
          ) : (
            <Link
              href={`/questions?concept=${concept.slug}`}
              className="inline-flex min-h-10 items-center gap-1.5 rounded-xl bg-success px-4 text-sm font-semibold text-brand-ink hover:opacity-90"
            >
              <ListChecks className="h-4 w-4" aria-hidden="true" />
              <span>Open Practice Questions</span>
            </Link>
          )}
        </div>
      </section>

      {/* Related Practice Questions */}
      <section
        aria-labelledby="practice-problems-heading"
        className="rounded-2xl border border-line bg-surface p-6"
      >
        <div className="flex flex-wrap items-center justify-between gap-3">
          <div>
            <h2 id="practice-problems-heading" className="text-lg font-bold text-ink">
              Related practice questions ({relatedQuestions.length})
            </h2>
            <p className="mt-1 text-sm text-ink-muted">
              {status === "completed"
                ? `Concept marked as understood—practice these prioritized problems or open them in `
                : `Reinforce ${concept.title} by solving these recommended LeetCode problems.`}
              {status === "completed" ? (
                <Link
                  href={`/questions?concept=${concept.slug}`}
                  className="font-semibold text-brand hover:underline"
                >
                  Recommended Questions
                </Link>
              ) : null}
            </p>
          </div>
          <button
            type="button"
            onClick={() => setPracticeModalOpen(true)}
            className="inline-flex min-h-10 items-center gap-1.5 rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
          >
            <ListChecks className="h-4 w-4" aria-hidden="true" />
            <span>Practice this concept</span>
          </button>
        </div>

        <ol className="mt-4 divide-y divide-line rounded-xl border border-line">
          {relatedQuestions.map((q) => (
            <li
              key={q.id}
              className="flex flex-col gap-3 p-4 sm:flex-row sm:items-center sm:justify-between"
            >
              <div className="space-y-1">
                <div className="flex flex-wrap items-center gap-2">
                  <span className="font-mono text-xs font-semibold text-ink-muted">
                    #{q.leetcode_number}
                  </span>
                  <span className="font-semibold text-ink">{q.title}</span>
                  <DifficultyBadge difficulty={q.difficulty} />
                  <QuestionStatusBadge status={q.progress.status} />
                </div>
                <p className="text-xs text-ink-secondary">{q.why_recommended}</p>
              </div>
              <div className="flex shrink-0 items-center gap-2">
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
                  className="inline-flex min-h-9 items-center rounded-lg bg-brand px-3 text-xs font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
                >
                  Log Practice
                </button>
              </div>
            </li>
          ))}
        </ol>
      </section>

      {/* Personal Study Notes */}
      <section
        aria-labelledby="notes-heading"
        className="rounded-2xl border border-line bg-surface p-6"
      >
        <h2 id="notes-heading" className="text-base font-bold text-ink">
          Personal study notes
        </h2>
        <form onSubmit={handleNotesSave} className="mt-3 space-y-3">
          <label htmlFor="concept-notes" className="visually-hidden">
            Personal notes for {concept.title}
          </label>
          <textarea
            id="concept-notes"
            rows={3}
            maxLength={5000}
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            placeholder="Summarize the key trick or edge case in your own words..."
            className="dsa-input w-full min-h-24 resize-y"
          />
          <div className="flex flex-wrap items-center justify-between gap-3">
            {error && errorScope === "notes" ? (
              <div
                role="alert"
                className="flex flex-1 flex-wrap items-center justify-between gap-2 rounded-lg border border-danger/40 bg-danger-soft px-3 py-2 text-xs font-medium text-danger"
              >
                <div className="flex items-start gap-2">
                  <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
                  <span>{error}</span>
                </div>
                {retryAction ? (
                  <button
                    type="button"
                    disabled={saving}
                    onClick={() => void retryAction()}
                    className="inline-flex min-h-8 items-center rounded-md border border-danger/40 bg-surface px-2.5 text-xs font-semibold text-danger hover:bg-elevated disabled:opacity-60 cursor-pointer"
                  >
                    Retry
                  </button>
                ) : null}
              </div>
            ) : <span />}
            <button
              type="submit"
              disabled={saving || !authenticated}
              className="inline-flex min-h-10 items-center gap-2 rounded-lg border border-line-strong bg-surface px-4 text-sm font-semibold text-ink hover:bg-elevated disabled:opacity-60 cursor-pointer"
            >
              <Save className="h-4 w-4" aria-hidden="true" />
              <span>
                {saving
                  ? "Saving..."
                  : authenticated
                    ? "Save Notes"
                    : "Sign in to Save Notes"}
              </span>
            </button>
          </div>
        </form>
      </section>

      {/* Previous / Next Lesson Navigation */}
      <nav
        aria-label="Lesson sequence navigation"
        className="flex flex-wrap items-center justify-between gap-4 border-t border-line pt-6"
      >
        {prevConcept ? (
          <Link
            href={`/concepts/${prevConcept.slug}`}
            className="inline-flex min-h-11 items-center gap-2 rounded-xl border border-line bg-surface px-4 text-sm font-semibold text-ink hover:bg-elevated"
          >
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
            <span>Previous lesson: {prevConcept.title}</span>
          </Link>
        ) : (
          <Link
            href="/concepts"
            className="inline-flex min-h-11 items-center gap-2 rounded-xl border border-line bg-surface px-4 text-sm font-semibold text-ink hover:bg-elevated"
          >
            <ArrowLeft className="h-4 w-4" aria-hidden="true" />
            <span>All Concepts</span>
          </Link>
        )}

        {nextConcept ? (
          <Link
            href={`/concepts/${nextConcept.slug}`}
            className="inline-flex min-h-11 items-center gap-2 rounded-xl bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
          >
            <span>Next lesson: {nextConcept.title}</span>
            <ArrowRight className="h-4 w-4" aria-hidden="true" />
          </Link>
        ) : null}
      </nav>

      {/* Practice This Concept Modal */}
      <ModalDialog
        open={practiceModalOpen}
        onClose={() => setPracticeModalOpen(false)}
        title={`Practice: ${concept.title}`}
        description="Recommended LeetCode problems mapped directly to this lesson."
      >
        <div className="space-y-3">
          {relatedQuestions.length === 0 ? (
            <p className="text-sm text-ink-muted">
              No practice problems linked to this lesson yet.
            </p>
          ) : (
            <ol className="divide-y divide-line rounded-xl border border-line">
              {relatedQuestions.map((q) => (
                <li
                  key={q.id}
                  className="flex flex-col gap-3 p-3.5 sm:flex-row sm:items-center sm:justify-between"
                >
                  <div className="space-y-1">
                    <div className="flex flex-wrap items-center gap-2">
                      <span className="font-mono text-xs font-semibold text-ink-muted">
                        #{q.leetcode_number}
                      </span>
                      <span className="font-semibold text-ink">{q.title}</span>
                      <DifficultyBadge difficulty={q.difficulty} />
                      <QuestionStatusBadge status={q.progress.status} />
                    </div>
                    <p className="text-xs text-ink-muted">
                      {q.pattern_name} · ~{q.estimated_minutes} min
                    </p>
                  </div>
                  <div className="flex shrink-0 items-center gap-2">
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
                      onClick={() => {
                        setPracticeModalOpen(false);
                        setActiveQuestion(q);
                      }}
                      className="inline-flex min-h-9 items-center rounded-lg bg-brand px-3 text-xs font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
                    >
                      Log
                    </button>
                  </div>
                </li>
              ))}
            </ol>
          )}
        </div>
      </ModalDialog>

      <QuestionPracticeDialog
        question={activeQuestion}
        open={activeQuestion !== null}
        authenticated={authenticated}
        defaultLanguage={profile?.preferred_language}
        onClose={() => setActiveQuestion(null)}
        onSaved={() => router.refresh()}
      />
    </article>
  );
}
