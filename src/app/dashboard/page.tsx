import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { Suspense } from "react";
import { DashboardView } from "@/components/dashboard/DashboardView";
import { AppShell } from "@/components/layout/AppShell";
import { ShellSkeleton } from "@/components/layout/ShellSkeleton";
import { SupabaseNotice } from "@/components/ui/SupabaseNotice";
import { getRoadmapPayload } from "@/lib/services/dsa-service";

export const metadata: Metadata = {
  title: "Dashboard",
};

async function DashboardContent() {
  const data = await getRoadmapPayload();

  if (data.configured && !data.authenticated) {
    redirect("/auth/signin?next=/dashboard");
  }

  if (data.authenticated && data.profile && !data.profile.onboarding_completed) {
    redirect("/onboarding");
  }

  return (
    <AppShell
      authenticated={data.authenticated}
      userEmail={data.user?.email}
      profile={data.profile}
      pageTitle="Dashboard"
    >
      <SupabaseNotice
        configured={data.configured}
        authenticated={data.authenticated}
      />
      <DashboardView data={data} />
    </AppShell>
  );
}

export default function DashboardPage() {
  return (
    <Suspense fallback={<ShellSkeleton />}>
      <DashboardContent />
    </Suspense>
  );
}
