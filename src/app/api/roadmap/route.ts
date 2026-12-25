import { jsonError, jsonOk } from "@/lib/api/responses";
import { getRoadmapPayload } from "@/lib/services/dsa-service";

export async function GET() {
  try {
    const payload = await getRoadmapPayload();
    return jsonOk(payload);
  } catch (error) {
    return jsonError(error, "Failed to load DSA roadmap.");
  }
}
