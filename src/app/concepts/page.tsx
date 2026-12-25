import type { Metadata } from "next";
import { Suspense } from "react";
import { ConceptsLibraryView } from "@/components/concepts/ConceptsLibraryView";
import { AppShell } from "@/components/layout/AppShell";
import { ShellSkeleton } from "@/components/layout/ShellSkeleton";
import { SupabaseNotice } from "@/components/ui/SupabaseNotice";
import { getRoadmapPayload } from "@/lib/services/dsa-service";

export const metadata: Metadata = {
  title: "Concepts Library",
};

async function ConceptsContent() {
  const data = await getRoadmapPayload();

  return (
    <AppShell
      authenticated={data.authenticated}
      userEmail={data.user?.email}
      profile={data.profile}
      pageTitle="Concepts Library"
    >
      <SupabaseNotice
        configured={data.configured}
        authenticated={data.authenticated}
      />
      <ConceptsLibraryView data={data} />
    </AppShell>
  );
}

export default function ConceptsPage() {
  return (
    <Suspense fallback={<ShellSkeleton />}>
      <ConceptsContent />
    </Suspense>
  );
}
