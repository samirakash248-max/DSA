# DSA Path

**DSA Path** is a full-stack learning platform that guides learners systematically through Data Structures and Algorithms—pairing intuition-first concept guides with a sequenced queue of **218 curated LeetCode problems** across **19 structured roadmap topics** and **32 core Java concept lessons**.

## Tech Stack

- **Frontend**: Next.js 16 (App Router), React 19, TypeScript, Tailwind CSS v4
- **Backend**: Next.js Server APIs (`/api/**`)
- **Database**: PostgreSQL via Supabase with Row Level Security (RLS)
- **Authentication**: Supabase Auth (`@supabase/ssr`)
- **Deployment**: Vercel (`vercel.json`) + Supabase

## Main Sections

1. **Dashboard** (`/dashboard`) — Immediate "Continue Learning" next-step hero, 5-step guided study loop, streak & goal tracking, active topic focus, review queue, bookmarks, and recent study feed.
2. **DSA Roadmap** (`/roadmap` & `/roadmap/[slug]`) — 19 clickable topic nodes (`Fundamentals` through `Tries`, `Bit Manipulation`, and `Segment/Fenwick Trees`) with prerequisites, subtopics, estimated study pacing, statuses (`Not Started`, `In Progress`, `Completed`), and personalized next-topic highlighting.
3. **Concepts Library** (`/concepts`, `/concepts/[slug]`) — 32 beginner-friendly Java lessons featuring intuition, step-by-step walkthroughs, visual diagrams, worked examples, `javac -Xlint:all -Werror`-verified Java code examples (other languages without authored examples are disabled until added), common mistakes, LeetCode cues, bookmarks, personal notes, and **Mark as understood** status tracking.
4. **Recommended Questions** (`/questions`) — Filterable, sortable library of **218 real LeetCode problems** (72 Easy / 123 Medium / 23 Hard) prioritized after concepts are understood, with aligned completion checkboxes, bookmarks, revision queue flags, notes, beginner hints, and direct LeetCode external links.
5. **My Progress** (`/progress`) — Difficulty breakdown (Easy/Medium/Hard), 7-day study bar chart, 10-week activity grid, topic-level completion breakdown, bookmarks, and revision queue.
6. **Onboarding & Settings** (`/onboarding`, `/settings`) — Experience-level onboarding wizard (`beginner`, `intermediate`, `interview_prep`), daily goal & language settings, 3-state theme switcher (`System`, `Light`, `Dark`), password update, and progress reset (`RESET` confirmation).
7. **Optional AI DSA Tutor** (`POST /api/tutor`, embedded on Concept lessons and LeetCode Practice dialogs) — Concise, beginner-friendly explanations (`Explain this concept simply`, `Give me a small example`, `Give me a hint`, `Explain my approach`, `Help me understand time complexity`, `Generate a short practice quiz`), progressive 3-level hints by default on LeetCode questions before an explicit opt-in full explanation, per-user rate limits, and 100% full app usability without any AI key configured.

---

## Local Development Setup

### 1. Install Dependencies

```bash
npm install
```

### 2. Configure Environment Variables

Copy `.env.example` to `.env.local` (never commit `.env.local` or real credentials, and **never** expose `SUPABASE_SERVICE_ROLE_KEY` in client/browser environment variables):

```bash
cp .env.example .env.local
```

Review [`.env.example`](.env.example):

```env
# Supabase Connection (Required)
# Project Settings -> API -> Project URL & anon/publishable key
NEXT_PUBLIC_SUPABASE_URL=https://your-project-ref.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-supabase-anon-key

# Public App URL (Used for Auth email confirmation & password reset redirects)
NEXT_PUBLIC_SITE_URL=http://localhost:3000

# Optional Server-Only AI DSA Tutor (never prefix with NEXT_PUBLIC_)
# GEMINI_API_KEY=your-gemini-api-key
# OPENAI_API_KEY=your-openai-api-key
# DSA_TUTOR_PROVIDER=gemini
# DSA_TUTOR_MODEL=gemini-2.5-flash
# DSA_TUTOR_RATE_LIMIT_MAX=15
# DSA_TUTOR_RATE_LIMIT_WINDOW_MINUTES=60
```

> **Note**: When Supabase env variables are empty or still set to placeholders, DSA Path gracefully serves public curriculum previews from static data while disabling authenticated mutations (`401`/`503`). When `GEMINI_API_KEY` and `OPENAI_API_KEY` are omitted, all roadmap navigation, concept reading, built-in progressive hints, LeetCode tracking, bookmarks, notes, and charts continue to work cleanly without errors.

### 3. Database Migrations (Supabase PostgreSQL)

Apply all 13 SQL migrations in exact filename order inside the **Supabase Dashboard → SQL Editor** or via the Supabase CLI:

```bash
npx supabase login
npx supabase link --project-ref <your-project-ref>
npx supabase db push
```

Migration sequence in `supabase/migrations/`:

1. `20261219000001_initial_schema.sql` — Core schema (`profiles`, `roadmap_stages`, `concepts`, `questions`, progress & activity tables, auth signup trigger, initial RLS).
2. `20261219000002_seed_curriculum.sql` — Initial curriculum seed.
3. `20261219000003_expand_19_topics.sql` — Multi-phase roadmap metadata, subtopics, topic progress table.
4. `20261219000004_seed_19_topics.sql` — Full 19-topic roadmap expansion.
5. `20261219000005_upgrade_concepts_lessons.sql` — Rich lesson fields (`overview`, `why_useful`, `worked_example`, `when_to_use`, `diagram_type`).
6. `20261219000006_seed_concepts_lessons.sql` — Initial 26 concept lessons seed.
7. `20261219000007_upgrade_questions_library.sql` — Question recommendation metadata (`additional_patterns`, `is_foundational`, `why_recommended`).
8. `20261219000008_seed_questions_166.sql` — All 166 curated unique LeetCode problems.
9. `20261219000009_auth_rls_bookmarks_notes_onboarding.sql` — `profiles.role` escalation protection trigger, `onboarding_completed`, `public.is_admin()`, `question_concepts` join table, `user_bookmarks`, `user_notes`, and strict RLS policies (`authenticated`-only curriculum reads, admin-only curriculum writes, and `(select auth.uid()) = user_id` owner isolation on all private tables).
10. `20261219000010_switch_curriculum_to_java.sql` — Switches `profiles.preferred_language` default to `'java'` and updates all 26 concept lessons plus affected question hints to Java idioms and compile-verified Java code templates.
11. `20261219000011_security_hardening.sql` — Blocks `profiles.role` escalation on both `INSERT` and `UPDATE`, enforces `role = 'learner'` in the `profiles` insert RLS policy, pins `search_path = public` on trigger functions, and revokes `anon`/`public` execute access on `public.is_admin()`.
12. `20261220000012_atomic_saves_and_expanded_curriculum.sql` — Adds `SECURITY INVOKER` transactional RPCs (`public.save_concept_progress`, `public.save_question_progress`), splits/adds 6 focused Java lessons (26 → 32, preserving all existing slugs and progress), updates question-to-concept primary links, and adds 5 Hard Trees/DP problems (`#124`, `#297`, `#115`, `#188`, `#312`; 166 → 171).
13. `20270101000013_expand_questions_218.sql` — Adds 47 verified LeetCode problems (6 Easy, 35 Medium, 6 Hard; 171 → 218), balancing all 32 concept lessons including a Medium foundational Fenwick Tree starter (`#1395`), Segment Trees (`#729`, `#699`), MST (`#1579`, `#1489`), and advanced shortest paths (`#1462`, `#1976`).

### 4. Seed Data Instructions

- Running migrations `01`–`13` automatically populates all 19 topics, 32 Java concept lessons, 218 LeetCode questions, and `question_concepts` mappings.
- If you ever reset or inspect the database standalone, you can execute the idempotent full snapshot [`supabase/seed.sql`](supabase/seed.sql) via the **Supabase SQL Editor** or CLI (`psql "$DATABASE_URL" -f supabase/seed.sql` or `npx supabase db reset` on a local Postgres instance).

### 5. Authentication Redirect Configuration (Supabase Dashboard)

In **Supabase Dashboard → Authentication → URL Configuration**:

1. **Site URL**:
   - Local development: `http://localhost:3000`
   - Production: `https://<your-production-domain>`
2. **Redirect URLs** (add all applicable origins):
   - `http://localhost:3000/auth/callback`
   - `https://<your-production-domain>/auth/callback`
   - `https://*-<your-vercel-scope>.vercel.app/auth/callback` (if using Vercel Preview deployments)
3. Ensure **Email** provider confirmation and password recovery emails remain enabled so sign-up links route via `/auth/callback?next=/onboarding` and password resets route via `/auth/callback?next=/auth/reset-password`.

### 6. Run Locally & Execute Checks

```bash
npm run dev        # Start Next.js development server
npm run typecheck  # TypeScript check (tsc --noEmit)
npm run lint       # ESLint check
npm run test       # Run Vitest unit, curriculum, API, and UI tests
npm run build      # Create production bundle
npm run start      # Serve production build locally
```

---

## Deploying to Vercel & Supabase

1. Push this repository to GitHub/GitLab/Bitbucket and import it into **Vercel**.
2. Vercel detects [`vercel.json`](vercel.json) (`framework: "nextjs"`, `npm ci`, `npm run build`, security response headers) and [`next.config.ts`](next.config.ts).
3. Under Vercel **Project Settings → Environment Variables**, configure for Production (and Preview as needed):
   - `NEXT_PUBLIC_SUPABASE_URL`
   - `NEXT_PUBLIC_SUPABASE_ANON_KEY`
   - `NEXT_PUBLIC_SITE_URL` (`https://<your-production-domain>`)
   - Optional server-only AI Tutor keys: `GEMINI_API_KEY` or `OPENAI_API_KEY`, plus optional `DSA_TUTOR_PROVIDER`, `DSA_TUTOR_MODEL`, `DSA_TUTOR_RATE_LIMIT_MAX`, and `DSA_TUTOR_RATE_LIMIT_WINDOW_MINUTES`.
4. Apply all migrations in `supabase/migrations/` (`01`–`13`) against your production Supabase project.
5. Configure Supabase **Authentication → URL Configuration** (`Site URL` + `Redirect URLs` pointing to `https://<your-production-domain>/auth/callback`).
6. Deploy from Vercel and smoke-test `/api/health`, `/auth/signup`, email verification, `/onboarding`, progress saving across refresh/re-login, and `/auth/reset-password`.

### Security Controls & Production Notes
- **HTTP Headers & CSP (`next.config.ts`, `vercel.json`)**: `poweredByHeader: false`, `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`, `Cross-Origin-Opener-Policy: same-origin-allow-popups`, `Cross-Origin-Resource-Policy: same-origin`, `Strict-Transport-Security` (Vercel HTTPS), and `Content-Security-Policy` restricting `connect-src` to `'self'` + Supabase origins, `object-src 'none'`, `base-uri 'self'`, `form-action 'self'`, and `frame-ancestors 'none'`. (`script-src 'unsafe-inline'` is retained for Next.js 16 static/PPR hydration scripts and the synchronous theme-init script; switch to per-request nonces + Trusted Types if you opt out of static prerendering.)
- **Auth, CSRF & Redirect Protection**: Strict server-side `getUser()` validation, `Clear-Site-Data: "cookies", "storage", "cache"` on `POST /api/auth/signout`, Fetch Metadata (`Sec-Fetch-Site: cross-site`) + `Origin` verification on mutating `/api/*` requests (`src/lib/supabase/proxy.ts`), open-redirect sanitization (`src/lib/security/redirects.ts`), and `500`/`DATABASE_ERROR` redaction (`src/lib/api/responses.ts`, `/api/health`).
- **AI Tutor Rate Limiting & Production Guard**: `POST /api/tutor` refuses unauthenticated production requests when Supabase auth is unconfigured, validates `OPENAI_BASE_URL` HTTPS-only in production, and enforces per-user quotas. Note that the built-in rate limiter (`src/lib/ai/rate-limiter.ts`) is in-memory per process/instance—for strict global limits across serverless regions on Vercel, back it with Redis/Upstash KV or a Supabase table/RPC.
- **Database RLS & Role Escalation Defense**: All private tables enforce owner-only `(select auth.uid()) = user_id`, curriculum edits require `public.is_admin()`, `public.is_admin()` execute access is revoked from `public`/`anon`, trigger functions pin `search_path = public`, and `trg_profiles_prevent_role_escalation` blocks non-`service_role` role changes on both `INSERT` and `UPDATE`.

---

## Summary of Tested Features & Known Limitations

### Verified Automatically & Locally
- **TypeScript, ESLint & Next.js Build**: `npm run typecheck` (`0` errors), `npm run lint` (`0` errors / `0` warnings), and `npm run build` (`28/28` routes compiled).
- **Curriculum, Lesson & Link Integrity (`src/test/curriculum.test.ts` + `javac` validation)**:
  - Verified all 19 sequential roadmap topics (`1..19`) and valid prerequisite DAG ordering.
  - Verified all 32 Java concept lessons contain complete educational content (zero placeholder text) and compile cleanly under `javac -Xlint:all -Werror`.
  - Verified all 218 LeetCode problems (72 Easy / 123 Medium / 23 Hard) have unique numbers, unique canonical `https://leetcode.com/problems/<slug>/` links, no duplicates, foundational starters on all 32/32 concept lessons, and 100% parity with `supabase/seed.sql`.
- **Save Reliability, Atomic RPCs & Retry (`src/test/save-reliability.test.tsx`)**:
  - Verified `updateConceptProgress` and `updateQuestionProgress` invoke the migration `012` RPCs (`save_concept_progress`, `save_question_progress`) with exact parameters (including `p_has_confidence` / `p_has_solution_language`), map SQL errors (`28000` → `401`, `P0002`/`22P02` → `404`, others → `500`), prevent streak-sync failures from asking users to retry an already-committed save, and verified UI error alerts + `Retry` / `Retry Save` buttons (including non-JSON `500`/`502` responses) preserve unsaved drafts and succeed on retry.
- **12-Step User Journey & Multi-User Isolation (`src/test/user-journey-and-isolation.test.ts`)**:
  - Verified onboarding personalization, dashboard/roadmap recommendations, concept completion + notes + bookmarks, question completion + activity logs + streaks, persistence across logout/login, `401` rejection when signed out, role escalation prevention, and isolation between User A and User B against real Next.js API route handlers with an in-memory RLS-equivalent Supabase test harness.
- **Interactive UI & Accessibility**:
  - Verified responsive light/dark themes, collapsible desktop sidebar and mobile/tablet slide-over drawer, auth form labels/password toggles/validation, interactive onboarding preview, roadmap/concept/question filters and sort controls, practice modals, disabled unauthored language options (`Python`, `TypeScript`, `C++`), inline unauthenticated notices, and zero mobile `390px` horizontal overflow in headless browser checks and React Testing Library component tests.

### Remaining Limitations & Hosted Environment Checks Needed Post-Deploy
- **Live Hosted Supabase Roundtrips**: Live Supabase project credentials (`.env.local`) and hosted PostgreSQL/SMTP services are not configured in this local workspace. End-to-end verification against a live Supabase instance—specifically real email delivery for verification/resends (`auth.signUp` / `auth.resend`), email password recovery (`auth.resetPasswordForEmail`), native PostgreSQL RLS policy evaluation across two real Auth users, and live execution of the migration `012` SQL RPCs (`save_concept_progress`, `save_question_progress`)—must be executed after connecting your live Supabase project and Vercel deployment.
- **LeetCode URL Reachability**: `leetcode.com` URLs are format-validated canonically and spot-checked via search references rather than directly HTTP-probed (due to anti-bot gates).
- **Manual LeetCode Completion Tracking**: As designed, DSA Path intentionally relies on explicit manual completion checkboxes, confidence ratings, and practice notes rather than claiming to scrape or auto-detect submissions from `leetcode.com`.
- **Responsive Table Scroll on Narrow Tablet Viewports (`~860px`)**: Wide desktop table columns on `/questions` switch into horizontal container scrolling (`tabIndex="0"`) at intermediate widths before stacking into cards below `640px`.
