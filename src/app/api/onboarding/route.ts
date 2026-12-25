import type { NextRequest } from "next/server";
import { jsonError, jsonOk } from "@/lib/api/responses";
import { onboardingSchema } from "@/lib/domain/validators";
import {
  getRoadmapPayload,
  saveOnboardingPreferences,
} from "@/lib/services/dsa-service";

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    const parsed = onboardingSchema.parse(body);
    const profile = await saveOnboardingPreferences(parsed);
    const roadmap = await getRoadmapPayload();
    return jsonOk({
      profile,
      personalization: roadmap.personalization,
      recommendedNextTopic: roadmap.recommendedNextTopic,
    });
  } catch (error) {
    return jsonError(error, "Failed to save onboarding preferences.");
  }
}
