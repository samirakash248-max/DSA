import type { NextRequest } from "next/server";
import { jsonError, jsonOk } from "@/lib/api/responses";
import { questionProgressPatchSchema } from "@/lib/domain/validators";
import { updateQuestionProgress } from "@/lib/services/dsa-service";

export async function PATCH(
  request: NextRequest,
  context: { params: Promise<{ id: string }> }
) {
  try {
    const { id } = await context.params;
    const body = await request.json();
    const parsed = questionProgressPatchSchema.parse(body);
    const updated = await updateQuestionProgress(id, parsed);
    return jsonOk({ progress: updated });
  } catch (error) {
    return jsonError(error, "Failed to update question progress.");
  }
}
