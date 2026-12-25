import Link from "next/link";
import { AlertTriangle, Database } from "lucide-react";

export function SupabaseNotice({
  authenticated,
  configured,
}: {
  configured: boolean;
  authenticated: boolean;
}) {
  if (!configured) {
    return (
      <div
        role="status"
        className="mb-6 flex flex-col gap-2 rounded-xl border border-warning/40 bg-warning-soft p-4 text-sm text-ink sm:flex-row sm:items-center sm:justify-between"
      >
        <div className="flex items-start gap-3">
          <Database className="mt-0.5 h-5 w-5 shrink-0 text-warning" aria-hidden="true" />
          <div>
            <p className="font-semibold text-ink">
              Supabase connection not configured yet
            </p>
            <p className="mt-0.5 text-ink-secondary">
              You can browse the complete 19-topic DSA curriculum right now. To enable user accounts and save progress in PostgreSQL, add{" "}
              <code className="rounded bg-surface px-1.5 py-0.5 font-mono text-xs">
                NEXT_PUBLIC_SUPABASE_URL
              </code>{" "}
              and{" "}
              <code className="rounded bg-surface px-1.5 py-0.5 font-mono text-xs">
                NEXT_PUBLIC_SUPABASE_ANON_KEY
              </code>{" "}
              to <code className="rounded bg-surface px-1.5 py-0.5 font-mono text-xs">.env.local</code> and apply the SQL migrations in{" "}
              <code className="rounded bg-surface px-1.5 py-0.5 font-mono text-xs">
                supabase/migrations/
              </code>
              .
            </p>
          </div>
        </div>
      </div>
    );
  }

  if (!authenticated) {
    return (
      <div
        role="status"
        className="mb-6 flex flex-col gap-3 rounded-xl border border-brand/30 bg-brand-soft p-4 text-sm sm:flex-row sm:items-center sm:justify-between"
      >
        <div className="flex items-start gap-3">
          <AlertTriangle
            className="mt-0.5 h-5 w-5 shrink-0 text-brand"
            aria-hidden="true"
          />
          <div>
            <p className="font-semibold text-ink">Browsing in guest preview</p>
            <p className="mt-0.5 text-ink-secondary">
              Sign in or create a free account to save solved LeetCode problems,
              confidence scores, study notes, and daily streaks.
            </p>
          </div>
        </div>
        <div className="flex shrink-0 items-center gap-2">
          <Link
            href="/auth/signin"
            className="inline-flex min-h-10 items-center justify-center rounded-lg border border-line bg-surface px-3.5 text-sm font-semibold text-ink hover:bg-elevated"
          >
            Sign in
          </Link>
          <Link
            href="/auth/signup"
            className="inline-flex min-h-10 items-center justify-center rounded-lg bg-brand px-3.5 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
          >
            Create account
          </Link>
        </div>
      </div>
    );
  }

  return null;
}
