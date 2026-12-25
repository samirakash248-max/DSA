"use client";

import { useId, useState } from "react";
import Link from "next/link";
import {
  AlertCircle,
  BookOpen,
  CheckCircle2,
  ChevronDown,
  Clock,
  HelpCircle,
  Lightbulb,
  MessageSquare,
  Send,
  Sparkles,
  Unlock,
} from "lucide-react";
import type { TutorQuizQuestion } from "@/lib/ai/tutor-service";
import type { TutorAction } from "@/lib/domain/validators";

interface TutorStatusPayload {
  configured: boolean;
  provider: "gemini" | "openai" | null;
  model: string | null;
  authRequired: boolean;
  authenticated: boolean;
  quota: {
    limit: number;
    remaining: number;
    used: number;
    windowMinutes: number;
    resetAtIso: string;
  };
}

interface TutorReplyState {
  action: TutorAction;
  hintLevel: number | null;
  reply: string;
  quiz: TutorQuizQuestion[] | null;
  provider: string;
  model: string;
}

export interface DsaTutorPanelProps {
  contextType: "concept" | "question";
  targetSlug: string;
  targetTitle: string;
  authenticated?: boolean;
  fallbackMentalModel?: string;
  fallbackHint?: string;
  fallbackComplexity?: string;
  defaultOpen?: boolean;
}

const TUTOR_ACTIONS: Array<{
  id: Exclude<TutorAction, "full_explanation" | "explain_approach">;
  label: string;
  description: string;
}> = [
  {
    id: "explain_simple",
    label: "Explain this concept simply",
    description: "Plain-English mental model",
  },
  {
    id: "small_example",
    label: "Give me a small example",
    description: "Step-by-step tiny trace",
  },
  {
    id: "hint",
    label: "Give me a hint",
    description: "Progressive guidance without spoilers",
  },
  {
    id: "time_complexity",
    label: "Help me understand time complexity",
    description: "Big-O scaling intuition",
  },
  {
    id: "practice_quiz",
    label: "Generate a short practice quiz",
    description: "3 quick check questions",
  },
];

export function DsaTutorPanel({
  contextType,
  targetSlug,
  targetTitle,
  authenticated = false,
  fallbackMentalModel,
  fallbackHint,
  fallbackComplexity,
  defaultOpen = false,
}: DsaTutorPanelProps) {
  const approachId = useId();
  const quizPrefixId = useId();

  const [isOpen, setIsOpen] = useState(defaultOpen);
  const [statusLoading, setStatusLoading] = useState(false);
  const [tutorStatus, setTutorStatus] = useState<TutorStatusPayload | null>(null);

  const [hintLevel, setHintLevel] = useState<number>(1);
  const [showApproachForm, setShowApproachForm] = useState(false);
  const [userApproach, setUserApproach] = useState("");
  const [confirmFullStep, setConfirmFullStep] = useState(false);

  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [lastResult, setLastResult] = useState<TutorReplyState | null>(null);

  // Quiz interactive state
  const [selectedAnswers, setSelectedAnswers] = useState<Record<number, number>>(
    {}
  );
  const [quizChecked, setQuizChecked] = useState(false);

  async function loadTutorStatus() {
    if (tutorStatus || statusLoading) return;
    setStatusLoading(true);
    try {
      const res = await fetch("/api/tutor", { method: "GET" });
      if (res.ok) {
        const json = (await res.json()) as TutorStatusPayload;
        setTutorStatus(json);
      }
    } catch {
      // Leave graceful default if network hiccups
    } finally {
      setStatusLoading(false);
    }
  }

  function handleDetailsToggle(e: React.SyntheticEvent<HTMLDetailsElement>) {
    const nextOpen = e.currentTarget.open;
    setIsOpen(nextOpen);
    if (nextOpen) {
      void loadTutorStatus();
    }
  }

  async function runTutorAction(
    action: TutorAction,
    opts?: { hintLvl?: number; confirmFull?: boolean }
  ) {
    setError(null);
    if (action === "explain_approach" && userApproach.trim().length < 5) {
      setError(
        "Write at least a sentence or pseudocode outline of your approach first."
      );
      return;
    }

    setSubmitting(true);
    try {
      const payload = {
        contextType,
        targetSlug,
        action,
        ...(action === "hint" ? { hintLevel: opts?.hintLvl ?? hintLevel } : {}),
        ...(action === "explain_approach" ? { userApproach: userApproach.trim() } : {}),
        ...(action === "full_explanation"
          ? { confirmFullExplanation: Boolean(opts?.confirmFull) }
          : {}),
      };

      const res = await fetch("/api/tutor", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
      const json = await res.json();

      if (!res.ok) {
        if (json?.code === "AI_NOT_CONFIGURED") {
          setTutorStatus((prev) =>
            prev
              ? { ...prev, configured: false }
              : {
                  configured: false,
                  provider: null,
                  model: null,
                  authRequired: false,
                  authenticated,
                  quota: {
                    limit: 15,
                    remaining: 15,
                    used: 0,
                    windowMinutes: 60,
                    resetAtIso: "",
                  },
                }
          );
        }
        setError(json?.error ?? "Unable to get a tutor response right now.");
        return;
      }

      setLastResult({
        action: json.action,
        hintLevel: json.hintLevel ?? null,
        reply: json.reply,
        quiz: json.quiz ?? null,
        provider: json.provider,
        model: json.model,
      });
      setSelectedAnswers({});
      setQuizChecked(false);
      setConfirmFullStep(false);

      if (json.quota) {
        setTutorStatus((prev) => ({
          configured: true,
          provider: json.provider,
          model: json.model,
          authRequired: prev?.authRequired ?? false,
          authenticated: prev?.authenticated ?? authenticated,
          quota: json.quota,
        }));
      }
    } catch {
      setError("Network error contacting the AI Tutor. Try again in a moment.");
    } finally {
      setSubmitting(false);
    }
  }

  function handleProgressiveHintClick(levelToUse?: number) {
    const chosen = levelToUse ?? hintLevel;
    setHintLevel(chosen);
    void runTutorAction("hint", { hintLvl: chosen });
  }

  const aiDisabled = tutorStatus !== null && !tutorStatus.configured;
  const authBlocked = Boolean(
    tutorStatus?.authRequired && !tutorStatus?.authenticated
  );

  const quizScore =
    quizChecked && lastResult?.quiz
      ? lastResult.quiz.filter(
          (q, idx) => selectedAnswers[idx] === q.correctIndex
        ).length
      : null;

  return (
    <details
      open={isOpen}
      onToggle={handleDetailsToggle}
      className="dsa-card group rounded-2xl border-line bg-surface"
    >
      <summary className="flex min-h-12 cursor-pointer list-none items-center justify-between gap-3 rounded-2xl px-5 py-4 text-start transition-colors hover:bg-elevated/60">
        <div className="flex items-center gap-3">
          <span className="flex h-8 w-8 shrink-0 items-center justify-center rounded-lg bg-brand-soft text-brand">
            <Sparkles className="h-4 w-4" aria-hidden="true" />
          </span>
          <div>
            <p className="text-sm font-bold text-ink">
              AI Study Tutor{" "}
              <span className="ms-1 rounded-full border border-line bg-elevated px-2 py-0.5 text-[11px] font-medium text-ink-muted">
                Optional
              </span>
            </p>
            <p className="text-xs text-ink-muted">
              {contextType === "question"
                ? "Progressive hints first, approach feedback, complexity checks, and quick quizzes"
                : "Simple explanations, mini walkthroughs, approach checks, and quick quizzes"}
            </p>
          </div>
        </div>
        <ChevronDown
          className="h-4 w-4 shrink-0 text-ink-muted transition-transform group-open:rotate-180"
          aria-hidden="true"
        />
      </summary>

      <div className="space-y-4 border-t border-line px-5 py-5">
        {/* Status / Quota / Unconfigured Fallback Banner */}
        {statusLoading ? (
          <p className="text-xs text-ink-muted">Checking AI Tutor availability...</p>
        ) : null}

        {tutorStatus?.configured ? (
          <div className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-line bg-elevated/60 px-3.5 py-2 text-xs text-ink-secondary">
            <span>
              Provider:{" "}
              <strong className="font-semibold capitalize text-ink">
                {tutorStatus.provider}
              </strong>
              {tutorStatus.model ? ` (${tutorStatus.model})` : ""}
            </span>
            <span className="font-mono tabular-nums text-ink-muted">
              {tutorStatus.quota.remaining}/{tutorStatus.quota.limit} requests left /{" "}
              {tutorStatus.quota.windowMinutes}m
            </span>
          </div>
        ) : null}

        {aiDisabled ? (
          <div
            role="status"
            className="space-y-3 rounded-xl border border-warning/35 bg-warning-soft/75 p-4 text-xs text-ink"
          >
            <p className="font-semibold">
              Optional AI Tutor is disabled (no server AI API key configured).
            </p>
            <p className="text-ink-secondary">
              DSA Path works completely without an AI key. To enable live AI
              explanations and quizzes later, set{" "}
              <code className="rounded bg-surface px-1 py-0.5 font-mono">
                GEMINI_API_KEY
              </code>{" "}
              or{" "}
              <code className="rounded bg-surface px-1 py-0.5 font-mono">
                OPENAI_API_KEY
              </code>{" "}
              on the server.
            </p>

            {(fallbackHint || fallbackMentalModel || fallbackComplexity) ? (
              <div className="space-y-1.5 rounded-lg border border-line bg-surface p-3 text-ink-secondary">
                <p className="font-semibold text-ink">
                  Built-in Study Guide Hints for {targetTitle}:
                </p>
                {fallbackMentalModel ? <p>{fallbackMentalModel}</p> : null}
                {fallbackHint ? <p>{fallbackHint}</p> : null}
                {fallbackComplexity ? (
                  <p className="font-mono text-[11px] text-brand">
                    {fallbackComplexity}
                  </p>
                ) : null}
              </div>
            ) : null}
          </div>
        ) : null}

        {authBlocked && tutorStatus?.configured ? (
          <div
            role="status"
            className="flex flex-wrap items-center justify-between gap-2 rounded-xl border border-brand/30 bg-brand-soft p-3.5 text-xs text-ink"
          >
            <span>Sign in to use your personal hourly AI Tutor quota.</span>
            <Link
              href="/auth/signin"
              className="inline-flex min-h-8 items-center rounded-lg bg-brand px-3 font-semibold text-brand-ink hover:bg-brand-hover"
            >
              Sign in
            </Link>
          </div>
        ) : null}

        {/* Progressive Hint Stepper (highlighted for LeetCode Questions) */}
        {contextType === "question" ? (
          <div className="rounded-xl border border-brand/25 bg-brand-soft/45 p-3.5 space-y-2.5">
            <div className="flex flex-wrap items-center justify-between gap-2">
              <p className="flex items-center gap-1.5 text-xs font-bold text-ink">
                <Lightbulb className="h-3.5 w-3.5 text-warning" aria-hidden="true" />
                <span>Progressive Hints (Try independently before revealing solution)</span>
              </p>
              <span className="font-mono text-[11px] font-semibold text-brand">
                Step {hintLevel} of 3
              </span>
            </div>
            <div className="flex flex-wrap items-center gap-2">
              {[
                { lvl: 1, label: "Level 1 · Gentle Nudge" },
                { lvl: 2, label: "Level 2 · Pattern Clue" },
                { lvl: 3, label: "Level 3 · Strategy" },
              ].map((step) => (
                <button
                  key={step.lvl}
                  type="button"
                  disabled={submitting || aiDisabled}
                  aria-pressed={hintLevel === step.lvl}
                  onClick={() => handleProgressiveHintClick(step.lvl)}
                  className={`min-h-9 rounded-lg border px-3 text-xs font-semibold transition-colors cursor-pointer disabled:opacity-55 ${
                    hintLevel === step.lvl
                      ? "border-brand bg-brand text-brand-ink"
                      : "border-line bg-surface text-ink-secondary hover:border-brand hover:text-ink"
                  }`}
                >
                  {step.label}
                </button>
              ))}
            </div>
          </div>
        ) : null}

        {/* 6 Core Tutor Prompt Actions */}
        <div
          role="group"
          aria-label="AI Tutor study prompts"
          className="flex flex-wrap gap-2"
        >
          {TUTOR_ACTIONS.map((item) => (
            <button
              key={item.id}
              type="button"
              disabled={submitting || aiDisabled}
              onClick={() => {
                if (item.id === "hint") {
                  handleProgressiveHintClick(hintLevel);
                } else {
                  void runTutorAction(item.id);
                }
              }}
              className="inline-flex min-h-10 items-center gap-1.5 rounded-lg border border-line bg-elevated px-3 py-1.5 text-xs font-semibold text-ink transition-colors hover:border-brand hover:text-brand disabled:opacity-55 cursor-pointer"
            >
              {item.id === "explain_simple" ? (
                <BookOpen className="h-3.5 w-3.5 text-brand" aria-hidden="true" />
              ) : item.id === "time_complexity" ? (
                <Clock className="h-3.5 w-3.5 text-brand" aria-hidden="true" />
              ) : item.id === "practice_quiz" ? (
                <HelpCircle className="h-3.5 w-3.5 text-brand" aria-hidden="true" />
              ) : (
                <Lightbulb className="h-3.5 w-3.5 text-brand" aria-hidden="true" />
              )}
              <span>{item.label}</span>
            </button>
          ))}

          <button
            type="button"
            disabled={aiDisabled}
            aria-expanded={showApproachForm}
            onClick={() => setShowApproachForm((prev) => !prev)}
            className={`inline-flex min-h-10 items-center gap-1.5 rounded-lg border px-3 py-1.5 text-xs font-semibold transition-colors disabled:opacity-55 cursor-pointer ${
              showApproachForm
                ? "border-brand bg-brand-soft text-brand"
                : "border-line bg-elevated text-ink hover:border-brand"
            }`}
          >
            <MessageSquare className="h-3.5 w-3.5" aria-hidden="true" />
            <span>Explain my approach</span>
          </button>
        </div>

        {/* User Approach Form */}
        {showApproachForm ? (
          <div className="space-y-2.5 rounded-xl border border-line bg-elevated/60 p-3.5">
            <label
              htmlFor={approachId}
              className="block text-xs font-semibold text-ink"
            >
              Describe your idea, pseudocode, or where you feel stuck (max 2,500 chars)
            </label>
            <textarea
              id={approachId}
              rows={3}
              maxLength={2500}
              value={userApproach}
              onChange={(e) => setUserApproach(e.target.value)}
              placeholder="e.g. I was thinking of sorting first and using left/right pointers moving inward..."
              className="dsa-input min-h-20 w-full resize-y text-sm"
            />
            <div className="flex flex-wrap items-center justify-between gap-2">
              <span className="text-[11px] text-ink-muted">
                The tutor reviews your logic cleanly without spoiling full answers.
              </span>
              <button
                type="button"
                disabled={submitting || aiDisabled}
                onClick={() => void runTutorAction("explain_approach")}
                className="inline-flex min-h-9 items-center gap-1.5 rounded-lg bg-brand px-3.5 text-xs font-semibold text-brand-ink hover:bg-brand-hover disabled:opacity-55 cursor-pointer"
              >
                <Send className="h-3.5 w-3.5" aria-hidden="true" />
                <span>{submitting ? "Reviewing..." : "Check My Approach"}</span>
              </button>
            </div>
          </div>
        ) : null}

        {/* Explicit Opt-In Full Explanation (especially for LeetCode Questions) */}
        <div className="flex flex-wrap items-center justify-between gap-2 border-t border-line pt-3">
          {!confirmFullStep ? (
            <button
              type="button"
              disabled={submitting || aiDisabled}
              onClick={() => setConfirmFullStep(true)}
              className="inline-flex min-h-9 items-center gap-1.5 text-xs font-medium text-ink-muted hover:text-ink disabled:opacity-55 cursor-pointer"
            >
              <Unlock className="h-3.5 w-3.5" aria-hidden="true" />
              <span>Request full explanation</span>
            </button>
          ) : (
            <div className="flex flex-wrap items-center gap-2 rounded-lg border border-warning/40 bg-warning-soft/60 px-3 py-2 text-xs">
              <span className="font-medium text-ink">
                Ready to reveal the full explanation?
              </span>
              <button
                type="button"
                disabled={submitting || aiDisabled}
                onClick={() =>
                  void runTutorAction("full_explanation", { confirmFull: true })
                }
                className="inline-flex min-h-8 items-center rounded-md bg-brand px-3 font-semibold text-brand-ink hover:bg-brand-hover disabled:opacity-55 cursor-pointer"
              >
                Confirm Full Explanation
              </button>
              <button
                type="button"
                onClick={() => setConfirmFullStep(false)}
                className="inline-flex min-h-8 items-center rounded-md border border-line bg-surface px-2.5 text-ink-secondary hover:text-ink cursor-pointer"
              >
                Keep trying with hints
              </button>
            </div>
          )}
        </div>

        {/* Loading / Errors */}
        {submitting ? (
          <div role="status" className="text-xs font-medium text-brand">
            Thinking through {targetTitle}...
          </div>
        ) : null}

        {error ? (
          <div
            role="alert"
            className="flex items-start gap-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-xs text-danger"
          >
            <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
            <span>{error}</span>
          </div>
        ) : null}

        {/* Tutor Output Region */}
        {lastResult ? (
          <div
            aria-live="polite"
            className="space-y-4 rounded-xl border border-brand/30 bg-elevated/65 p-4"
          >
            <div className="flex flex-wrap items-center justify-between gap-2 border-b border-line pb-2 text-xs">
              <span className="font-bold text-brand">
                {lastResult.action === "hint"
                  ? `Progressive Hint · Level ${lastResult.hintLevel ?? 1}`
                  : lastResult.action === "practice_quiz"
                    ? "Short Practice Quiz"
                    : lastResult.action === "full_explanation"
                      ? "Full Explanation"
                      : TUTOR_ACTIONS.find((a) => a.id === lastResult.action)?.label ??
                        "Approach Feedback"}
              </span>
              {lastResult.action === "hint" && (lastResult.hintLevel ?? 1) < 3 ? (
                <button
                  type="button"
                  disabled={submitting || aiDisabled}
                  onClick={() =>
                    handleProgressiveHintClick((lastResult.hintLevel ?? 1) + 1)
                  }
                  className="font-semibold text-brand hover:underline cursor-pointer"
                >
                  Show Hint Level {(lastResult.hintLevel ?? 1) + 1} →
                </button>
              ) : null}
            </div>

            {lastResult.quiz ? (
              <div className="space-y-4">
                {lastResult.quiz.map((qItem, qIdx) => {
                  const chosen = selectedAnswers[qIdx];
                  const isCorrect =
                    quizChecked && chosen === qItem.correctIndex;
                  return (
                    <fieldset
                      key={qIdx}
                      className="space-y-2 rounded-lg border border-line bg-surface p-3.5"
                    >
                      <legend className="text-xs font-bold text-ink">
                        Q{qIdx + 1}. {qItem.question}
                      </legend>
                      <div className="space-y-1.5">
                        {qItem.options.map((opt, oIdx) => {
                          const optId = `${quizPrefixId}-${qIdx}-${oIdx}`;
                          const rightOpt =
                            quizChecked && oIdx === qItem.correctIndex;
                          const wrongChosen =
                            quizChecked &&
                            chosen === oIdx &&
                            oIdx !== qItem.correctIndex;
                          return (
                            <label
                              key={oIdx}
                              htmlFor={optId}
                              className={`flex cursor-pointer items-start gap-2 rounded-lg border px-3 py-2 text-xs transition-colors ${
                                rightOpt
                                  ? "border-success/50 bg-success-soft text-ink"
                                  : wrongChosen
                                    ? "border-danger/50 bg-danger-soft text-ink"
                                    : chosen === oIdx
                                      ? "border-brand bg-brand-soft/60 text-ink"
                                      : "border-line bg-elevated/50 text-ink-secondary hover:border-line-strong"
                              }`}
                            >
                              <input
                                id={optId}
                                type="radio"
                                name={`${quizPrefixId}-q-${qIdx}`}
                                checked={chosen === oIdx}
                                onChange={() =>
                                  setSelectedAnswers((prev) => ({
                                    ...prev,
                                    [qIdx]: oIdx,
                                  }))
                                }
                                className="mt-0.5 h-3.5 w-3.5 shrink-0"
                              />
                              <span>{opt}</span>
                            </label>
                          );
                        })}
                      </div>
                      {quizChecked ? (
                        <p
                          className={`text-xs font-medium ${
                            isCorrect ? "text-success" : "text-warning"
                          }`}
                        >
                          {isCorrect ? "✓ Correct — " : "Explanation: "}
                          {qItem.explanation}
                        </p>
                      ) : null}
                    </fieldset>
                  );
                })}

                <div className="flex flex-wrap items-center justify-between gap-2">
                  <button
                    type="button"
                    onClick={() => setQuizChecked(true)}
                    className="inline-flex min-h-9 items-center gap-1.5 rounded-lg bg-brand px-4 text-xs font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
                  >
                    <CheckCircle2 className="h-3.5 w-3.5" aria-hidden="true" />
                    <span>Check Quiz Answers</span>
                  </button>
                  {quizScore !== null ? (
                    <span className="font-mono text-xs font-bold text-ink">
                      Score: {quizScore}/{lastResult.quiz.length}
                    </span>
                  ) : null}
                </div>
              </div>
            ) : (
              <div className="dsa-prose whitespace-pre-wrap text-sm leading-relaxed text-ink-secondary">
                {lastResult.reply}
              </div>
            )}
          </div>
        ) : null}
      </div>
    </details>
  );
}
