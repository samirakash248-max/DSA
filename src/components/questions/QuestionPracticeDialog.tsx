"use client";

import Link from "next/link";
import { useState } from "react";
import {
  AlertCircle,
  Bookmark,
  CheckCircle2,
  ChevronDown,
  ChevronUp,
  ExternalLink,
  Lightbulb,
} from "lucide-react";
import { DsaTutorPanel } from "@/components/tutor/DsaTutorPanel";
import { ModalDialog } from "@/components/ui/ModalDialog";
import { DifficultyBadge } from "@/components/ui/StatusBadges";
import type {
  ProgrammingLanguage,
  QuestionStatus,
  QuestionWithProgress,
} from "@/types/database";

interface QuestionPracticeDialogProps {
  question: QuestionWithProgress | null;
  open: boolean;
  authenticated: boolean;
  defaultLanguage?: ProgrammingLanguage;
  onClose: () => void;
  onSaved: () => void;
}

const STATUS_OPTIONS: Array<{ value: QuestionStatus; label: string }> = [
  { value: "todo", label: "To Do" },
  { value: "attempted", label: "Attempted" },
  { value: "solved", label: "Solved" },
  { value: "review", label: "Needs Review" },
];

const LANGUAGE_OPTIONS: Array<{
  value: ProgrammingLanguage;
  label: string;
  available: boolean;
}> = [
  { value: "java", label: "Java", available: true },
  { value: "python", label: "Python (No examples yet)", available: false },
  { value: "typescript", label: "TypeScript (No examples yet)", available: false },
  { value: "cpp", label: "C++ (No examples yet)", available: false },
];

export function QuestionPracticeDialog({
  question,
  open,
  authenticated,
  defaultLanguage = "java",
  onClose,
  onSaved,
}: QuestionPracticeDialogProps) {
  if (!question) return null;

  return (
    <ModalDialog
      open={open}
      onClose={onClose}
      title={`#${question.leetcode_number} ${question.title}`}
      description={`${question.stageTitle} • Pattern: ${question.pattern_name}`}
    >
      <QuestionPracticeForm
        key={`${question.id}-${question.progress.updatedAt ?? "new"}`}
        question={question}
        authenticated={authenticated}
        defaultLanguage={defaultLanguage}
        onClose={onClose}
        onSaved={onSaved}
      />
    </ModalDialog>
  );
}

function QuestionPracticeForm({
  question,
  authenticated,
  defaultLanguage,
  onClose,
  onSaved,
}: {
  question: QuestionWithProgress;
  authenticated: boolean;
  defaultLanguage: ProgrammingLanguage;
  onClose: () => void;
  onSaved: () => void;
}) {
  const [status, setStatus] = useState<QuestionStatus>(question.progress.status);
  const [confidence, setConfidence] = useState<number | null>(
    question.progress.confidence
  );
  const [sessionMinutes, setSessionMinutes] = useState<string>("0");
  const [language, setLanguage] = useState<ProgrammingLanguage>(
    question.progress.solutionLanguage ?? defaultLanguage
  );
  const [bookmarked, setBookmarked] = useState(question.progress.bookmarked);
  const [notes, setNotes] = useState(question.progress.notes);
  const [showHint, setShowHint] = useState(false);
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [canRetrySave, setCanRetrySave] = useState(false);

  async function executeSave() {
    if (!authenticated) {
      setCanRetrySave(false);
      setError("Sign in to save your problem progress.");
      return;
    }

    const parsedMinutes = Number(sessionMinutes);
    if (
      Number.isNaN(parsedMinutes) ||
      !Number.isInteger(parsedMinutes) ||
      parsedMinutes < 0 ||
      parsedMinutes > 600
    ) {
      setCanRetrySave(false);
      setError("Session minutes must be a whole number between 0 and 600.");
      return;
    }

    setSaving(true);
    setError(null);
    setCanRetrySave(false);

    try {
      const res = await fetch(`/api/questions/${question.id}/progress`, {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({
          status,
          confidence,
          timeSpentMinutes: parsedMinutes,
          incrementAttempt:
            status !== "todo" &&
            status === question.progress.status &&
            parsedMinutes > 0,
          solutionLanguage: language,
          notes,
          bookmarked,
        }),
      });

      const data = await res.json().catch(() => null);
      if (!res.ok) {
        setCanRetrySave(true);
        setError(data?.error ?? "Unable to save progress. Please retry.");
        return;
      }

      onSaved();
      onClose();
    } catch {
      setCanRetrySave(true);
      setError("Network error while saving progress. Please try again.");
    } finally {
      setSaving(false);
    }
  }

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    await executeSave();
  }

  return (
    <div className="space-y-5">
      <div className="flex flex-wrap items-center justify-between gap-3 rounded-xl border border-line bg-elevated p-3.5">
        <div className="flex flex-wrap items-center gap-2">
          <DifficultyBadge difficulty={question.difficulty} />
          <span className="rounded-md border border-line bg-surface px-2 py-0.5 font-mono text-xs text-ink-secondary">
            Time: {question.expected_time_complexity}
          </span>
          <span className="rounded-md border border-line bg-surface px-2 py-0.5 font-mono text-xs text-ink-secondary">
            Space: {question.expected_space_complexity}
          </span>
        </div>
        <a
          href={question.leetcode_url}
          target="_blank"
          rel="noopener noreferrer"
          className="inline-flex min-h-9 items-center gap-1.5 rounded-lg bg-brand px-3 py-1.5 text-xs font-semibold text-brand-ink hover:bg-brand-hover"
        >
          <span>Open on LeetCode</span>
          <ExternalLink className="h-3.5 w-3.5" aria-hidden="true" />
        </a>
      </div>

      <div className="space-y-2 text-sm text-ink-secondary">
        <p>{question.why_recommended}</p>
        {question.additional_patterns && question.additional_patterns.length > 0 ? (
          <div className="flex flex-wrap items-center gap-1.5 pt-0.5">
            <span className="text-xs font-semibold text-ink-muted">
              Additional patterns:
            </span>
            {question.additional_patterns.map((pat) => (
              <span
                key={pat}
                className="rounded-md border border-line bg-elevated px-2 py-0.5 text-xs text-ink-secondary"
              >
                {pat}
              </span>
            ))}
          </div>
        ) : null}
        {question.conceptSlug && question.conceptTitle ? (
          <p>
            {question.conceptStatus === "completed" ? (
              <>
                Main concept (understood):{" "}
                <Link
                  href={`/concepts/${question.conceptSlug}`}
                  onClick={onClose}
                  className="font-semibold text-brand underline underline-offset-2 hover:text-brand-hover"
                >
                  {question.conceptTitle}
                </Link>
              </>
            ) : (
              <>
                Main concept (not yet understood):{" "}
                <Link
                  href={`/concepts/${question.conceptSlug}`}
                  onClick={onClose}
                  className="font-semibold text-brand underline underline-offset-2 hover:text-brand-hover"
                >
                  Study concept: {question.conceptTitle} →
                </Link>
              </>
            )}
          </p>
        ) : null}
      </div>

      <div className="rounded-xl border border-line bg-surface">
        <button
          type="button"
          aria-expanded={showHint}
          aria-controls={`hint-panel-${question.id}`}
          onClick={() => setShowHint((prev) => !prev)}
          className="flex min-h-11 w-full items-center justify-between gap-2 px-4 py-2.5 text-start text-sm font-semibold text-ink hover:bg-elevated cursor-pointer"
        >
          <span className="inline-flex items-center gap-2">
            <Lightbulb className="h-4 w-4 text-warning" aria-hidden="true" />
            <span>Beginner Approach Hint</span>
          </span>
          {showHint ? (
            <ChevronUp className="h-4 w-4 text-ink-muted" aria-hidden="true" />
          ) : (
            <ChevronDown className="h-4 w-4 text-ink-muted" aria-hidden="true" />
          )}
        </button>
        {showHint ? (
          <div
            id={`hint-panel-${question.id}`}
            className="border-t border-line px-4 py-3 text-sm text-ink-secondary"
          >
            {question.beginner_hint}
          </div>
        ) : null}
      </div>

      {/* Optional AI Study Tutor (Progressive Hints by Default) */}
      <DsaTutorPanel
        contextType="question"
        targetSlug={question.slug}
        targetTitle={`#${question.leetcode_number} ${question.title}`}
        authenticated={authenticated}
        fallbackHint={question.beginner_hint}
        fallbackComplexity={`Time: ${question.expected_time_complexity} · Space: ${question.expected_space_complexity}`}
      />

      <form onSubmit={handleSubmit} className="space-y-4 border-t border-line pt-4">
        {error ? (
          <div
            role="alert"
            className="flex flex-wrap items-center justify-between gap-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-sm text-danger"
          >
            <div className="flex items-start gap-2">
              <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
              <span>{error}</span>
            </div>
            {canRetrySave ? (
              <button
                type="button"
                disabled={saving}
                onClick={() => void executeSave()}
                className="inline-flex min-h-9 items-center rounded-md border border-danger/40 bg-surface px-3 text-xs font-semibold text-danger hover:bg-elevated disabled:opacity-60 cursor-pointer"
              >
                Retry Save
              </button>
            ) : null}
          </div>
        ) : null}

        <fieldset>
          <legend className="mb-2 text-sm font-semibold text-ink">
            Practice Status
          </legend>
          <div className="grid grid-cols-2 gap-2 sm:grid-cols-4">
            {STATUS_OPTIONS.map((opt) => (
              <label
                key={opt.value}
                className={`flex min-h-11 cursor-pointer items-center justify-center gap-2 rounded-lg border px-3 py-2 text-sm font-medium transition-colors ${
                  status === opt.value
                    ? "border-brand bg-brand-soft text-brand font-semibold"
                    : "border-line bg-surface text-ink-secondary hover:bg-elevated"
                }`}
              >
                <input
                  type="radio"
                  name="question-status"
                  value={opt.value}
                  checked={status === opt.value}
                  onChange={() => setStatus(opt.value)}
                  className="sr-only"
                />
                <span>{opt.label}</span>
              </label>
            ))}
          </div>
        </fieldset>

        <fieldset>
          <legend className="mb-2 text-sm font-semibold text-ink">
            Confidence Rating (1 = shaky, 5 = effortless)
          </legend>
          <div className="flex flex-wrap items-center gap-2">
            {[1, 2, 3, 4, 5].map((level) => (
              <button
                key={level}
                type="button"
                aria-pressed={confidence === level}
                onClick={() =>
                  setConfidence((prev) => (prev === level ? null : level))
                }
                className={`min-h-10 min-w-10 rounded-lg border px-3 text-sm font-mono font-semibold transition-colors cursor-pointer ${
                  confidence === level
                    ? "border-brand bg-brand text-brand-ink"
                    : "border-line bg-surface text-ink-secondary hover:bg-elevated"
                }`}
              >
                {level}
              </button>
            ))}
          </div>
        </fieldset>

        <div className="grid gap-4 sm:grid-cols-2">
          <div className="flex flex-col gap-1.5">
            <label
              htmlFor={`session-minutes-${question.id}`}
              className="text-sm font-semibold text-ink"
            >
              Add Session Minutes
            </label>
            <span className="text-xs text-ink-muted">
              Logged total so far: {question.progress.timeSpentMinutes} min
            </span>
            <input
              id={`session-minutes-${question.id}`}
              type="text"
              inputMode="numeric"
              pattern="\d{1,3}"
              value={sessionMinutes}
              onChange={(e) => setSessionMinutes(e.target.value)}
              className="dsa-input"
            />
          </div>

          <div className="flex flex-col gap-1.5">
            <label
              htmlFor={`solution-lang-${question.id}`}
              className="text-sm font-semibold text-ink"
            >
              Language Used
            </label>
            <span className="text-xs text-ink-muted">
              Attempts logged: {question.progress.attemptsCount}
            </span>
            <select
              id={`solution-lang-${question.id}`}
              value={language}
              onChange={(e) => setLanguage(e.target.value as ProgrammingLanguage)}
              className="dsa-input"
            >
              {LANGUAGE_OPTIONS.map((opt) => (
                <option
                  key={opt.value}
                  value={opt.value}
                  disabled={!opt.available && opt.value !== language}
                >
                  {opt.label}
                </option>
              ))}
            </select>
          </div>
        </div>

        <div className="flex flex-col gap-1.5">
          <label
            htmlFor={`question-notes-${question.id}`}
            className="text-sm font-semibold text-ink"
          >
            Personal Notes & Key Pattern
          </label>
          <textarea
            id={`question-notes-${question.id}`}
            rows={3}
            maxLength={5000}
            value={notes}
            onChange={(e) => setNotes(e.target.value)}
            placeholder="Write down the invariant, edge case, or mistake to remember next time..."
            className="dsa-input min-h-24 resize-y"
          />
        </div>

        <label className="flex min-h-10 cursor-pointer items-center gap-2.5 text-sm font-medium text-ink">
          <input
            type="checkbox"
            checked={bookmarked}
            onChange={(e) => setBookmarked(e.target.checked)}
            className="h-4 w-4 rounded border-line-strong"
          />
          <Bookmark className="h-4 w-4 text-brand" aria-hidden="true" />
          <span>Bookmark for quick review</span>
        </label>

        <div className="flex flex-wrap items-center justify-end gap-3 border-t border-line pt-4">
          <button
            type="button"
            onClick={onClose}
            className="min-h-11 rounded-lg border border-line bg-surface px-4 text-sm font-semibold text-ink-secondary hover:bg-elevated hover:text-ink cursor-pointer"
          >
            Cancel
          </button>
          {authenticated ? (
            <button
              type="submit"
              disabled={saving}
              className="inline-flex min-h-11 items-center gap-2 rounded-lg bg-brand px-5 text-sm font-semibold text-brand-ink hover:bg-brand-hover disabled:opacity-60 cursor-pointer"
            >
              <CheckCircle2 className="h-4 w-4" aria-hidden="true" />
              <span>{saving ? "Saving..." : "Save Practice Log"}</span>
            </button>
          ) : (
            <Link
              href="/auth/signin"
              className="inline-flex min-h-11 items-center gap-2 rounded-lg bg-brand px-5 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
            >
              Sign in to save
            </Link>
          )}
        </div>
      </form>
    </div>
  );
}
