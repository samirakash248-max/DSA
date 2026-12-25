import type { NextRequest } from "next/server";
import { jsonError, jsonOk } from "@/lib/api/responses";
import { topicProgressPatchSchema } from "@/lib/domain/validators";
import { updateTopicProgress } from "@/lib/services/dsa-service";

export async function PATCH(
  request: NextRequest,
  context: { params: Promise<{ slug: string }> }
) {
  try {
    const { slug } = await context.params;
    const body = await request.json();
    const parsed = topicProgressPatchSchema.parse(body);
    const updated = await updateTopicProgress(slug, parsed.status);
    return jsonOk({ progress: updated });
  } catch (error) {
    return jsonError(error, "Failed to update topic progress.");
  }
}
