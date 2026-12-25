import { NextResponse, type NextRequest } from "next/server";
import { sanitizeRedirectPath } from "@/lib/security/redirects";
import { createSupabaseServerClient } from "@/lib/supabase/server";

type EmailOtpType =
  | "signup"
  | "recovery"
  | "invite"
  | "email_change"
  | "email"
  | "magiclink";

const ALLOWED_OTP_TYPES = new Set<string>([
  "signup",
  "recovery",
  "invite",
  "email_change",
  "email",
  "magiclink",
]);

type CallbackFailureReason =
  | "pkce_missing"
  | "expired"
  | "missing_token"
  | "exchange_failed";

function classifyCallbackError(
  error: { code?: string; message?: string } | null | undefined
): CallbackFailureReason {
  const code = (error?.code ?? "").toLowerCase();
  const msg = (error?.message ?? "").toLowerCase();
  if (
    code.includes("pkce") ||
    msg.includes("code verifier") ||
    msg.includes("pkce")
  ) {
    return "pkce_missing";
  }
  if (
    code.includes("expired") ||
    code.includes("otp") ||
    msg.includes("expired") ||
    msg.includes("invalid")
  ) {
    return "expired";
  }
  return "exchange_failed";
}

function redirectToSignIn(origin: string, reason: CallbackFailureReason) {
  return NextResponse.redirect(
    `${origin}/auth/signin?error=auth_callback_failed&reason=${reason}`
  );
}

export async function GET(request: NextRequest) {
  const { searchParams, origin } = new URL(request.url);
  const code = searchParams.get("code");
  const tokenHash = searchParams.get("token_hash");
  const typeParam = searchParams.get("type");
  const providerError = searchParams.get("error");
  const providerErrorCode = searchParams.get("error_code");
  const safeNext = sanitizeRedirectPath(searchParams.get("next"), "/dashboard");

  if (providerError || providerErrorCode) {
    const reason = classifyCallbackError({
      code: providerErrorCode ?? providerError ?? "",
      message: searchParams.get("error_description") ?? "",
    });
    console.error("[Auth callback provider error]", {
      providerError,
      providerErrorCode,
      reason,
    });
    return redirectToSignIn(origin, reason);
  }

  const supabase = await createSupabaseServerClient();
  if (!supabase) {
    console.error("[Auth callback error] Supabase is not configured.");
    return redirectToSignIn(origin, "exchange_failed");
  }

  if (!code && !(tokenHash && typeParam && ALLOWED_OTP_TYPES.has(typeParam))) {
    console.error("[Auth callback error] Missing code or token_hash", {
      hasCode: Boolean(code),
      hasTokenHash: Boolean(tokenHash),
      typeParam,
    });
    return redirectToSignIn(origin, "missing_token");
  }

  let verified = false;
  let failureReason: CallbackFailureReason = "exchange_failed";
  if (code) {
    const { error } = await supabase.auth.exchangeCodeForSession(code);
    if (error) {
      failureReason = classifyCallbackError(error);
      console.error("[Auth callback exchangeCodeForSession failed]", {
        code: error.code ?? null,
        name: error.name ?? null,
        message: error.message,
        reason: failureReason,
      });
    } else {
      verified = true;
    }
  } else if (tokenHash && typeParam && ALLOWED_OTP_TYPES.has(typeParam)) {
    const { error } = await supabase.auth.verifyOtp({
      token_hash: tokenHash,
      type: typeParam as EmailOtpType,
    });
    if (error) {
      failureReason = classifyCallbackError(error);
      console.error("[Auth callback verifyOtp failed]", {
        code: error.code ?? null,
        name: error.name ?? null,
        message: error.message,
        typeParam,
        reason: failureReason,
      });
    } else {
      verified = true;
    }
  }

  if (verified) {
    if (typeParam === "recovery") {
      return NextResponse.redirect(`${origin}/auth/reset-password`);
    }

    if (safeNext === "/dashboard") {
      const {
        data: { user },
      } = await supabase.auth.getUser();
      if (user) {
        const { data: profile } = await supabase
          .from("profiles")
          .select("onboarding_completed")
          .eq("id", user.id)
          .maybeSingle();
        if (!profile || !profile.onboarding_completed) {
          return NextResponse.redirect(`${origin}/onboarding`);
        }
      }
    }

    return NextResponse.redirect(`${origin}${safeNext}`);
  }

  return redirectToSignIn(origin, failureReason);
}
