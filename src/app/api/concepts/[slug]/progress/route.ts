import type { NextRequest } from "next/server";
import { jsonError, jsonOk } from "@/lib/api/responses";
import { conceptProgressPatchSchema } from "@/lib/domain/validators";
import { updateConceptProgress } from "@/lib/services/dsa-service";

export async function PATCH(
  request: NextRequest,
  context: { params: Promise<{ slug: string }> }
) {
  try {
    const { slug } = await context.params;
    const body = await request.json();
    const parsed = conceptProgressPatchSchema.parse(body);
    const updated = await updateConceptProgress(slug, parsed);
    return jsonOk({ progress: updated });
  } catch (error) {
    return jsonError(error, "Failed to update concept progress.");
  }
}
