import { NextResponse } from "next/server";
import { ZodError } from "zod";
import { ServiceError } from "@/lib/services/dsa-service";

export function jsonOk<T>(data: T, status = 200) {
  return NextResponse.json(data, { status });
}

export function jsonError(
  error: unknown,
  fallbackMessage = "An unexpected server error occurred."
) {
  if (error instanceof ServiceError) {
    if (error.code === "DATABASE_ERROR") {
      console.error(`[API ${error.code}]`, error.message);
      return NextResponse.json(
        { error: fallbackMessage, code: error.code },
        { status: error.status }
      );
    }
    return NextResponse.json(
      { error: error.message, code: error.code },
      { status: error.status }
    );
  }

  if (error instanceof ZodError) {
    return NextResponse.json(
      {
        error: error.issues[0]?.message ?? "Invalid request payload.",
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

  const digest =
    typeof error === "object" && error !== null && "digest" in error
      ? String((error as { digest?: unknown }).digest)
      : "";
  if (
    digest === "NEXT_PRERENDER_INTERRUPTED" ||
    digest === "HANGING_PROMISE_REJECTION"
  ) {
    throw error;
  }

  console.error("[API INTERNAL_ERROR]", error);
  return NextResponse.json(
    { error: fallbackMessage, code: "INTERNAL_ERROR" },
    { status: 500 }
  );
}
