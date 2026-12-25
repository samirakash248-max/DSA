import type { Metadata } from "next";
import { notFound } from "next/navigation";
import { Suspense } from "react";
import { ConceptDetailView } from "@/components/concepts/ConceptDetailView";
import { AppShell } from "@/components/layout/AppShell";
import { ShellSkeleton } from "@/components/layout/ShellSkeleton";
import { SupabaseNotice } from "@/components/ui/SupabaseNotice";
import { getConceptDetail } from "@/lib/services/dsa-service";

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

async function ConceptDetailContent({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  const { slug } = await params;
  const detail = await getConceptDetail(slug);
  if (!detail) {
    notFound();
  }

  return (
    <AppShell
      authenticated={detail.authenticated}
      userEmail={detail.user?.email}
      profile={detail.profile}
      pageTitle={detail.concept.title}
    >
      <SupabaseNotice
        configured={detail.configured}
        authenticated={detail.authenticated}
      />
      <ConceptDetailView
        authenticated={detail.authenticated}
        profile={detail.profile}
        concept={detail.concept}
        relatedQuestions={detail.relatedQuestions}
        prevConcept={detail.prevConcept}
        nextConcept={detail.nextConcept}
      />
    </AppShell>
  );
}

export default function ConceptDetailPage({
  params,
}: {
  params: Promise<{ slug: string }>;
}) {
  return (
    <Suspense fallback={<ShellSkeleton />}>
      <ConceptDetailContent params={params} />
    </Suspense>
  );
}
