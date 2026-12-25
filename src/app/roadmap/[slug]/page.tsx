import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { AppShell } from "@/components/layout/AppShell";
import { ShellSkeleton } from "@/components/layout/ShellSkeleton";
import { TopicDetailView } from "@/components/roadmap/TopicDetailView";
import { SupabaseNotice } from "@/components/ui/SupabaseNotice";
import { getTopicDetail } from "@/lib/services/dsa-service";

export async function generateMetadata({
  params,
}: {
  params: Promise<{ slug: string }>;
}): Promise<Metadata> {
  const { slug } = await params;
  return {
    title: slug
      .split("-")
      .map((w) => w.charAt(0).toUpperCase() + w.slice(1))
      .join(" "),
  };
}

async function TopicDetailContent({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const detail = await getTopicDetail(slug);
  if (!detail) {
    notFound();
  }

  return (
    <AppShell
      authenticated={detail.authenticated}
      userEmail={detail.user?.email}
      profile={detail.profile}
      pageTitle={`Topic ${detail.topic.order_index}: ${detail.topic.title}`}
    >
      <SupabaseNotice
        configured={detail.configured}
        authenticated={detail.authenticated}
      />
      <TopicDetailView
        authenticated={detail.authenticated}
        profile={detail.profile}
        topic={detail.topic}
        isRecommendedNext={detail.isRecommendedNext}
        prevTopic={detail.prevTopic}
        nextTopic={detail.nextTopic}
      />
    </AppShell>
  );
}

export default function RoadmapTopicPage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  return (
    <Suspense fallback={<ShellSkeleton />}>
      <TopicDetailContent params={params} />
    </Suspense>
  );
}
