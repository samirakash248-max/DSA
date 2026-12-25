import type { NextRequest } from "next/server";
import { jsonError, jsonOk } from "@/lib/api/responses";
import { resetProgressSchema } from "@/lib/domain/validators";
import { resetUserProgress } from "@/lib/services/dsa-service";

export async function POST(request: NextRequest) {
  try {
    const body = await request.json();
    resetProgressSchema.parse(body);
    await resetUserProgress();
    return jsonOk({ reset: true });
  } catch (error) {
    return jsonError(error, "Failed to reset learning progress.");
  }
}
