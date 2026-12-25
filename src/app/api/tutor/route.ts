import { NextResponse, type NextRequest } from "next/server";
import { ZodError } from "zod";
import { getAiTutorConfig } from "@/lib/ai/config";
import { getTutorQuotaStatus } from "@/lib/ai/rate-limiter";
import {
  generateTutorResponse,
  TutorServiceError,
} from "@/lib/ai/tutor-service";
import { jsonOk } from "@/lib/api/responses";
import { tutorRequestSchema } from "@/lib/domain/validators";
import { isSupabaseConfigured } from "@/lib/supabase/config";
import { createSupabaseServerClient } from "@/lib/supabase/server";

function getClientIp(request: NextRequest): string {
  const vercelIp = request.headers.get("x-vercel-forwarded-for");
  if (vercelIp) {
    return vercelIp.split(",")[0]?.trim() || "edge";
  }
  const realIp = request.headers.get("x-real-ip")?.trim();
  if (realIp) {
    return realIp;
  }
  const forwarded = request.headers.get("x-forwarded-for");
  if (forwarded) {
    return forwarded.split(",")[0]?.trim() || "local";
  }
  return "local";
}

async function resolveRequesterIdentity(request: NextRequest): Promise<{
  requesterKey: string;
  authRequired: boolean;
  authenticated: boolean;
}> {
  const supabaseConfigured = isSupabaseConfigured();
  if (!supabaseConfigured) {
    const requireAuthInProd =
      process.env.VERCEL === "1" || process.env.NODE_ENV === "production";
    return {
      requesterKey: `ip:${getClientIp(request)}`,
      authRequired: requireAuthInProd,
      authenticated: false,
    };
  }

  const supabase = await createSupabaseServerClient();
  if (!supabase) {
    const requireAuthInProd =
      process.env.VERCEL === "1" || process.env.NODE_ENV === "production";
    return {
      requesterKey: `ip:${getClientIp(request)}`,
      authRequired: requireAuthInProd,
      authenticated: false,
    };
  }

  const {
    data: { user },
  } = await supabase.auth.getUser();

  return {
    requesterKey: user ? `user:${user.id}` : `ip:${getClientIp(request)}`,
    authRequired: true,
    authenticated: Boolean(user),
  };
}

export async function GET(request: NextRequest) {
  const config = getAiTutorConfig();
  const identity = await resolveRequesterIdentity(request);
  const quota = getTutorQuotaStatus(
    identity.requesterKey,
    config.rateLimitMax,
    config.rateLimitWindowMinutes
  );

  return jsonOk({
    configured: config.configured,
    provider: config.provider,
    model: config.configured ? config.model : null,
    authRequired: identity.authRequired,
    authenticated: identity.authenticated,
    quota,
  });
}

export async function POST(request: NextRequest) {
  try {
    const identity = await resolveRequesterIdentity(request);
    if (identity.authRequired && !identity.authenticated) {
      throw new TutorServiceError(
        "UNAUTHORIZED",
        "Sign in to use the AI DSA Tutor.",
        401
      );
    }

    const body = await request.json();
    const parsed = tutorRequestSchema.parse(body);
    const result = await generateTutorResponse(parsed, identity.requesterKey);
    return jsonOk(result);
  } catch (error) {
    if (error instanceof TutorServiceError) {
      return NextResponse.json(
        {
          error: error.message,
          code: error.code,
          retryAfterSeconds: error.retryAfterSeconds ?? null,
        },
        {
          status: error.status,
          ...(error.retryAfterSeconds
            ? { headers: { "Retry-After": String(error.retryAfterSeconds) } }
            : {}),
        }
      );
    }

    if (error instanceof ZodError) {
      return NextResponse.json(
        {
          error: error.issues[0]?.message ?? "Invalid AI tutor request.",
          code: "VALIDATION_ERROR",
          issues: error.issues,
        },
        { status: 400 }
      );
    }

    if (error instanceof SyntaxError) {
      return NextResponse.json(
        { error: "Invalid JSON request body.", code: "INVALID_JSON" },
        { status: 400 }
      );
    }

    return NextResponse.json(
      {
        error: "Unable to complete AI tutor request right now.",
        code: "INTERNAL_ERROR",
      },
      { status: 500 }
    );
  }
}
