"use client";

import Link from "next/link";
import { useEffect } from "react";
import { AlertTriangle, RotateCcw } from "lucide-react";

export default function GlobalError({
  error,
  reset,
}: {
  error: Error & { digest?: string };
  reset: () => void;
}) {
  useEffect(() => {
    console.error("DSA Path error boundary:", error);
  }, [error]);

  return (
    <main
      id="main-content"
      tabIndex={-1}
      className="flex min-h-[60vh] items-center justify-center px-4 py-12"
    >
      <div
        role="alert"
        className="w-full max-w-lg rounded-2xl border border-danger/40 bg-surface p-6 text-center shadow-sm sm:p-8"
      >
        <div className="mx-auto flex h-12 w-12 items-center justify-center rounded-full bg-danger-soft text-danger">
          <AlertTriangle className="h-6 w-6" aria-hidden="true" />
        </div>
        <h1 className="mt-4 text-xl font-bold text-ink">
          Something went wrong loading this view
        </h1>
        <p className="mt-2 text-sm text-ink-muted">
          {error.message || "An unexpected error occurred while fetching data."}
        </p>
        <div className="mt-6 flex flex-wrap justify-center gap-3">
          <button
            type="button"
            onClick={() => reset()}
            className="inline-flex min-h-10 items-center gap-2 rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover cursor-pointer"
          >
            <RotateCcw className="h-4 w-4" aria-hidden="true" />
            <span>Try again</span>
          </button>
          <Link
            href="/"
            className="inline-flex min-h-10 items-center rounded-lg border border-line bg-elevated px-4 text-sm font-semibold text-ink hover:bg-subtle"
          >
            Go home
          </Link>
        </div>
      </div>
    </main>
  );
}
