"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useMemo, useState } from "react";
import {
  AlertCircle,
  ArrowRight,
  Clock,
  Compass,
  Sparkles,
} from "lucide-react";
import { computeRoadmapPersonalization } from "@/lib/domain/progress";
import type { RoadmapPayload } from "@/lib/services/dsa-service";
import type {
  ExperienceLevel,
  ProgrammingLanguage,
} from "@/types/database";

const EXPERIENCE_OPTIONS: Array<{
  value: ExperienceLevel;
  title: string;
  description: string;
  recommendedStart: string;
}> = [
  {
    value: "beginner",
    title: "Beginner",
    description:
      "New to data structures & LeetCode. Start step-by-step from complexity basics, arrays, strings, and hashing.",
    recommendedStart: "Topic 1: Fundamentals",
  },
  {
    value: "intermediate",
    title: "Intermediate",
    description:
      "Comfortable with loops & arrays. Focus immediately on core problem-solving patterns: Two Pointers, Sliding Window, Trees & Graphs.",
    recommendedStart: "Topic 2: Arrays & Core Patterns",
  },
  {
    value: "interview_prep",
    title: "Interview Prep",
    description:
      "Preparing for technical interviews. Prioritize high-yield Binary Search, Trees, Heaps, Graphs, Greedy, and Dynamic Programming.",
    recommendedStart: "Topic 6: Binary Search & High-Yield Path",
  },
];

const DAILY_TIME_PRESETS = [
  { minutes: 20, label: "20 min/day", hint: "Light consistency" },
  { minutes: 30, label: "30 min/day", hint: "Steady pace" },
  { minutes: 45, label: "45 min/day", hint: "Balanced (Recommended)" },
  { minutes: 60, label: "60 min/day", hint: "Focused prep" },
  { minutes: 90, label: "90 min/day", hint: "Intensive track" },
];

export function OnboardingView({ data }: { data: RoadmapPayload }) {
  const router = useRouter();

  const [experienceLevel, setExperienceLevel] = useState<ExperienceLevel>(
    data.profile?.experience_level ?? "beginner"
  );
  const [dailyGoalMinutes, setDailyGoalMinutes] = useState<number>(
    data.profile?.daily_goal_minutes ?? 45
  );
  const [preferredLanguage, setPreferredLanguage] =
    useState<ProgrammingLanguage>(
      data.profile?.preferred_language ?? "java"
    );
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const previewPersonalization = useMemo(
    () =>
      computeRoadmapPersonalization(data.stages, {
        experience_level: experienceLevel,
        daily_goal_minutes: dailyGoalMinutes,
        weekly_question_target:
          experienceLevel === "interview_prep"
            ? 10
            : experienceLevel === "intermediate"
              ? 7
              : 5,
      }),
    [data.stages, experienceLevel, dailyGoalMinutes]
  );

  const startStage =
    data.stages.find(
      (s) => s.slug === previewPersonalization.recommendedStartSlug
    ) ?? data.stages[0];

  async function submitPreferences(payload: {
    experienceLevel: ExperienceLevel;
    dailyGoalMinutes: number;
    preferredLanguage: ProgrammingLanguage;
  }) {
    if (!data.authenticated) {
      setError(
        "Sign in or create an account to save your personalized roadmap preferences."
      );
      return;
    }

    setSaving(true);
    setError(null);
    try {
      const res = await fetch("/api/onboarding", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(payload),
      });
      const json = await res.json();
      if (!res.ok) {
        setError(json?.error ?? "Unable to save onboarding preferences.");
        return;
      }

      router.push("/roadmap");
      router.refresh();
    } catch {
      setError("Network error while saving onboarding preferences.");
    } finally {
      setSaving(false);
    }
  }

  function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    return submitPreferences({
      experienceLevel,
      dailyGoalMinutes,
      preferredLanguage,
    });
  }

  return (
    <div className="mx-auto max-w-3xl space-y-6">
      <div className="space-y-2">
        <div className="inline-flex items-center gap-1.5 rounded-full border border-brand/30 bg-brand-soft px-3 py-1 text-xs font-semibold text-brand">
          <Sparkles className="h-3.5 w-3.5" aria-hidden="true" />
          <span>Personalize Your DSA Path</span>
        </div>
        <h1 className="text-2xl font-bold tracking-tight text-ink sm:text-3xl">
          Tailor your starting roadmap &amp; daily pace
        </h1>
        <p className="text-sm text-ink-muted">
          Choose your current experience level and how many minutes per day you
          want to study. You can update these anytime in Profile &amp; Settings.
        </p>
      </div>

      <form
        onSubmit={handleSubmit}
        className="space-y-6 rounded-2xl border border-line bg-surface p-6"
      >
        {error ? (
          <div
            role="alert"
            className="flex flex-wrap items-center justify-between gap-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-sm text-danger"
          >
            <span className="flex items-center gap-2">
              <AlertCircle className="h-4 w-4 shrink-0" aria-hidden="true" />
              <span>{error}</span>
            </span>
            {!data.authenticated ? (
              <Link
                href="/auth/signup"
                className="rounded-md bg-brand px-3 py-1 text-xs font-semibold text-brand-ink"
              >
                Create account
              </Link>
            ) : null}
          </div>
        ) : null}

        {/* Step 1: Experience Level (3 options -> radio group) */}
        <fieldset className="space-y-3">
          <legend className="text-sm font-bold text-ink">
            1. What is your current DSA experience level?
          </legend>
          <div className="grid gap-3">
            {EXPERIENCE_OPTIONS.map((opt) => {
              const selected = experienceLevel === opt.value;
              return (
                <label
                  key={opt.value}
                  className={`flex cursor-pointer items-start gap-3 rounded-xl border p-4 transition-colors ${
                    selected
                      ? "border-brand bg-brand-soft"
                      : "border-line bg-elevated hover:border-line-strong"
                  }`}
                >
                  <input
                    type="radio"
                    name="experienceLevel"
                    value={opt.value}
                    checked={selected}
                    onChange={() => setExperienceLevel(opt.value)}
                    className="mt-1 h-4 w-4 shrink-0"
                  />
                  <div className="space-y-1">
                    <div className="flex flex-wrap items-center gap-2">
                      <span className="font-bold text-ink">{opt.title}</span>
                      <span className="rounded bg-surface px-2 py-0.5 text-[11px] font-semibold text-brand border border-brand/20">
                        Starts at {opt.recommendedStart}
                      </span>
                    </div>
                    <p className="text-xs leading-relaxed text-ink-secondary">
                      {opt.description}
                    </p>
                  </div>
                </label>
              );
            })}
          </div>
        </fieldset>

        {/* Step 2: Preferred Daily Study Time */}
        <fieldset className="space-y-3">
          <legend className="text-sm font-bold text-ink">
            2. How much time can you study per day?
          </legend>
          <div className="grid gap-2.5 sm:grid-cols-3 lg:grid-cols-5">
            {DAILY_TIME_PRESETS.map((preset) => {
              const selected = dailyGoalMinutes === preset.minutes;
              return (
                <label
                  key={preset.minutes}
                  className={`flex min-h-14 cursor-pointer flex-col justify-center rounded-xl border p-3 text-center transition-colors ${
                    selected
                      ? "border-brand bg-brand-soft text-brand"
                      : "border-line bg-elevated text-ink-secondary hover:border-line-strong"
                  }`}
                >
                  <input
                    type="radio"
                    name="dailyGoalMinutes"
                    value={preset.minutes}
                    checked={selected}
                    onChange={() => setDailyGoalMinutes(preset.minutes)}
                    className="sr-only"
                  />
                  <span className="font-mono text-sm font-bold text-ink">
                    {preset.label}
                  </span>
                  <span className="mt-0.5 text-[11px] text-ink-muted">
                    {preset.hint}
                  </span>
                </label>
              );
            })}
          </div>

          <div className="flex flex-wrap items-center gap-3 pt-1">
            <label
              htmlFor="custom-daily-minutes"
              className="text-xs font-semibold text-ink-secondary"
            >
              Or custom daily minutes (10–480):
            </label>
            <input
              id="custom-daily-minutes"
              type="number"
              min={10}
              max={480}
              value={dailyGoalMinutes}
              onChange={(e) => {
                const parsed = Number(e.target.value);
                if (!Number.isNaN(parsed)) {
                  setDailyGoalMinutes(Math.max(10, Math.min(480, parsed)));
                }
              }}
              className="dsa-input w-28 font-mono text-sm"
            />
          </div>
        </fieldset>

        {/* Step 3: Default Code Language */}
        <div className="flex flex-col gap-1.5 max-w-xs">
          <label
            htmlFor="onboarding-language"
            className="text-sm font-bold text-ink"
          >
            3. Default lesson language
          </label>
          <select
            id="onboarding-language"
            value={preferredLanguage}
            onChange={(e) =>
              setPreferredLanguage(e.target.value as ProgrammingLanguage)
            }
            className="dsa-input"
          >
            <option value="java">Java (Available)</option>
            <option value="python" disabled>Python (No examples yet)</option>
            <option value="typescript" disabled>TypeScript (No examples yet)</option>
            <option value="cpp" disabled>C++ (No examples yet)</option>
          </select>
        </div>

        {/* Live Personalized Roadmap Preview */}
        <section
          aria-labelledby="roadmap-preview-heading"
          className="rounded-xl border border-brand/30 bg-brand-soft p-4 space-y-2"
        >
          <h2
            id="roadmap-preview-heading"
            className="flex items-center gap-2 text-sm font-bold text-ink"
          >
            <Compass className="h-4 w-4 text-brand" aria-hidden="true" />
            <span>Your Personalized Initial Roadmap</span>
          </h2>
          <p className="text-xs font-semibold text-brand">
            {previewPersonalization.pathLabel}
          </p>
          <div className="flex flex-wrap items-center gap-3 text-xs text-ink-secondary">
            {startStage ? (
              <span className="rounded-md border border-line bg-surface px-2.5 py-1 font-medium text-ink">
                Recommended start: #{startStage.order_index} {startStage.title}
              </span>
            ) : null}
            <span className="inline-flex items-center gap-1 rounded-md border border-line bg-surface px-2.5 py-1 font-mono">
              <Clock className="h-3.5 w-3.5 text-brand" aria-hidden="true" />
              {previewPersonalization.paceLabel}
            </span>
          </div>
        </section>

        {/* Actions */}
        <div className="flex flex-wrap items-center justify-between gap-3 border-t border-line pt-4">
          {data.authenticated ? (
            <button
              type="button"
              disabled={saving}
              onClick={() =>
                submitPreferences({
                  experienceLevel: "beginner",
                  dailyGoalMinutes: 45,
                  preferredLanguage: "java",
                })
              }
              className="text-xs font-semibold text-ink-muted hover:text-ink cursor-pointer"
            >
              Skip &amp; use beginner defaults
            </button>
          ) : (
            <Link
              href="/roadmap"
              className="text-xs font-semibold text-ink-muted hover:text-ink"
            >
              Browse default roadmap (sign in to save) →
            </Link>
          )}

          <button
            type="submit"
            disabled={saving}
            className="inline-flex min-h-11 items-center gap-2 rounded-xl bg-brand px-5 text-sm font-semibold text-brand-ink hover:bg-brand-hover disabled:opacity-60 cursor-pointer"
          >
            <span>
              {saving ? "Personalizing roadmap..." : "Save & Open My Roadmap"}
            </span>
            <ArrowRight className="h-4 w-4" aria-hidden="true" />
          </button>
        </div>
      </form>
    </div>
  );
}
