import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { Suspense } from "react";
import { AppShell } from "@/components/layout/AppShell";
import { ShellSkeleton } from "@/components/layout/ShellSkeleton";
import { ProgressView } from "@/components/progress/ProgressView";
import { SupabaseNotice } from "@/components/ui/SupabaseNotice";
import { getRoadmapPayload } from "@/lib/services/dsa-service";

export const metadata: Metadata = {
  title: "My Progress",
};

async function ProgressContent() {
  const data = await getRoadmapPayload();

  if (data.configured && !data.authenticated) {
    redirect("/auth/signin?next=/progress");
  }

  return (
    <AppShell
      authenticated={data.authenticated}
      userEmail={data.user?.email}
      profile={data.profile}
      pageTitle="My Progress"
    >
      <SupabaseNotice
        configured={data.configured}
        authenticated={data.authenticated}
      />
      <ProgressView data={data} />
    </AppShell>
  );
}

export default function ProgressPage() {
  return (
    <Suspense fallback={<ShellSkeleton />}>
      <ProgressContent />
    </Suspense>
  );
}
