import type { NextRequest } from "next/server";
import { jsonError, jsonOk } from "@/lib/api/responses";
import { getConceptDetail, ServiceError } from "@/lib/services/dsa-service";

export async function GET(
  _request: NextRequest,
  context: { params: Promise<{ slug: string }> }
) {
  try {
    const { slug } = await context.params;
    const detail = await getConceptDetail(slug);
    if (!detail) {
      throw new ServiceError("NOT_FOUND", "Concept not found.", 404);
    }
    return jsonOk(detail);
  } catch (error) {
    return jsonError(error, "Failed to load concept.");
  }
}
