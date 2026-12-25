import type { Metadata } from "next";
import { Suspense } from "react";
import { AppShell } from "@/components/layout/AppShell";
import { ShellSkeleton } from "@/components/layout/ShellSkeleton";
import { QuestionsView } from "@/components/questions/QuestionsView";
import { SupabaseNotice } from "@/components/ui/SupabaseNotice";
import { getRoadmapPayload } from "@/lib/services/dsa-service";

export const metadata: Metadata = {
  title: "Recommended Questions",
};

async function QuestionsContent({
  searchParams,
}: {
  searchParams: Promise<{
    status?: string;
    highlight?: string;
    concept?: string;
    topic?: string;
  }>;
}) {
  const [data, params] = await Promise.all([
    getRoadmapPayload(),
    searchParams,
  ]);

  return (
    <AppShell
      authenticated={data.authenticated}
      userEmail={data.user?.email}
      profile={data.profile}
      pageTitle="Recommended Questions"
    >
      <SupabaseNotice
        configured={data.configured}
        authenticated={data.authenticated}
      />
      <QuestionsView
        data={data}
        initialStatus={params.status ?? "all"}
        initialConcept={params.concept}
        initialTopic={params.topic}
        highlightSlug={params.highlight}
      />
    </AppShell>
  );
}

export default function QuestionsPage({
  searchParams,
}: {
  searchParams: Promise<{
    status?: string;
    highlight?: string;
    concept?: string;
    topic?: string;
  }>;
}) {
  return (
    <Suspense fallback={<ShellSkeleton />}>
      <QuestionsContent searchParams={searchParams} />
    </Suspense>
  );
}
