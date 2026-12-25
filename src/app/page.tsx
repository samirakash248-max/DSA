import Link from "next/link";
import { Suspense } from "react";
import {
  ArrowRight,
  BarChart3,
  BookOpen,
  Compass,
  Layers,
  ListChecks,
  ShieldCheck,
} from "lucide-react";
import { SEED_CONCEPTS, SEED_QUESTIONS, SEED_STAGES } from "@/data/curriculum-data";
import { ThemeToggle } from "@/components/ui/ThemeToggle";
import { createSupabaseServerClient } from "@/lib/supabase/server";

async function HeaderAuthActions() {
  const supabase = await createSupabaseServerClient();
  let signedIn = false;
  if (supabase) {
    const {
      data: { user },
    } = await supabase.auth.getUser();
    signedIn = Boolean(user);
  }

  if (signedIn) {
    return (
      <Link
        href="/dashboard"
        className="inline-flex min-h-10 items-center gap-1.5 rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
      >
        <span>Open Dashboard</span>
        <ArrowRight className="h-4 w-4" aria-hidden="true" />
      </Link>
    );
  }

  return (
    <div className="flex items-center gap-2">
      <Link
        href="/auth/signin"
        className="inline-flex min-h-10 items-center rounded-lg border border-line bg-surface px-3.5 text-sm font-semibold text-ink hover:bg-elevated"
      >
        Sign in
      </Link>
      <Link
        href="/auth/signup"
        className="inline-flex min-h-10 items-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
      >
        Get started
      </Link>
    </div>
  );
}

export default function HomePage() {
  return (
    <div className="flex min-h-screen flex-1 flex-col bg-canvas text-ink">
      <header className="sticky top-0 z-20 border-b border-line bg-surface/95 backdrop-blur">
        <div className="mx-auto flex h-16 max-w-6xl items-center justify-between gap-4 px-4 sm:px-6 lg:px-8">
          <Link href="/" className="flex items-center gap-2.5 text-lg font-bold text-ink">
            <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-brand text-brand-ink">
              <Compass className="h-5 w-5" aria-hidden="true" />
            </span>
            <span>DSA Path</span>
          </Link>

          <nav aria-label="Primary" className="hidden items-center gap-6 md:flex">
            <Link
              href="/roadmap"
              className="text-sm font-medium text-ink-secondary hover:text-ink"
            >
              Roadmap
            </Link>
            <Link
              href="/concepts"
              className="text-sm font-medium text-ink-secondary hover:text-ink"
            >
              Concepts
            </Link>
            <Link
              href="/questions"
              className="text-sm font-medium text-ink-secondary hover:text-ink"
            >
              Questions
            </Link>
          </nav>

          <div className="flex items-center gap-2.5">
            <ThemeToggle />
            <Suspense
              fallback={
                <Link
                  href="/auth/signin"
                  className="inline-flex min-h-10 items-center rounded-lg border border-line bg-surface px-3.5 text-sm font-semibold text-ink"
                >
                  Sign in
                </Link>
              }
            >
              <HeaderAuthActions />
            </Suspense>
          </div>
        </div>
      </header>

      <main id="main-content" tabIndex={-1} className="flex-1">
        {/* Hero */}
        <section className="mx-auto max-w-6xl px-4 py-14 sm:px-6 lg:px-8 lg:py-20">
          <div className="max-w-3xl space-y-6">
            <p className="inline-flex items-center gap-2 rounded-full border border-brand/30 bg-brand-soft px-3.5 py-1 text-xs font-semibold text-brand">
              <span>Built for beginners · {SEED_STAGES.length} Topics · {SEED_CONCEPTS.length} Concepts · {SEED_QUESTIONS.length} LeetCode Problems</span>
            </p>
            <h1 className="text-4xl font-bold tracking-tight text-ink sm:text-5xl">
              Learn Data Structures & Algorithms in the right order—not by guessing random problems.
            </h1>
            <p className="text-lg leading-relaxed text-ink-secondary">
              DSA Path pairs clear, intuition-first concept explanations with a
              sequenced queue of {SEED_QUESTIONS.length} classic LeetCode problems.
              Build mental models first, log your confidence and notes, and track
              your real study streak over time.
            </p>

            <div className="flex flex-wrap items-center gap-3 pt-2">
              <Link
                href="/auth/signup"
                className="inline-flex min-h-12 items-center gap-2 rounded-xl bg-brand px-6 text-sm font-semibold text-brand-ink shadow-sm hover:bg-brand-hover"
              >
                <span>Start Your DSA Path</span>
                <ArrowRight className="h-4 w-4" aria-hidden="true" />
              </Link>
              <Link
                href="/roadmap"
                className="inline-flex min-h-12 items-center gap-2 rounded-xl border border-line-strong bg-surface px-6 text-sm font-semibold text-ink hover:bg-elevated"
              >
                <span>Preview {SEED_STAGES.length}-Topic Roadmap</span>
              </Link>
            </div>
          </div>

          {/* 4-Step Method Cards */}
          <div className="mt-14 grid gap-4 sm:grid-cols-2 lg:grid-cols-4">
            {[
              {
                icon: Layers,
                title: `1. Follow ${SEED_STAGES.length} Ordered Topics`,
                desc: "Start with Big-O & recursion basics, then progress through arrays, trees, graphs, DSU, DP, tries, and segment trees.",
              },
              {
                icon: BookOpen,
                title: "2. Grasp the Mental Model",
                desc: "Each topic gives you plain-English intuition, step-by-step traces, Java pitfalls, and clean Java pattern templates.",
              },
              {
                icon: ListChecks,
                title: "3. Solve Curated LeetCode",
                desc: "Every problem sits right after the concept it teaches, complete with beginner hints and target complexity.",
              },
              {
                icon: BarChart3,
                title: "4. Track Confidence & Streaks",
                desc: "Log attempts, notes, and confidence (1–5) into your personal PostgreSQL workspace with spaced review queues.",
              },
            ].map((card) => {
              const Icon = card.icon;
              return (
                <div
                  key={card.title}
                  className="dsa-card rounded-2xl p-5"
                >
                  <div className="flex h-10 w-10 items-center justify-center rounded-lg bg-brand-soft text-brand">
                    <Icon className="h-5 w-5" aria-hidden="true" />
                  </div>
                  <h2 className="mt-4 text-base font-bold text-ink">
                    {card.title}
                  </h2>
                  <p className="mt-1.5 text-sm text-ink-secondary">{card.desc}</p>
                </div>
              );
            })}
          </div>
        </section>

        {/* Curriculum Preview */}
        <section className="border-t border-line bg-surface py-14">
          <div className="mx-auto max-w-6xl px-4 sm:px-6 lg:px-8">
            <div className="flex flex-col gap-2 sm:flex-row sm:items-end sm:justify-between">
              <div>
                <h2 className="text-2xl font-bold text-ink">
                  Complete {SEED_STAGES.length}-Topic Curriculum Sequence
                </h2>
                <p className="mt-1 text-sm text-ink-muted">
                  Click any topic to jump straight into its concepts and LeetCode problems.
                </p>
              </div>
              <Link
                href="/roadmap"
                className="text-sm font-semibold text-brand hover:underline"
              >
                Open Interactive Roadmap
              </Link>
            </div>

            <ol className="mt-8 grid gap-4 md:grid-cols-2 lg:grid-cols-3">
              {SEED_STAGES.map((stage) => (
                <li key={stage.slug}>
                  <Link
                    href={`/roadmap/${stage.slug}`}
                    className="flex h-full flex-col justify-between rounded-xl border border-line bg-canvas p-5 transition-colors hover:border-brand"
                  >
                    <div>
                      <div className="flex items-center justify-between gap-2">
                        <span className="font-mono text-xs font-bold uppercase tracking-wider text-brand">
                          Topic {stage.orderIndex}
                        </span>
                        <span className="font-mono text-xs text-ink-muted">
                          ~{stage.estimatedHours} hrs
                        </span>
                      </div>
                      <h3 className="mt-1.5 text-base font-bold text-ink">
                        {stage.title}
                      </h3>
                      <p className="mt-1 text-sm text-ink-secondary">
                        {stage.subtitle}
                      </p>
                    </div>
                    <p className="mt-3 text-xs text-ink-muted">
                      {stage.subtopics.join(" · ")}
                    </p>
                  </Link>
                </li>
              ))}
            </ol>
          </div>
        </section>
      </main>

      <footer className="border-t border-line bg-surface py-6">
        <div className="mx-auto flex max-w-6xl flex-wrap items-center justify-between gap-4 px-4 text-xs text-ink-muted sm:px-6 lg:px-8">
          <div className="flex items-center gap-2">
            <ShieldCheck className="h-4 w-4 text-brand" aria-hidden="true" />
            <span>DSA Path · Persistent progress backed by PostgreSQL & Supabase Auth</span>
          </div>
          <div className="flex items-center gap-4">
            <Link href="/roadmap" className="hover:text-ink">
              Roadmap
            </Link>
            <Link href="/concepts" className="hover:text-ink">
              Concepts
            </Link>
            <Link href="/questions" className="hover:text-ink">
              Questions
            </Link>
          </div>
        </div>
      </footer>
    </div>
  );
}
