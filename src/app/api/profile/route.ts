import type { NextRequest } from "next/server";
import { jsonError, jsonOk } from "@/lib/api/responses";
import { profileUpdateSchema } from "@/lib/domain/validators";
import {
  requireAuthenticatedContext,
  updateProfileSettings,
} from "@/lib/services/dsa-service";

export async function GET() {
  try {
    const { user, profile } = await requireAuthenticatedContext();
    return jsonOk({
      user: {
        id: user.id,
        email: user.email ?? null,
        createdAt: user.created_at,
      },
      profile,
    });
  } catch (error) {
    return jsonError(error, "Failed to load profile.");
  }
}

export async function PATCH(request: NextRequest) {
  try {
    const body = await request.json();
    const parsed = profileUpdateSchema.parse(body);
    const profile = await updateProfileSettings(parsed);
    return jsonOk({ profile });
  } catch (error) {
    return jsonError(error, "Failed to update profile settings.");
  }
}
