import type { Metadata } from "next";
import { redirect } from "next/navigation";
import { Suspense } from "react";
import { AppShell } from "@/components/layout/AppShell";
import { ShellSkeleton } from "@/components/layout/ShellSkeleton";
import { OnboardingView } from "@/components/onboarding/OnboardingView";
import { SupabaseNotice } from "@/components/ui/SupabaseNotice";
import { getRoadmapPayload } from "@/lib/services/dsa-service";

export const metadata: Metadata = {
  title: "Personalize Your Path",
};

async function OnboardingContent() {
  const data = await getRoadmapPayload();

  if (data.configured && !data.authenticated) {
    redirect("/auth/signin?next=/onboarding");
  }

  return (
    <AppShell
      authenticated={data.authenticated}
      userEmail={data.user?.email}
      profile={data.profile}
      pageTitle="Onboarding"
    >
      <SupabaseNotice
        configured={data.configured}
        authenticated={data.authenticated}
      />
      <OnboardingView data={data} />
    </AppShell>
  );
}

export default function OnboardingPage() {
  return (
    <Suspense fallback={<ShellSkeleton />}>
      <OnboardingContent />
    </Suspense>
  );
}
