import { jsonError, jsonOk } from "@/lib/api/responses";
import {
  getRoadmapPayload,
  requireAuthenticatedContext,
} from "@/lib/services/dsa-service";

export async function GET() {
  try {
    await requireAuthenticatedContext();
    const payload = await getRoadmapPayload();
    return jsonOk({
      profile: payload.profile,
      stages: payload.stages,
      analytics: payload.analytics,
      recommendedNext: payload.recommendedNext,
    });
  } catch (error) {
    return jsonError(error, "Failed to load user progress.");
  }
}
