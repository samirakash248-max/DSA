import type { Metadata } from "next";
import { Suspense } from "react";
import { SignInForm } from "@/components/auth/AuthForms";
import { isSupabaseConfigured } from "@/lib/supabase/config";

export const metadata: Metadata = {
  title: "Sign In",
};

const CALLBACK_ERROR_MESSAGES: Record<string, string> = {
  pkce_missing:
    "Your email may already be confirmed, but this link was opened in a different browser or after cookies cleared. Try signing in directly below with your email and password.",
  expired:
    "This confirmation or reset link expired or was already used. If your email is already confirmed, sign in below; otherwise request a new link.",
  missing_token:
    "No verification code arrived at the callback. Make sure your Supabase Redirect URLs allow this site's /auth/callback** URL (or sign in below if already confirmed).",
  exchange_failed:
    "Email confirmation or authentication callback failed. If your email was already confirmed, try signing in below — otherwise request a new link.",
};

async function SignInContent({
  searchParams,
}: {
  searchParams: Promise<{ next?: string; error?: string; reason?: string }>;
}) {
  const params = await searchParams;
  const configured = isSupabaseConfigured();
  const initialError =
    params.error === "auth_callback_failed"
      ? CALLBACK_ERROR_MESSAGES[params.reason ?? ""] ??
        CALLBACK_ERROR_MESSAGES.exchange_failed
      : undefined;

  return (
    <SignInForm
      nextPath={params.next ?? "/dashboard"}
      supabaseConfigured={configured}
      initialError={initialError}
    />
  );
}

export default function SignInPage({
  searchParams,
}: {
  searchParams: Promise<{ next?: string; error?: string; reason?: string }>;
}) {
  return (
    <Suspense fallback={<div className="p-8 text-center text-sm text-ink-muted">Loading sign in...</div>}>
      <SignInContent searchParams={searchParams} />
    </Suspense>
  );
}
