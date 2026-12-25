import type { Metadata } from "next";
import Link from "next/link";
import { redirect } from "next/navigation";
import { Suspense } from "react";
import { AppShell } from "@/components/layout/AppShell";
import { ShellSkeleton } from "@/components/layout/ShellSkeleton";
import { SettingsView } from "@/components/settings/SettingsView";
import { SupabaseNotice } from "@/components/ui/SupabaseNotice";
import { getRoadmapPayload } from "@/lib/services/dsa-service";
import { createSupabaseServerClient } from "@/lib/supabase/server";

export const metadata: Metadata = {
  title: "Profile & Settings",
};

async function SettingsContent() {
  const data = await getRoadmapPayload();

  if (data.configured && !data.authenticated) {
    redirect("/auth/signin?next=/settings");
  }

  let createdAt: string | undefined;
  if (data.authenticated) {
    const supabase = await createSupabaseServerClient();
    const userRes = supabase ? await supabase.auth.getUser() : null;
    createdAt = userRes?.data.user?.created_at;
  }

  return (
    <AppShell
      authenticated={data.authenticated}
      userEmail={data.user?.email}
      profile={data.profile}
      pageTitle="Profile & Settings"
    >
      <SupabaseNotice
        configured={data.configured}
        authenticated={data.authenticated}
      />
      {!data.configured || !data.profile ? (
        <section className="rounded-2xl border border-line bg-surface p-6 space-y-4">
          <h1 className="text-2xl font-bold text-ink">Profile & Settings</h1>
          <p className="text-sm text-ink-secondary max-w-2xl">
            Configure Supabase in{" "}
            <code className="rounded bg-elevated px-1.5 py-0.5 font-mono text-xs">
              .env.local
            </code>{" "}
            and sign in to manage your learning profile, daily targets, password,
            and persistent theme preferences.
          </p>
          <Link
            href="/roadmap"
            className="inline-flex min-h-10 items-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink"
          >
            Back to DSA Roadmap
          </Link>
        </section>
      ) : (
        <SettingsView
          userEmail={data.user?.email ?? null}
          userCreatedAt={createdAt}
          profile={data.profile}
        />
      )}
    </AppShell>
  );
}

export default function SettingsPage() {
  return (
    <Suspense fallback={<ShellSkeleton />}>
      <SettingsContent />
    </Suspense>
  );
}
