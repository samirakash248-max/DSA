import { jsonError, jsonOk } from "@/lib/api/responses";
import { getRoadmapPayload } from "@/lib/services/dsa-service";

export async function GET(request: Request) {
  try {
    const url = new URL(request.url);
    const stageSlug = url.searchParams.get("stage")?.trim() ?? "";
    const status = url.searchParams.get("status")?.trim() ?? "";
    const bookmarked = url.searchParams.get("bookmarked") === "true";
    const query = url.searchParams.get("q")?.trim().toLowerCase() ?? "";

    const payload = await getRoadmapPayload();
    let concepts = payload.stages.flatMap((s) => s.concepts);

    if (stageSlug && stageSlug !== "all") {
      concepts = concepts.filter((c) => c.stageSlug === stageSlug);
    }
    if (status && status !== "all") {
      concepts = concepts.filter((c) => c.progress.status === status);
    }
    if (bookmarked) {
      concepts = concepts.filter((c) => c.progress.bookmarked);
    }
    if (query) {
      concepts = concepts.filter(
        (c) =>
          c.title.toLowerCase().includes(query) ||
          c.summary.toLowerCase().includes(query) ||
          c.stageTitle.toLowerCase().includes(query)
      );
    }

    return jsonOk({
      configured: payload.configured,
      authenticated: payload.authenticated,
      concepts,
    });
  } catch (error) {
    return jsonError(error, "Failed to load concepts.");
  }
}
