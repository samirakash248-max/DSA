import type { Metadata } from "next";
import { Suspense } from "react";
import { AppShell } from "@/components/layout/AppShell";
import { ShellSkeleton } from "@/components/layout/ShellSkeleton";
import { RoadmapView } from "@/components/roadmap/RoadmapView";
import { SupabaseNotice } from "@/components/ui/SupabaseNotice";
import { getRoadmapPayload } from "@/lib/services/dsa-service";

export const metadata: Metadata = {
  title: "DSA Roadmap",
};

async function RoadmapContent() {
  const data = await getRoadmapPayload();

  return (
    <AppShell
      authenticated={data.authenticated}
      userEmail={data.user?.email}
      profile={data.profile}
      pageTitle="DSA Roadmap"
    >
      <SupabaseNotice
        configured={data.configured}
        authenticated={data.authenticated}
      />
      <RoadmapView data={data} />
    </AppShell>
  );
}

export default function RoadmapPage() {
  return (
    <Suspense fallback={<ShellSkeleton />}>
      <RoadmapContent />
    </Suspense>
  );
}
