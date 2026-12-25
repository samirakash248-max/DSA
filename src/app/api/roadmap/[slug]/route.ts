import type { NextRequest } from "next/server";
import { jsonError, jsonOk } from "@/lib/api/responses";
import { getTopicDetail, ServiceError } from "@/lib/services/dsa-service";

export async function GET(
  _request: NextRequest,
  context: { params: Promise<{ slug: string }> }
) {
  try {
    const { slug } = await context.params;
    const detail = await getTopicDetail(slug);
    if (!detail) {
      throw new ServiceError("NOT_FOUND", "Roadmap topic not found.", 404);
    }
    return jsonOk(detail);
  } catch (error) {
    return jsonError(error, "Failed to load roadmap topic.");
  }
}
