"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useRef, useState } from "react";
import { AlertCircle, CheckCircle2, Compass, Eye, EyeOff } from "lucide-react";
import {
  FormLiveAnnouncer,
  useAccessibleFormValidation,
} from "@/components/ui/FormErrorAnnouncer";
import { ThemeToggle } from "@/components/ui/ThemeToggle";
import { signInSchema, signUpSchema } from "@/lib/domain/validators";
import { sanitizeRedirectPath } from "@/lib/security/redirects";
import { createSupabaseBrowserClient } from "@/lib/supabase/client";

export function SignInForm({
  nextPath = "/dashboard",
  supabaseConfigured,
  initialError,
}: {
  nextPath?: string;
  supabaseConfigured: boolean;
  initialError?: string;
}) {
  const router = useRouter();
  const formRef = useRef<HTMLFormElement>(null);
  const emailRef = useRef<HTMLInputElement>(null);
  const passwordRef = useRef<HTMLInputElement>(null);
  const announcerRef = useAccessibleFormValidation(formRef);

  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState<string | null>(initialError ?? null);
  const [unconfirmedEmail, setUnconfirmedEmail] = useState<string | null>(null);
  const [resendingConfirmation, setResendingConfirmation] = useState(false);
  const [resendNotice, setResendNotice] = useState<string | null>(null);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setFormError(null);
    setUnconfirmedEmail(null);
    setResendNotice(null);

    if (!formRef.current?.checkValidity()) {
      const firstInvalid = formRef.current?.querySelector<HTMLElement>(":invalid");
      firstInvalid?.focus();
      return;
    }

    const parsed = signInSchema.safeParse({ email, password });
    if (!parsed.success) {
      setFormError(parsed.error.issues[0]?.message ?? "Check your sign-in details.");
      emailRef.current?.focus();
      return;
    }

    const supabase = createSupabaseBrowserClient();
    if (!supabase) {
      setFormError(
        "Supabase is not configured yet. Add NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY to .env.local."
      );
      return;
    }

    setSubmitting(true);
    try {
      const { error } = await supabase.auth.signInWithPassword({
        email: parsed.data.email,
        password: parsed.data.password,
      });

      if (error) {
        setFormError(error.message);
        if (error.message.toLowerCase().includes("not confirmed")) {
          setUnconfirmedEmail(parsed.data.email);
        }
        passwordRef.current?.focus();
        return;
      }

      const safeNext = sanitizeRedirectPath(nextPath, "/dashboard");
      router.push(safeNext);
      router.refresh();
    } catch {
      setFormError("Unable to reach authentication service. Please try again.");
    } finally {
      setSubmitting(false);
    }
  }

  async function handleResendConfirmation() {
    const targetEmail = (unconfirmedEmail ?? email).trim();
    const supabase = createSupabaseBrowserClient();
    if (!supabase || !targetEmail) {
      setFormError("Enter your email address first to resend verification.");
      return;
    }

    setResendingConfirmation(true);
    setResendNotice(null);
    try {
      const { error: resendError } = await supabase.auth.resend({
        type: "signup",
        email: targetEmail,
        options: {
          emailRedirectTo: `${window.location.origin}/auth/callback?next=/onboarding`,
        },
      });
      if (resendError) {
        setFormError(resendError.message);
      } else {
        setResendNotice(`Verification email resent to ${targetEmail}. Check your inbox.`);
      }
    } catch {
      setFormError("Unable to resend verification email right now.");
    } finally {
      setResendingConfirmation(false);
    }
  }

  return (
    <AuthShell title="Sign in to DSA Path" subtitle="Pick up right where you left off on your roadmap.">
      <form
        ref={formRef}
        onSubmit={handleSubmit}
        method="post"
        className="space-y-5"
        aria-label="Sign in form"
      >
        <FormLiveAnnouncer announcerRef={announcerRef} />

        {!supabaseConfigured ? (
          <div
            role="status"
            className="rounded-lg border border-warning/40 bg-warning-soft p-3 text-sm text-ink"
          >
            Supabase credentials are not configured in <code>.env.local</code> yet.
          </div>
        ) : null}

        {formError ? (
          <div
            role="alert"
            className="space-y-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-sm text-danger"
          >
            <div className="flex items-start gap-2">
              <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
              <span>{formError}</span>
            </div>
            {unconfirmedEmail ? (
              <button
                type="button"
                disabled={resendingConfirmation}
                onClick={handleResendConfirmation}
                className="inline-flex min-h-9 items-center rounded-md border border-danger/40 bg-surface px-3 text-xs font-semibold text-ink hover:bg-elevated disabled:opacity-60 cursor-pointer"
              >
                {resendingConfirmation ? "Sending verification..." : "Resend verification email"}
              </button>
            ) : null}
          </div>
        ) : null}

        {resendNotice ? (
          <div
            role="status"
            className="flex items-start gap-2 rounded-lg border border-success/40 bg-success-soft p-3 text-sm text-ink"
          >
            <CheckCircle2 className="mt-0.5 h-4 w-4 shrink-0 text-success" aria-hidden="true" />
            <span>{resendNotice}</span>
          </div>
        ) : null}

        <div className="dsa-field flex flex-col gap-1.5">
          <label htmlFor="signin-email" className="text-sm font-semibold text-ink">
            Email address <span aria-hidden="true">*</span>
          </label>
          <span id="signin-email-hint" className="text-xs text-ink-muted">
            Format: you@example.com
          </span>
          <input
            ref={emailRef}
            id="signin-email"
            name="email"
            type="email"
            required
            autoComplete="username"
            spellCheck={false}
            enterKeyHint="next"
            aria-describedby="signin-email-hint"
            data-error="signin-email-error"
            value={email}
            onChange={(e) => setEmail(e.target.value)}
            className="dsa-input w-full"
          />
          <div id="signin-email-error" className="dsa-error-msg">
            <span role="img" aria-label="Error">
              !
            </span>{" "}
            <span>Enter an email address in the format you@example.com.</span>
          </div>
        </div>

        <div className="dsa-field flex flex-col gap-1.5">
          <div className="flex items-center justify-between gap-2">
            <label htmlFor="signin-password" className="text-sm font-semibold text-ink">
              Password <span aria-hidden="true">*</span>
            </label>
            <Link
              href="/auth/forgot-password"
              className="text-xs font-medium text-brand hover:underline"
            >
              Forgot password?
            </Link>
          </div>
          <div className="relative flex items-center">
            <input
              ref={passwordRef}
              id="signin-password"
              name="password"
              type={showPassword ? "text" : "password"}
              required
              autoComplete="current-password"
              enterKeyHint="done"
              data-error="signin-password-error"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              className="dsa-input w-full pe-12"
            />
            <button
              type="button"
              aria-pressed={showPassword}
              aria-label={showPassword ? "Hide password" : "Show password"}
              aria-describedby="signin-pwd-toggle-warn"
              onClick={() => setShowPassword((prev) => !prev)}
              className="absolute end-1.5 inline-flex h-9 w-9 items-center justify-center rounded-md text-ink-muted hover:bg-elevated hover:text-ink cursor-pointer"
            >
              {showPassword ? (
                <EyeOff className="h-4 w-4" aria-hidden="true" />
              ) : (
                <Eye className="h-4 w-4" aria-hidden="true" />
              )}
            </button>
          </div>
          <span id="signin-pwd-toggle-warn" className="visually-hidden">
            Warning: showing password displays it on the screen.
          </span>
          <div id="signin-password-error" className="dsa-error-msg">
            <span role="img" aria-label="Error">
              !
            </span>{" "}
            <span>Enter your account password.</span>
          </div>
        </div>

        <button
          type="submit"
          disabled={submitting}
          className="flex min-h-12 w-full items-center justify-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink transition-colors hover:bg-brand-hover disabled:opacity-60 cursor-pointer"
        >
          {submitting ? "Signing in..." : "Sign in"}
        </button>

        <p className="text-center text-sm text-ink-muted">
          New to DSA Path?{" "}
          <Link href="/auth/signup" className="font-semibold text-brand hover:underline">
            Create an account
          </Link>
        </p>
      </form>
    </AuthShell>
  );
}

export function SignUpForm({
  supabaseConfigured,
}: {
  supabaseConfigured: boolean;
}) {
  const router = useRouter();
  const formRef = useRef<HTMLFormElement>(null);
  const nameRef = useRef<HTMLInputElement>(null);
  const emailRef = useRef<HTMLInputElement>(null);
  const passwordRef = useRef<HTMLInputElement>(null);
  const announcerRef = useAccessibleFormValidation(formRef);

  const [fullName, setFullName] = useState("");
  const [email, setEmail] = useState("");
  const [password, setPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [formError, setFormError] = useState<string | null>(null);
  const [needsEmailConfirm, setNeedsEmailConfirm] = useState(false);
  const [resending, setResending] = useState(false);
  const [resendMessage, setResendMessage] = useState<string | null>(null);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setFormError(null);

    if (!formRef.current?.checkValidity()) {
      const firstInvalid = formRef.current?.querySelector<HTMLElement>(":invalid");
      firstInvalid?.focus();
      return;
    }

    const parsed = signUpSchema.safeParse({ fullName, email, password });
    if (!parsed.success) {
      setFormError(parsed.error.issues[0]?.message ?? "Please review your inputs.");
      return;
    }

    const supabase = createSupabaseBrowserClient();
    if (!supabase) {
      setFormError(
        "Supabase is not configured yet. Add NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY to .env.local."
      );
      return;
    }

    setSubmitting(true);
    try {
      const { data, error } = await supabase.auth.signUp({
        email: parsed.data.email,
        password: parsed.data.password,
        options: {
          data: { full_name: parsed.data.fullName },
          emailRedirectTo: `${window.location.origin}/auth/callback?next=/onboarding`,
        },
      });

      if (error) {
        setFormError(error.message);
        return;
      }

      if (data.session) {
        router.push("/onboarding");
        router.refresh();
      } else {
        setNeedsEmailConfirm(true);
      }
    } catch {
      setFormError("Unable to create account right now. Please try again.");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <AuthShell
      title="Create your DSA Path account"
      subtitle="Save your solved problems, confidence ratings, notes, and streaks across sessions."
    >
      {needsEmailConfirm ? (
        <div role="status" className="space-y-4 rounded-xl border border-success/40 bg-success-soft p-5">
          <div className="flex items-start gap-3">
            <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-success" aria-hidden="true" />
            <div className="space-y-1 text-sm">
              <p className="font-semibold text-ink">Check your email to confirm</p>
              <p className="text-ink-secondary">
                We sent a verification link to <strong>{email}</strong>. Click the link to activate your account and jump into your roadmap.
              </p>
            </div>
          </div>

          {resendMessage ? (
            <p className="text-xs font-medium text-ink">{resendMessage}</p>
          ) : null}

          <div className="flex flex-wrap items-center gap-2.5">
            <Link
              href="/auth/signin"
              className="inline-flex min-h-10 items-center justify-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
            >
              Back to Sign in
            </Link>
            <button
              type="button"
              disabled={resending}
              onClick={async () => {
                const supabase = createSupabaseBrowserClient();
                if (!supabase || !email.trim()) return;
                setResending(true);
                setResendMessage(null);
                try {
                  const { error: resendErr } = await supabase.auth.resend({
                    type: "signup",
                    email: email.trim(),
                    options: {
                      emailRedirectTo: `${window.location.origin}/auth/callback?next=/onboarding`,
                    },
                  });
                  setResendMessage(
                    resendErr
                      ? resendErr.message
                      : `Verification email resent to ${email.trim()}.`
                  );
                } catch {
                  setResendMessage("Unable to resend verification email right now.");
                } finally {
                  setResending(false);
                }
              }}
              className="inline-flex min-h-10 items-center justify-center rounded-lg border border-line bg-surface px-4 text-sm font-semibold text-ink hover:bg-elevated disabled:opacity-60 cursor-pointer"
            >
              {resending ? "Sending..." : "Resend verification email"}
            </button>
          </div>
        </div>
      ) : (
        <form
          ref={formRef}
          onSubmit={handleSubmit}
          method="post"
          className="space-y-5"
          aria-label="Create account form"
        >
          <FormLiveAnnouncer announcerRef={announcerRef} />

          {!supabaseConfigured ? (
            <div
              role="status"
              className="rounded-lg border border-warning/40 bg-warning-soft p-3 text-sm text-ink"
            >
              Supabase credentials are not configured in <code>.env.local</code> yet.
            </div>
          ) : null}

          {formError ? (
            <div
              role="alert"
              className="flex items-start gap-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-sm text-danger"
            >
              <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
              <span>{formError}</span>
            </div>
          ) : null}

          <div className="dsa-field flex flex-col gap-1.5">
            <label htmlFor="signup-name" className="text-sm font-semibold text-ink">
              Full name <span aria-hidden="true">*</span>
            </label>
            <input
              ref={nameRef}
              id="signup-name"
              name="full-name"
              type="text"
              required
              autoComplete="name"
              enterKeyHint="next"
              data-error="signup-name-error"
              value={fullName}
              onChange={(e) => setFullName(e.target.value)}
              className="dsa-input w-full"
            />
            <div id="signup-name-error" className="dsa-error-msg">
              <span role="img" aria-label="Error">
                !
              </span>{" "}
              <span>Please enter your full name.</span>
            </div>
          </div>

          <div className="dsa-field flex flex-col gap-1.5">
            <label htmlFor="signup-email" className="text-sm font-semibold text-ink">
              Email address <span aria-hidden="true">*</span>
            </label>
            <span id="signup-email-hint" className="text-xs text-ink-muted">
              Format: you@example.com
            </span>
            <input
              ref={emailRef}
              id="signup-email"
              name="email"
              type="email"
              required
              autoComplete="username"
              spellCheck={false}
              enterKeyHint="next"
              aria-describedby="signup-email-hint"
              data-error="signup-email-error"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="dsa-input w-full"
            />
            <div id="signup-email-error" className="dsa-error-msg">
              <span role="img" aria-label="Error">
                !
              </span>{" "}
              <span>Enter an email address in the format you@example.com.</span>
            </div>
          </div>

          <div className="dsa-field flex flex-col gap-1.5">
            <label htmlFor="signup-password" className="text-sm font-semibold text-ink">
              Password <span aria-hidden="true">*</span>
            </label>
            <span id="signup-pwd-rules" className="text-xs text-ink-muted">
              Must be at least 8 characters.
            </span>
            <div className="relative flex items-center">
              <input
                ref={passwordRef}
                id="signup-password"
                name="new-password"
                type={showPassword ? "text" : "password"}
                required
                minLength={8}
                autoComplete="new-password"
                enterKeyHint="done"
                aria-describedby="signup-pwd-rules"
                data-error="signup-pwd-error"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                className="dsa-input w-full pe-12"
              />
              <button
                type="button"
                aria-pressed={showPassword}
                aria-label={showPassword ? "Hide password" : "Show password"}
                aria-describedby="signup-pwd-toggle-warn"
                onClick={() => setShowPassword((prev) => !prev)}
                className="absolute end-1.5 inline-flex h-9 w-9 items-center justify-center rounded-md text-ink-muted hover:bg-elevated hover:text-ink cursor-pointer"
              >
                {showPassword ? (
                  <EyeOff className="h-4 w-4" aria-hidden="true" />
                ) : (
                  <Eye className="h-4 w-4" aria-hidden="true" />
                )}
              </button>
            </div>
            <span id="signup-pwd-toggle-warn" className="visually-hidden">
              Warning: showing password displays it on the screen.
            </span>
            <div id="signup-pwd-error" className="dsa-error-msg">
              <span role="img" aria-label="Error">
                !
              </span>{" "}
              <span>Password must contain at least 8 characters.</span>
            </div>
          </div>

          <button
            type="submit"
            disabled={submitting}
            className="flex min-h-12 w-full items-center justify-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink transition-colors hover:bg-brand-hover disabled:opacity-60 cursor-pointer"
          >
            {submitting ? "Creating account..." : "Create account"}
          </button>

          <p className="text-center text-sm text-ink-muted">
            Already have an account?{" "}
            <Link href="/auth/signin" className="font-semibold text-brand hover:underline">
              Sign in
            </Link>
          </p>
        </form>
      )}
    </AuthShell>
  );
}

export function ForgotPasswordForm() {
  const formRef = useRef<HTMLFormElement>(null);
  const announcerRef = useAccessibleFormValidation(formRef);
  const [email, setEmail] = useState("");
  const [submitting, setSubmitting] = useState(false);
  const [sent, setSent] = useState(false);
  const [error, setError] = useState<string | null>(null);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setError(null);
    if (!formRef.current?.checkValidity()) {
      formRef.current?.querySelector<HTMLElement>(":invalid")?.focus();
      return;
    }

    const supabase = createSupabaseBrowserClient();
    if (!supabase) {
      setError("Supabase is not configured in .env.local yet.");
      return;
    }

    setSubmitting(true);
    try {
      const { error: resetErr } = await supabase.auth.resetPasswordForEmail(
        email.trim(),
        {
          redirectTo: `${window.location.origin}/auth/callback?next=/auth/reset-password`,
        }
      );
      if (resetErr) {
        setError(resetErr.message);
        return;
      }
      setSent(true);
    } catch {
      setError("Failed to request password reset.");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <AuthShell
      title="Reset your password"
      subtitle="Enter your email and we will send a recovery link."
    >
      {sent ? (
        <div role="status" className="space-y-4 rounded-xl border border-success/40 bg-success-soft p-5">
          <p className="text-sm font-semibold text-ink">
            Reset instructions sent to {email}
          </p>
          <p className="text-sm text-ink-secondary">
            Open the link in your inbox to verify your recovery session and choose a new password.
          </p>
          <Link
            href="/auth/signin"
            className="inline-flex min-h-10 items-center justify-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink"
          >
            Return to Sign in
          </Link>
        </div>
      ) : (
        <form ref={formRef} onSubmit={handleSubmit} method="post" className="space-y-5">
          <FormLiveAnnouncer announcerRef={announcerRef} />
          {error ? (
            <div
              role="alert"
              className="flex items-start gap-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-sm text-danger"
            >
              <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
              <span>{error}</span>
            </div>
          ) : null}

          <div className="dsa-field flex flex-col gap-1.5">
            <label htmlFor="reset-email" className="text-sm font-semibold text-ink">
              Email address <span aria-hidden="true">*</span>
            </label>
            <input
              id="reset-email"
              name="email"
              type="email"
              required
              autoComplete="email"
              spellCheck={false}
              data-error="reset-email-error"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              className="dsa-input w-full"
            />
            <div id="reset-email-error" className="dsa-error-msg">
              <span role="img" aria-label="Error">
                !
              </span>{" "}
              <span>Enter a valid email address.</span>
            </div>
          </div>

          <button
            type="submit"
            disabled={submitting}
            className="flex min-h-12 w-full items-center justify-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover disabled:opacity-60 cursor-pointer"
          >
            {submitting ? "Sending link..." : "Send reset link"}
          </button>

          <p className="text-center text-sm text-ink-muted">
            <Link href="/auth/signin" className="font-semibold text-brand hover:underline">
              Back to Sign in
            </Link>
          </p>
        </form>
      )}
    </AuthShell>
  );
}

export function ResetPasswordForm({
  supabaseConfigured = true,
}: {
  supabaseConfigured?: boolean;
}) {
  const formRef = useRef<HTMLFormElement>(null);
  const passwordRef = useRef<HTMLInputElement>(null);
  const confirmRef = useRef<HTMLInputElement>(null);
  const announcerRef = useAccessibleFormValidation(formRef);

  const [password, setPassword] = useState("");
  const [confirmPassword, setConfirmPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [updated, setUpdated] = useState(false);

  async function handleSubmit(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setError(null);

    if (!formRef.current?.checkValidity()) {
      formRef.current?.querySelector<HTMLElement>(":invalid")?.focus();
      return;
    }

    if (password.length < 8) {
      setError("Password must be at least 8 characters long.");
      passwordRef.current?.focus();
      return;
    }

    if (password !== confirmPassword) {
      setError("Passwords do not match.");
      confirmRef.current?.focus();
      return;
    }

    const supabase = createSupabaseBrowserClient();
    if (!supabase) {
      setError(
        "Supabase is not configured yet. Add NEXT_PUBLIC_SUPABASE_URL and NEXT_PUBLIC_SUPABASE_ANON_KEY to .env.local."
      );
      return;
    }

    setSubmitting(true);
    try {
      const { error: updateError } = await supabase.auth.updateUser({
        password,
      });
      if (updateError) {
        setError(
          `${updateError.message} Request a fresh password reset link if your recovery session expired.`
        );
        return;
      }
      setUpdated(true);
    } catch {
      setError("Unable to update your password right now. Please try again.");
    } finally {
      setSubmitting(false);
    }
  }

  return (
    <AuthShell
      title="Choose a new password"
      subtitle="Enter a strong password with at least 8 characters."
    >
      {updated ? (
        <div role="status" className="space-y-4 rounded-xl border border-success/40 bg-success-soft p-5">
          <div className="flex items-start gap-3">
            <CheckCircle2 className="mt-0.5 h-5 w-5 shrink-0 text-success" aria-hidden="true" />
            <div className="space-y-1 text-sm">
              <p className="font-semibold text-ink">Password updated</p>
              <p className="text-ink-secondary">
                Your account password has been updated cleanly.
              </p>
            </div>
          </div>
          <div className="flex flex-wrap gap-2.5">
            <Link
              href="/dashboard"
              className="inline-flex min-h-10 items-center justify-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
            >
              Continue to Dashboard
            </Link>
            <Link
              href="/auth/signin"
              className="inline-flex min-h-10 items-center justify-center rounded-lg border border-line bg-surface px-4 text-sm font-semibold text-ink hover:bg-elevated"
            >
              Sign in
            </Link>
          </div>
        </div>
      ) : (
        <form
          ref={formRef}
          onSubmit={handleSubmit}
          method="post"
          className="space-y-5"
          aria-label="Set new password form"
        >
          <FormLiveAnnouncer announcerRef={announcerRef} />

          {!supabaseConfigured ? (
            <div
              role="status"
              className="rounded-lg border border-warning/40 bg-warning-soft p-3 text-sm text-ink"
            >
              Supabase credentials are not configured in <code>.env.local</code> yet.
            </div>
          ) : null}

          {error ? (
            <div
              role="alert"
              className="space-y-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-sm text-danger"
            >
              <div className="flex items-start gap-2">
                <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
                <span>{error}</span>
              </div>
              <Link
                href="/auth/forgot-password"
                className="inline-block text-xs font-semibold text-ink underline"
              >
                Request a new reset link
              </Link>
            </div>
          ) : null}

          <div className="dsa-field flex flex-col gap-1.5">
            <label htmlFor="reset-new-password" className="text-sm font-semibold text-ink">
              New password <span aria-hidden="true">*</span>
            </label>
            <span id="reset-new-password-hint" className="text-xs text-ink-muted">
              At least 8 characters.
            </span>
            <div className="relative flex items-center">
              <input
                ref={passwordRef}
                id="reset-new-password"
                name="password"
                type={showPassword ? "text" : "password"}
                required
                minLength={8}
                autoComplete="new-password"
                enterKeyHint="next"
                aria-describedby="reset-new-password-hint"
                data-error="reset-new-password-error"
                value={password}
                onChange={(e) => setPassword(e.target.value)}
                className="dsa-input w-full pe-12"
              />
              <button
                type="button"
                aria-pressed={showPassword}
                aria-label={showPassword ? "Hide password" : "Show password"}
                aria-describedby="reset-pwd-toggle-warn"
                onClick={() => setShowPassword((prev) => !prev)}
                className="absolute end-1.5 inline-flex h-9 w-9 items-center justify-center rounded-md text-ink-muted hover:bg-elevated hover:text-ink cursor-pointer"
              >
                {showPassword ? (
                  <EyeOff className="h-4 w-4" aria-hidden="true" />
                ) : (
                  <Eye className="h-4 w-4" aria-hidden="true" />
                )}
              </button>
            </div>
            <span id="reset-pwd-toggle-warn" className="visually-hidden">
              Warning: showing password displays it on the screen.
            </span>
            <div id="reset-new-password-error" className="dsa-error-msg">
              <span role="img" aria-label="Error">
                !
              </span>{" "}
              <span>Password must be at least 8 characters long.</span>
            </div>
          </div>

          <div className="dsa-field flex flex-col gap-1.5">
            <label htmlFor="reset-confirm-password" className="text-sm font-semibold text-ink">
              Confirm new password <span aria-hidden="true">*</span>
            </label>
            <input
              ref={confirmRef}
              id="reset-confirm-password"
              name="confirmPassword"
              type={showPassword ? "text" : "password"}
              required
              minLength={8}
              autoComplete="new-password"
              enterKeyHint="done"
              data-error="reset-confirm-password-error"
              value={confirmPassword}
              onChange={(e) => setConfirmPassword(e.target.value)}
              className="dsa-input w-full"
            />
            <div id="reset-confirm-password-error" className="dsa-error-msg">
              <span role="img" aria-label="Error">
                !
              </span>{" "}
              <span>Re-enter your new password to confirm.</span>
            </div>
          </div>

          <button
            type="submit"
            disabled={submitting}
            className="flex min-h-12 w-full items-center justify-center rounded-lg bg-brand px-4 text-sm font-semibold text-brand-ink hover:bg-brand-hover disabled:opacity-60 cursor-pointer"
          >
            {submitting ? "Updating password..." : "Update password"}
          </button>

          <p className="text-center text-sm text-ink-muted">
            <Link href="/auth/signin" className="font-semibold text-brand hover:underline">
              Back to Sign in
            </Link>
          </p>
        </form>
      )}
    </AuthShell>
  );
}

function AuthShell({
  title,
  subtitle,
  children,
}: {
  title: string;
  subtitle: string;
  children: React.ReactNode;
}) {
  return (
    <div className="flex min-h-screen flex-1 flex-col bg-canvas">
      <header className="flex h-16 items-center justify-between border-b border-line bg-surface px-4 sm:px-8">
        <Link href="/" className="flex items-center gap-2.5 text-ink font-bold text-lg">
          <span className="flex h-9 w-9 items-center justify-center rounded-lg bg-brand text-brand-ink">
            <Compass className="h-5 w-5" aria-hidden="true" />
          </span>
          <span>DSA Path</span>
        </Link>
        <div className="flex items-center gap-3">
          <Link
            href="/roadmap"
            className="text-sm font-medium text-ink-secondary hover:text-ink"
          >
            Browse Roadmap
          </Link>
          <ThemeToggle />
        </div>
      </header>

      <main
        id="main-content"
        tabIndex={-1}
        className="flex flex-1 items-center justify-center px-4 py-12"
      >
        <div className="w-full max-w-md rounded-2xl border border-line bg-surface p-6 shadow-sm sm:p-8">
          <div className="mb-6 space-y-1.5">
            <h1 className="text-2xl font-bold tracking-tight text-ink">{title}</h1>
            <p className="text-sm text-ink-muted">{subtitle}</p>
          </div>
          {children}
        </div>
      </main>
    </div>
  );
}
