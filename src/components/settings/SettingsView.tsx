"use client";

import Link from "next/link";
import { useRouter } from "next/navigation";
import { useRef, useState, useSyncExternalStore } from "react";
import {
  AlertCircle,
  CheckCircle2,
  Compass,
  Eye,
  EyeOff,
  Monitor,
  Moon,
  Save,
  Sun,
  Trash2,
} from "lucide-react";
import {
  FormLiveAnnouncer,
  useAccessibleFormValidation,
} from "@/components/ui/FormErrorAnnouncer";
import { ModalDialog } from "@/components/ui/ModalDialog";
import { profileUpdateSchema } from "@/lib/domain/validators";
import { createSupabaseBrowserClient } from "@/lib/supabase/client";
import { applyThemePreference } from "@/lib/theme";
import type {
  ExperienceLevel,
  ProfileRow,
  ProgrammingLanguage,
  ThemePreference,
} from "@/types/database";

export function SettingsView({
  userEmail,
  userCreatedAt,
  profile,
}: {
  userEmail: string | null;
  userCreatedAt?: string;
  profile: ProfileRow;
}) {
  const router = useRouter();
  const profileFormRef = useRef<HTMLFormElement>(null);
  const passwordFormRef = useRef<HTMLFormElement>(null);
  const profileAnnouncer = useAccessibleFormValidation(profileFormRef);
  const pwdAnnouncer = useAccessibleFormValidation(passwordFormRef);

  const [fullName, setFullName] = useState(profile.full_name);
  const [username, setUsername] = useState(profile.username ?? "");
  const [experienceLevel, setExperienceLevel] = useState<ExperienceLevel>(
    profile.experience_level
  );
  const [preferredLanguage, setPreferredLanguage] = useState<ProgrammingLanguage>(
    profile.preferred_language
  );
  const [dailyGoalMinutes, setDailyGoalMinutes] = useState(
    String(profile.daily_goal_minutes)
  );
  const [weeklyQuestionTarget, setWeeklyQuestionTarget] = useState(
    String(profile.weekly_question_target)
  );
  const [themePreference, setThemePreference] = useState<ThemePreference>(
    profile.theme_preference
  );

  const systemScheme = useSyncExternalStore(
    (onStoreChange) => {
      const mq = window.matchMedia("(prefers-color-scheme: dark)");
      mq.addEventListener("change", onStoreChange);
      return () => mq.removeEventListener("change", onStoreChange);
    },
    () =>
      window.matchMedia("(prefers-color-scheme: dark)").matches
        ? "dark"
        : "light",
    () => "light"
  );

  const [savingProfile, setSavingProfile] = useState(false);
  const [profileMsg, setProfileMsg] = useState<string | null>(null);
  const [profileErr, setProfileErr] = useState<string | null>(null);

  // Password form state
  const [newPassword, setNewPassword] = useState("");
  const [showPassword, setShowPassword] = useState(false);
  const [savingPwd, setSavingPwd] = useState(false);
  const [pwdMsg, setPwdMsg] = useState<string | null>(null);
  const [pwdErr, setPwdErr] = useState<string | null>(null);

  // Reset progress dialog state
  const [resetOpen, setResetOpen] = useState(false);
  const [resetConfirmText, setResetConfirmText] = useState("");
  const [resetting, setResetting] = useState(false);
  const [resetErr, setResetErr] = useState<string | null>(null);
  const [resetMsg, setResetMsg] = useState<string | null>(null);

  function handleThemeChange(next: ThemePreference) {
    setThemePreference(next);
    applyThemePreference(next);
  }

  async function handleSaveProfile(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setProfileMsg(null);
    setProfileErr(null);

    if (!profileFormRef.current?.checkValidity()) {
      profileFormRef.current?.querySelector<HTMLElement>(":invalid")?.focus();
      return;
    }

    const parsed = profileUpdateSchema.safeParse({
      fullName,
      username: username.trim() === "" ? null : username.trim(),
      experienceLevel,
      preferredLanguage,
      dailyGoalMinutes,
      weeklyQuestionTarget,
      themePreference,
    });

    if (!parsed.success) {
      setProfileErr(parsed.error.issues[0]?.message ?? "Please check your profile inputs.");
      return;
    }

    setSavingProfile(true);
    try {
      const res = await fetch("/api/profile", {
        method: "PATCH",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify(parsed.data),
      });
      const data = await res.json();
      if (!res.ok) {
        setProfileErr(data?.error ?? "Unable to save profile.");
        return;
      }

      applyThemePreference(parsed.data.themePreference);
      setProfileMsg("Profile and study preferences saved.");
      router.refresh();
    } catch {
      setProfileErr("Network error while updating profile.");
    } finally {
      setSavingProfile(false);
    }
  }

  async function handleUpdatePassword(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setPwdMsg(null);
    setPwdErr(null);

    if (!passwordFormRef.current?.checkValidity()) {
      passwordFormRef.current?.querySelector<HTMLElement>(":invalid")?.focus();
      return;
    }

    const supabase = createSupabaseBrowserClient();
    if (!supabase) {
      setPwdErr("Supabase client is not configured.");
      return;
    }

    setSavingPwd(true);
    try {
      const { error } = await supabase.auth.updateUser({ password: newPassword });
      if (error) {
        setPwdErr(error.message);
        return;
      }
      setNewPassword("");
      setPwdMsg("Password updated successfully.");
    } catch {
      setPwdErr("Unable to update password right now.");
    } finally {
      setSavingPwd(false);
    }
  }

  async function handleResetProgress(e: React.FormEvent<HTMLFormElement>) {
    e.preventDefault();
    setResetErr(null);

    if (resetConfirmText.trim() !== "RESET") {
      setResetErr("Type RESET exactly to confirm.");
      return;
    }

    setResetting(true);
    try {
      const res = await fetch("/api/progress/reset", {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ confirmation: "RESET" }),
      });
      const data = await res.json();
      if (!res.ok) {
        setResetErr(data?.error ?? "Unable to reset progress.");
        return;
      }
      setResetOpen(false);
      setResetConfirmText("");
      setResetMsg("All concept mastery, question logs, and streaks have been reset.");
      router.refresh();
    } catch {
      setResetErr("Network error while resetting progress.");
    } finally {
      setResetting(false);
    }
  }

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold tracking-tight text-ink sm:text-3xl">
          Profile & Settings
        </h1>
        <p className="mt-1 text-sm text-ink-muted">
          Personalize your learning targets, default code template language,
          color theme, and account security.
        </p>
      </div>

      {/* Account Overview */}
      <section
        aria-labelledby="account-info-heading"
        className="rounded-2xl border border-line bg-surface p-6"
      >
        <div className="flex flex-wrap items-center justify-between gap-3">
          <h2 id="account-info-heading" className="text-base font-bold text-ink">
            Account Details
          </h2>
          <Link
            href="/onboarding"
            className="inline-flex min-h-9 items-center gap-1.5 rounded-lg border border-line bg-elevated px-3 text-xs font-semibold text-ink transition-colors hover:border-brand hover:text-brand"
          >
            <Compass className="h-3.5 w-3.5" aria-hidden="true" />
            <span>Personalize via Onboarding</span>
          </Link>
        </div>
        <dl className="mt-3 grid gap-4 text-sm sm:grid-cols-2 lg:grid-cols-4">
          <div>
            <dt className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
              Email Address
            </dt>
            <dd className="mt-1 font-medium text-ink">{userEmail ?? "Unknown"}</dd>
          </div>
          <div>
            <dt className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
              Account Role
            </dt>
            <dd className="mt-1 font-medium capitalize text-ink">
              {profile.role === "admin" ? "Administrator" : "Learner"}
            </dd>
          </div>
          <div>
            <dt className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
              Onboarding
            </dt>
            <dd className="mt-1 font-medium text-ink">
              {profile.onboarding_completed ? "Completed" : "Not completed"}
            </dd>
          </div>
          <div>
            <dt className="text-xs font-semibold uppercase tracking-wider text-ink-muted">
              Member Since
            </dt>
            <dd className="mt-1 font-mono text-ink">
              {userCreatedAt
                ? new Date(userCreatedAt).toLocaleDateString("en-US", {
                    year: "numeric",
                    month: "short",
                    day: "numeric",
                  })
                : new Date(profile.created_at).toLocaleDateString("en-US", {
                    year: "numeric",
                    month: "short",
                    day: "numeric",
                  })}
            </dd>
          </div>
        </dl>
      </section>

      {/* Profile & Preferences Form */}
      <section
        aria-labelledby="preferences-heading"
        className="rounded-2xl border border-line bg-surface p-6"
      >
        <h2 id="preferences-heading" className="text-lg font-bold text-ink">
          Learning Preferences & Appearance
        </h2>

        <form
          ref={profileFormRef}
          onSubmit={handleSaveProfile}
          className="mt-5 space-y-6"
        >
          <FormLiveAnnouncer announcerRef={profileAnnouncer} />

          <div role="status" aria-live="polite">
            {profileMsg ? (
              <div className="flex items-center gap-2 rounded-lg border border-success/40 bg-success-soft p-3 text-sm font-semibold text-success">
                <CheckCircle2 className="h-4 w-4 shrink-0" aria-hidden="true" />
                <span>{profileMsg}</span>
              </div>
            ) : null}
          </div>

          {profileErr ? (
            <div
              role="alert"
              className="flex items-start gap-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-sm text-danger"
            >
              <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
              <span>{profileErr}</span>
            </div>
          ) : null}

          <div className="grid gap-4 sm:grid-cols-2">
            <div className="dsa-field flex flex-col gap-1.5">
              <label htmlFor="profile-fullname" className="text-sm font-semibold text-ink">
                Full name <span aria-hidden="true">*</span>
              </label>
              <input
                id="profile-fullname"
                name="fullName"
                type="text"
                required
                maxLength={80}
                autoComplete="name"
                data-error="profile-fullname-err"
                value={fullName}
                onChange={(e) => setFullName(e.target.value)}
                className="dsa-input w-full"
              />
              <div id="profile-fullname-err" className="dsa-error-msg">
                <span role="img" aria-label="Error">!</span>{" "}
                <span>Full name is required.</span>
              </div>
            </div>

            <div className="dsa-field flex flex-col gap-1.5">
              <label htmlFor="profile-username" className="text-sm font-semibold text-ink">
                Username (optional)
              </label>
              <span id="profile-username-hint" className="text-xs text-ink-muted">
                3–30 characters: letters, numbers, - or _
              </span>
              <input
                id="profile-username"
                name="username"
                type="text"
                pattern="[a-zA-Z0-9_-]{3,30}"
                spellCheck={false}
                autoCorrect="off"
                autoCapitalize="none"
                aria-describedby="profile-username-hint"
                data-error="profile-username-err"
                value={username}
                onChange={(e) => setUsername(e.target.value)}
                className="dsa-input w-full"
              />
              <div id="profile-username-err" className="dsa-error-msg">
                <span role="img" aria-label="Error">!</span>{" "}
                <span>Use 3–30 letters, numbers, hyphens, or underscores.</span>
              </div>
            </div>
          </div>

          {/* Experience Level (3 options -> radios) */}
          <fieldset>
            <legend className="mb-2 text-sm font-semibold text-ink">
              Current Experience Level
            </legend>
            <div className="grid gap-2.5 sm:grid-cols-3">
              {(
                [
                  {
                    value: "beginner",
                    label: "Beginner",
                    desc: "New to DSA & LeetCode",
                  },
                  {
                    value: "intermediate",
                    label: "Intermediate",
                    desc: "Know basics, building patterns",
                  },
                  {
                    value: "interview_prep",
                    label: "Interview Prep",
                    desc: "Refining speed & hard problems",
                  },
                ] as const
              ).map((opt) => (
                <label
                  key={opt.value}
                  className={`flex min-h-14 cursor-pointer flex-col rounded-xl border p-3 transition-colors ${
                    experienceLevel === opt.value
                      ? "border-brand bg-brand-soft"
                      : "border-line bg-elevated hover:bg-subtle"
                  }`}
                >
                  <div className="flex items-center gap-2">
                    <input
                      type="radio"
                      name="experience-level"
                      value={opt.value}
                      checked={experienceLevel === opt.value}
                      onChange={() => setExperienceLevel(opt.value)}
                      className="h-4 w-4"
                    />
                    <span className="text-sm font-semibold text-ink">
                      {opt.label}
                    </span>
                  </div>
                  <span className="mt-1 ps-6 text-xs text-ink-muted">
                    {opt.desc}
                  </span>
                </label>
              ))}
            </div>
          </fieldset>

          {/* Preferred Language (4 options -> radios) */}
          <fieldset>
            <legend className="mb-2 text-sm font-semibold text-ink">
              Preferred Code Language
            </legend>
            <div className="grid grid-cols-2 gap-2.5 sm:grid-cols-4">
              {(
                [
                  { value: "java", label: "Java", available: true },
                  { value: "python", label: "Python", available: false },
                  { value: "typescript", label: "TypeScript", available: false },
                  { value: "cpp", label: "C++", available: false },
                ] as const
              ).map((lang) => {
                const isDisabled = !lang.available && preferredLanguage !== lang.value;
                return (
                  <label
                    key={lang.value}
                    className={`flex min-h-11 items-center gap-2 rounded-xl border px-3.5 py-2 text-sm font-semibold transition-colors ${
                      isDisabled
                        ? "cursor-not-allowed border-line bg-subtle text-ink-muted opacity-70"
                        : preferredLanguage === lang.value
                          ? "cursor-pointer border-brand bg-brand-soft text-brand"
                          : "cursor-pointer border-line bg-elevated text-ink-secondary hover:bg-subtle"
                    }`}
                  >
                    <input
                      type="radio"
                      name="preferred-language"
                      value={lang.value}
                      checked={preferredLanguage === lang.value}
                      disabled={isDisabled}
                      onChange={() => setPreferredLanguage(lang.value)}
                      className="h-4 w-4 disabled:cursor-not-allowed"
                    />
                    <span className="flex flex-col leading-tight">
                      <span>{lang.label}</span>
                      {!lang.available ? (
                        <span className="text-[11px] font-medium text-ink-muted">
                          No examples yet
                        </span>
                      ) : null}
                    </span>
                  </label>
                );
              })}
            </div>
          </fieldset>

          {/* Study Goals */}
          <div className="grid gap-4 sm:grid-cols-2">
            <div className="dsa-field flex flex-col gap-1.5">
              <label htmlFor="daily-goal" className="text-sm font-semibold text-ink">
                Daily study goal (minutes)
              </label>
              <span id="daily-goal-hint" className="text-xs text-ink-muted">
                Between 10 and 480 minutes per day
              </span>
              <input
                id="daily-goal"
                name="dailyGoalMinutes"
                type="text"
                inputMode="numeric"
                required
                pattern="\d+"
                aria-describedby="daily-goal-hint"
                data-error="daily-goal-err"
                value={dailyGoalMinutes}
                onChange={(e) => setDailyGoalMinutes(e.target.value)}
                className="dsa-input w-full"
              />
              <div id="daily-goal-err" className="dsa-error-msg">
                <span role="img" aria-label="Error">!</span>{" "}
                <span>Enter a whole number between 10 and 480.</span>
              </div>
            </div>

            <div className="dsa-field flex flex-col gap-1.5">
              <label htmlFor="weekly-target" className="text-sm font-semibold text-ink">
                Weekly question target
              </label>
              <span id="weekly-target-hint" className="text-xs text-ink-muted">
                Between 1 and 50 solved problems per week
              </span>
              <input
                id="weekly-target"
                name="weeklyQuestionTarget"
                type="text"
                inputMode="numeric"
                required
                pattern="\d+"
                aria-describedby="weekly-target-hint"
                data-error="weekly-target-err"
                value={weeklyQuestionTarget}
                onChange={(e) => setWeeklyQuestionTarget(e.target.value)}
                className="dsa-input w-full"
              />
              <div id="weekly-target-err" className="dsa-error-msg">
                <span role="img" aria-label="Error">!</span>{" "}
                <span>Enter a whole number between 1 and 50.</span>
              </div>
            </div>
          </div>

          {/* Explicit 3-State Theme Selector */}
          <fieldset>
            <legend className="mb-2 text-sm font-semibold text-ink">
              Color Theme Preference
            </legend>
            <div className="grid gap-2.5 sm:grid-cols-3">
              {(
                [
                  {
                    value: "system",
                    label: `System (Currently ${systemScheme})`,
                    icon: Monitor,
                  },
                  { value: "light", label: "Light", icon: Sun },
                  { value: "dark", label: "Dark", icon: Moon },
                ] as const
              ).map((opt) => {
                const Icon = opt.icon;
                return (
                  <label
                    key={opt.value}
                    className={`flex min-h-12 cursor-pointer items-center gap-2.5 rounded-xl border px-3.5 py-2 text-sm font-semibold transition-colors ${
                      themePreference === opt.value
                        ? "border-brand bg-brand-soft text-brand"
                        : "border-line bg-elevated text-ink-secondary hover:bg-subtle"
                    }`}
                  >
                    <input
                      type="radio"
                      name="theme-preference"
                      value={opt.value}
                      checked={themePreference === opt.value}
                      onChange={() => handleThemeChange(opt.value)}
                      className="h-4 w-4"
                    />
                    <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                    <span>{opt.label}</span>
                  </label>
                );
              })}
            </div>
          </fieldset>

          <div className="flex justify-end border-t border-line pt-4">
            <button
              type="submit"
              disabled={savingProfile}
              className="inline-flex min-h-11 items-center gap-2 rounded-lg bg-brand px-5 text-sm font-semibold text-brand-ink hover:bg-brand-hover disabled:opacity-60 cursor-pointer"
            >
              <Save className="h-4 w-4" aria-hidden="true" />
              <span>{savingProfile ? "Saving..." : "Save Preferences"}</span>
            </button>
          </div>
        </form>
      </section>

      {/* Update Password */}
      <section
        aria-labelledby="security-heading"
        className="rounded-2xl border border-line bg-surface p-6"
      >
        <h2 id="security-heading" className="text-lg font-bold text-ink">
          Security & Password
        </h2>
        <form
          ref={passwordFormRef}
          onSubmit={handleUpdatePassword}
          className="mt-4 max-w-md space-y-4"
        >
          <FormLiveAnnouncer announcerRef={pwdAnnouncer} />

          <div role="status" aria-live="polite">
            {pwdMsg ? (
              <p className="rounded-lg border border-success/40 bg-success-soft p-3 text-sm font-semibold text-success">
                {pwdMsg}
              </p>
            ) : null}
          </div>

          {pwdErr ? (
            <div
              role="alert"
              className="flex items-start gap-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-sm text-danger"
            >
              <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
              <span>{pwdErr}</span>
            </div>
          ) : null}

          <div className="dsa-field flex flex-col gap-1.5">
            <label htmlFor="settings-new-pwd" className="text-sm font-semibold text-ink">
              New password
            </label>
            <span id="settings-pwd-hint" className="text-xs text-ink-muted">
              Must be at least 8 characters.
            </span>
            <div className="relative flex items-center">
              <input
                id="settings-new-pwd"
                name="new-password"
                type={showPassword ? "text" : "password"}
                required
                minLength={8}
                autoComplete="new-password"
                aria-describedby="settings-pwd-hint"
                data-error="settings-pwd-err"
                value={newPassword}
                onChange={(e) => setNewPassword(e.target.value)}
                className="dsa-input w-full pe-12"
              />
              <button
                type="button"
                aria-pressed={showPassword}
                aria-label={showPassword ? "Hide password" : "Show password"}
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
            <div id="settings-pwd-err" className="dsa-error-msg">
              <span role="img" aria-label="Error">!</span>{" "}
              <span>Password must be at least 8 characters long.</span>
            </div>
          </div>

          <button
            type="submit"
            disabled={savingPwd}
            className="inline-flex min-h-11 items-center rounded-lg border border-line-strong bg-surface px-4 text-sm font-semibold text-ink hover:bg-elevated disabled:opacity-60 cursor-pointer"
          >
            {savingPwd ? "Updating password..." : "Update Password"}
          </button>
        </form>
      </section>

      {/* Danger Zone: Reset Progress */}
      <section
        aria-labelledby="danger-zone-heading"
        className="rounded-2xl border border-danger/40 bg-surface p-6"
      >
        <h2 id="danger-zone-heading" className="text-lg font-bold text-danger">
          Reset Learning Progress
        </h2>
        <p className="mt-1 text-sm text-ink-secondary">
          Clear all solved problems, concept completion statuses, notes,
          bookmarks, and study streaks to restart your DSA journey from Stage 1.
        </p>

        {resetMsg ? (
          <p
            role="status"
            className="mt-3 rounded-lg border border-success/40 bg-success-soft p-3 text-sm font-semibold text-success"
          >
            {resetMsg}
          </p>
        ) : null}

        <button
          type="button"
          onClick={() => {
            setResetErr(null);
            setResetConfirmText("");
            setResetOpen(true);
          }}
          className="mt-4 inline-flex min-h-11 items-center gap-2 rounded-lg border border-danger bg-danger-soft px-4 text-sm font-semibold text-danger hover:opacity-90 cursor-pointer"
        >
          <Trash2 className="h-4 w-4" aria-hidden="true" />
          <span>Reset All Progress</span>
        </button>
      </section>

      <ModalDialog
        open={resetOpen}
        onClose={() => setResetOpen(false)}
        title="Confirm Progress Reset"
        description="This permanently removes your saved concept mastery, question attempts, notes, bookmarks, and streak history."
      >
        <form onSubmit={handleResetProgress} className="space-y-4">
          {resetErr ? (
            <div
              role="alert"
              className="flex items-start gap-2 rounded-lg border border-danger/40 bg-danger-soft p-3 text-sm text-danger"
            >
              <AlertCircle className="mt-0.5 h-4 w-4 shrink-0" aria-hidden="true" />
              <span>{resetErr}</span>
            </div>
          ) : null}

          <div className="flex flex-col gap-1.5">
            <label htmlFor="reset-confirm-input" className="text-sm font-semibold text-ink">
              Type <code className="font-mono">RESET</code> to confirm
            </label>
            <input
              id="reset-confirm-input"
              type="text"
              required
              autoComplete="off"
              value={resetConfirmText}
              onChange={(e) => setResetConfirmText(e.target.value)}
              className="dsa-input w-full"
            />
          </div>

          <div className="flex flex-wrap justify-end gap-3 pt-2">
            <button
              type="button"
              autoFocus
              onClick={() => setResetOpen(false)}
              className="min-h-11 rounded-lg border border-line bg-surface px-4 text-sm font-semibold text-ink hover:bg-elevated cursor-pointer"
            >
              Cancel
            </button>
            <button
              type="submit"
              disabled={resetting}
              className="min-h-11 rounded-lg bg-danger-soft border border-danger px-4 text-sm font-semibold text-danger hover:opacity-90 disabled:opacity-60 cursor-pointer"
            >
              {resetting ? "Resetting..." : "Yes, Reset My Progress"}
            </button>
          </div>
        </form>
      </ModalDialog>
    </div>
  );
}
