import { fireEvent, render, screen, waitFor } from "@testing-library/react";
import { describe, expect, it, vi } from "vitest";
import { ConceptDetailView } from "@/components/concepts/ConceptDetailView";
import { ConceptsLibraryView } from "@/components/concepts/ConceptsLibraryView";
import { DashboardView } from "@/components/dashboard/DashboardView";
import { ProgressView } from "@/components/progress/ProgressView";
import { QuestionsView } from "@/components/questions/QuestionsView";
import { RoadmapView } from "@/components/roadmap/RoadmapView";
import { ProgressBar } from "@/components/ui/ProgressBar";
import { ThemeToggle } from "@/components/ui/ThemeToggle";
import { SignInForm, SignUpForm, ResetPasswordForm } from "@/components/auth/AuthForms";
import { OnboardingView } from "@/components/onboarding/OnboardingView";
import { AppShell } from "@/components/layout/AppShell";
import { DsaTutorPanel } from "@/components/tutor/DsaTutorPanel";
import { SEED_CONCEPTS, SEED_QUESTIONS, SEED_STAGES } from "@/data/curriculum-data";
import {
  computeDashboardGuidance,
  computeProgressAnalytics,
  computeRecommendedNextAction,
  computeRecommendedNextTopic,
  computeRecommendedQuestions,
  computeRoadmapPersonalization,
  mergeRoadmapData,
} from "@/lib/domain/progress";
import type { RoadmapPayload } from "@/lib/services/dsa-service";

vi.mock("next/navigation", () => ({
  useRouter: () => ({
    push: vi.fn(),
    refresh: vi.fn(),
  }),
  usePathname: () => "/roadmap",
}));

function buildMockRoadmapPayload(): RoadmapPayload {
  const stageIdMap = new Map(SEED_STAGES.map((s) => [s.slug, `st-${s.slug}`]));
  const conceptIdMap = new Map(SEED_CONCEPTS.map((c) => [c.slug, `co-${c.slug}`]));

  const stages = mergeRoadmapData(
    SEED_STAGES.map((s) => ({
      id: stageIdMap.get(s.slug)!,
      slug: s.slug,
      title: s.title,
      subtitle: s.subtitle,
      description: s.description,
      phase: s.phase,
      subtopics: s.subtopics,
      order_index: s.orderIndex,
      estimated_hours: s.estimatedHours,
      difficulty_band: s.difficultyBand,
      prerequisite_stage_id: s.prerequisiteSlugs[0]
        ? stageIdMap.get(s.prerequisiteSlugs[0]) ?? null
        : null,
      prerequisite_slugs: s.prerequisiteSlugs,
      created_at: "2026-01-01T00:00:00Z",
    })),
    SEED_CONCEPTS.map((c) => ({
      id: conceptIdMap.get(c.slug)!,
      stage_id: stageIdMap.get(c.stageSlug)!,
      slug: c.slug,
      title: c.title,
      category: c.category,
      summary: c.summary,
      why_useful: c.whyUseful,
      intuition: c.intuition,
      overview: c.overview,
      walkthrough_steps: c.walkthroughSteps,
      worked_example: c.workedExample,
      key_takeaways: c.keyTakeaways,
      common_pitfalls: c.commonPitfalls,
      when_to_use: c.whenToUse,
      diagram_type: c.diagramType,
      code_snippets: c.codeSnippets,
      time_complexity: c.timeComplexity,
      space_complexity: c.spaceComplexity,
      order_index: c.orderIndex,
      read_time_minutes: c.readTimeMinutes,
      created_at: "2026-01-01T00:00:00Z",
    })),
    SEED_QUESTIONS.map((q) => ({
      id: `q-${q.slug}`,
      stage_id: stageIdMap.get(q.stageSlug)!,
      concept_id: conceptIdMap.get(q.conceptSlug) ?? null,
      slug: q.slug,
      leetcode_number: q.leetcodeNumber,
      title: q.title,
      difficulty: q.difficulty,
      leetcode_url: q.leetcodeUrl,
      pattern_name: q.patternName,
      order_index: q.orderIndex,
      estimated_minutes: q.estimatedMinutes,
      why_recommended: q.whyRecommended,
      beginner_hint: q.beginnerHint,
      expected_time_complexity: q.expectedTimeComplexity,
      expected_space_complexity: q.expectedSpaceComplexity,
      tags: q.tags,
      additional_patterns: q.additionalPatterns,
      is_foundational: q.isFoundational,
      created_at: "2026-01-01T00:00:00Z",
    })),
    [],
    [],
    []
  );

  const analytics = computeProgressAnalytics(stages, [], null, "2026-12-19");
  const personalization = computeRoadmapPersonalization(stages, null);
  return {
    configured: true,
    authenticated: true,
    user: { id: "u1", email: "learner@example.com" },
    profile: null,
    stages,
    personalization,
    recommendedNextTopic: computeRecommendedNextTopic(stages, null),
    recommendedNext: computeRecommendedNextAction(stages, "2026-12-19", null),
    recommendedQuestions: computeRecommendedQuestions(stages, "2026-12-19", null),
    dashboardGuidance: computeDashboardGuidance(stages, analytics, "2026-12-19", null),
    analytics,
  };
}

describe("DSA Path UI components", () => {
  it("renders ProgressBar with accessible progressbar semantics", () => {
    render(<ProgressBar label="Topic 1" value={3} max={6} showFraction />);
    const bar = screen.getByRole("progressbar", { name: "Topic 1" });
    expect(bar).toHaveAttribute("aria-valuenow", "3");
    expect(bar).toHaveAttribute("aria-valuemax", "6");
    expect(screen.getByText("3/6 (50%)")).toBeInTheDocument();
  });

  it("toggles color-scheme meta tag cleanly on ThemeToggle click", () => {
    document.head.innerHTML = '<meta name="color-scheme" content="light dark" />';
    localStorage.clear();
    render(<ThemeToggle />);
    const btn = screen.getByRole("button");
    fireEvent.click(btn);
    const meta = document.querySelector<HTMLMetaElement>('meta[name="color-scheme"]');
    expect(meta?.content).toBe("dark");
    expect(localStorage.getItem("color-scheme")).toBe("dark");
  });

  it("renders RoadmapView with all 19 clickable topic nodes, recommended next highlight, and subtopic search", () => {
    const payload = buildMockRoadmapPayload();
    render(<RoadmapView data={payload} />);

    expect(screen.getByText(/Beginner Step-by-Step Foundation Track/i)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Update Onboarding/i })).toHaveAttribute(
      "href",
      "/onboarding"
    );
    expect(screen.getByText(/Recommended Next Topic · #1/i)).toBeInTheDocument();
    expect(screen.getByRole("link", { name: /Open Fundamentals/i })).toHaveAttribute(
      "href",
      "/roadmap/fundamentals"
    );

    // Every topic is directly clickable even if earlier topics are Not Started
    const advancedLink = screen.getByRole("link", { name: /Advanced Topics/i });
    expect(advancedLink).toHaveAttribute("href", "/roadmap/advanced-topics");

    // Search by subtopic
    const search = screen.getByLabelText(/Search roadmap topics or subtopics/i);
    fireEvent.change(search, { target: { value: "Fenwick" } });
    expect(screen.getByRole("link", { name: /Advanced Topics/i })).toBeInTheDocument();
    expect(screen.queryByRole("link", { name: /^Linked Lists$/i })).not.toBeInTheDocument();
  });

  it("filters ConceptsLibraryView by search query and category filter pills", () => {
    const payload = buildMockRoadmapPayload();
    render(<ConceptsLibraryView data={payload} />);
    const searchInput = screen.getByLabelText("Search concepts or problem cues");
    fireEvent.change(searchInput, { target: { value: "Fenwick" } });
    expect(screen.getByText(/Fenwick Trees \(BIT\)/i)).toBeInTheDocument();
    expect(screen.getByText(/Segment Trees for Range Queries/i)).toBeInTheDocument();
    expect(screen.getByText(/Showing 2 of 32 lessons/i)).toBeInTheDocument();

    fireEvent.change(searchInput, { target: { value: "" } });
    const targetCategory = payload.stages[0].concepts[0].category;
    const categoryBtn = screen.getByRole("button", { name: targetCategory });
    fireEvent.click(categoryBtn);
    expect(categoryBtn).toHaveAttribute("aria-pressed", "true");
    const expectedCount = payload.stages
      .flatMap((s) => s.concepts)
      .filter((c) => c.category === targetCategory).length;
    expect(
      screen.getByText(new RegExp(`Showing ${expectedCount} of 32 lessons`, "i"))
    ).toBeInTheDocument();
  });

  it("renders ConceptDetailView lesson sections, Mark as understood, Practice modal, and navigation", () => {
    const payload = buildMockRoadmapPayload();
    const allConcepts = payload.stages.flatMap((s) => s.concepts);
    const concept = allConcepts[1];
    const prevConcept = allConcepts[0];
    const nextConcept = allConcepts[2];
    const relatedQuestions = payload.stages
      .flatMap((s) => s.questions)
      .filter((q) => q.concept_id === concept.id);

    render(
      <ConceptDetailView
        authenticated={false}
        profile={null}
        concept={concept}
        relatedQuestions={relatedQuestions}
        prevConcept={{ slug: prevConcept.slug, title: prevConcept.title }}
        nextConcept={{ slug: nextConcept.slug, title: nextConcept.title }}
      />
    );

    expect(
      screen.getByRole("heading", { name: "What the concept means" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: "Why it is useful" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: "How it works step by step" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: "Small worked example" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: "Code example" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: "Common mistakes" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", {
        name: "How to recognize when to use it in LeetCode",
      })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", {
        name: new RegExp(`Related practice questions \\(${relatedQuestions.length}\\)`),
      })
    ).toBeInTheDocument();

    expect(
      screen.getByRole("button", { name: /Mark as understood/i })
    ).toBeInTheDocument();

    // Unauthenticated click warns cleanly without mutating status badge/button
    fireEvent.click(screen.getByRole("button", { name: /Mark as understood/i }));
    expect(
      screen.getByText(/Sign in to save your concept progress and study notes\./i)
    ).toBeInTheDocument();
    expect(
      screen.getByRole("button", { name: /Mark as understood/i })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("link", {
        name: new RegExp(`Previous lesson: ${prevConcept.title}`),
      })
    ).toHaveAttribute("href", `/concepts/${prevConcept.slug}`);
    expect(
      screen.getByRole("link", {
        name: new RegExp(`Next lesson: ${nextConcept.title}`),
      })
    ).toHaveAttribute("href", `/concepts/${nextConcept.slug}`);

    const practiceBtns = screen.getAllByRole("button", {
      name: /Practice this concept/i,
    });
    fireEvent.click(practiceBtns[0]);
    expect(screen.getByRole("dialog")).toHaveAttribute("open");
    expect(
      screen.getByText(new RegExp(`Practice: ${concept.title}`))
    ).toBeInTheDocument();
  });

  it(
    "supports accessible sorting, 4 filters, Study concept CTA, and manual completion checkboxes in QuestionsView",
    async () => {
    const payload = buildMockRoadmapPayload();
    const fetchMock = vi.fn().mockResolvedValue({
      ok: true,
      json: async () => ({ progress: { status: "solved" } }),
    });
    vi.stubGlobal("fetch", fetchMock);

    try {
      const { rerender } = render(<QuestionsView data={payload} />);

      const sortByTitleBtn = screen.getByRole("button", {
        name: /Problem & Why Recommended/i,
      });
      expect(sortByTitleBtn).toHaveAccessibleName(/\(sortable\)/i);

      fireEvent.click(sortByTitleBtn);
      const th = sortByTitleBtn.closest("th");
      expect(th).toHaveAttribute("aria-sort", "ascending");

      // Filters for difficulty, topic, completion status, and recommended order
      const difficultySelect = screen.getByLabelText("Difficulty");
      fireEvent.change(difficultySelect, { target: { value: "hard" } });
      expect(screen.getAllByText(/Trapping Rain Water/i).length).toBeGreaterThanOrEqual(1);
      expect(screen.getAllByText(/Sliding Window Maximum/i).length).toBeGreaterThanOrEqual(1);

      const topicSelect = screen.getByLabelText("Topic");
      const statusSelect = screen.getByLabelText("Completion status");
      const orderSelect = screen.getByLabelText("Recommended order");
      expect(statusSelect).toBeInTheDocument();

      // Study concept links are shown when concepts are not yet understood
      expect(screen.getAllByRole("link", { name: /Study concept/i }).length).toBeGreaterThan(0);

      // Narrow to Topic 1 (Fundamentals) + Reset difficulty to exercise manual checkbox toggle cleanly
      fireEvent.change(difficultySelect, { target: { value: "all" } });
      fireEvent.change(topicSelect, { target: { value: "fundamentals" } });
      fireEvent.change(orderSelect, { target: { value: "sequence" } });

      const checkbox = screen.getByRole("checkbox", {
        name: /Mark #1929 Concatenation of Array as completed/i,
      });
      expect(checkbox).not.toBeChecked();

      fireEvent.click(checkbox);
      expect(checkbox).toBeChecked();
      await waitFor(() => expect(checkbox).not.toBeDisabled());
      expect(fetchMock).toHaveBeenCalledWith(
        "/api/questions/q-concatenation-of-array/progress",
        expect.objectContaining({
          method: "PATCH",
          body: JSON.stringify({ status: "solved" }),
        })
      );

      fireEvent.click(checkbox);
      expect(checkbox).not.toBeChecked();
      await waitFor(() => expect(checkbox).not.toBeDisabled());
      expect(fetchMock).toHaveBeenLastCalledWith(
        "/api/questions/q-concatenation-of-array/progress",
        expect.objectContaining({
          method: "PATCH",
          body: JSON.stringify({ status: "todo" }),
        })
      );

      // Inline bookmark and mark-for-revision toggles persist via PATCH
      const bookmarkBtn = screen.getByRole("button", {
        name: "Bookmark Concatenation of Array",
      });
      fireEvent.click(bookmarkBtn);
      await waitFor(() =>
        expect(fetchMock).toHaveBeenCalledWith(
          "/api/questions/q-concatenation-of-array/progress",
          expect.objectContaining({
            method: "PATCH",
            body: JSON.stringify({ bookmarked: true }),
          })
        )
      );

      const revisionBtn = screen.getByRole("button", {
        name: "Mark Concatenation of Array for revision",
      });
      fireEvent.click(revisionBtn);
      await waitFor(() =>
        expect(fetchMock).toHaveBeenCalledWith(
          "/api/questions/q-concatenation-of-array/progress",
          expect.objectContaining({
            method: "PATCH",
            body: JSON.stringify({ status: "review" }),
          })
        )
      );

      // Filter by status = incomplete works cleanly (fundamentals now has 9 questions)
      fireEvent.change(statusSelect, { target: { value: "incomplete" } });
      expect(screen.getByText(/Showing 9 of 218 problems/i)).toBeInTheDocument();

      // Once all concepts are marked understood, Study concept links disappear
      const understoodPayload: RoadmapPayload = {
        ...payload,
        stages: payload.stages.map((s) => ({
          ...s,
          concepts: s.concepts.map((c) => ({
            ...c,
            progress: { ...c.progress, status: "completed" as const },
          })),
          questions: s.questions.map((q) => ({
            ...q,
            conceptStatus: "completed" as const,
          })),
        })),
      };
      rerender(<QuestionsView data={understoodPayload} />);
      expect(screen.queryByRole("link", { name: /Study concept/i })).not.toBeInTheDocument();
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it("renders DashboardView with Continue Learning, 5-step flow, Next Concept, Next Question, Easy/Med/Hard, Weekly Activity, and History", () => {
    const payload = buildMockRoadmapPayload();
    render(<DashboardView data={payload} />);

    expect(
      screen.getByText(/Continue Learning · Start Here/i)
    ).toBeInTheDocument();
    expect(
      screen.getAllByRole("heading", {
        name: /Big-O Time & Space Complexity/i,
      }).length
    ).toBeGreaterThanOrEqual(1);
    expect(screen.getByText("Read the recommended concept")).toBeInTheDocument();
    expect(screen.getByText("Mark it as understood")).toBeInTheDocument();
    expect(
      screen.getByText("Solve recommended questions on LeetCode")
    ).toBeInTheDocument();
    expect(screen.getByText("Check completed questions")).toBeInTheDocument();
    expect(screen.getByText("Continue to the next concept")).toBeInTheDocument();

    expect(screen.getByText("Recommended Next Concept")).toBeInTheDocument();
    expect(screen.getByText("Recommended Next Question")).toBeInTheDocument();
    expect(screen.getByText("Total Questions Completed")).toBeInTheDocument();
    expect(screen.getByText("Difficulty Completion")).toBeInTheDocument();
    expect(screen.getByText("Concepts Understood")).toBeInTheDocument();
    expect(screen.getByText("Roadmap Completion")).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: "Weekly Activity" })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: "Recent Learning History" })
    ).toBeInTheDocument();
  });

  it("renders ProgressView with charts, 19-topic completion, bookmarks, revision queue, and saved notes", () => {
    const payload = buildMockRoadmapPayload();
    const firstStage = payload.stages[0];
    const modifiedPayload: RoadmapPayload = {
      ...payload,
      stages: [
        {
          ...firstStage,
          concepts: firstStage.concepts.map((c, idx) =>
            idx === 0
              ? {
                  ...c,
                  progress: {
                    ...c.progress,
                    status: "completed",
                    bookmarked: true,
                    notes: "Review Big-O growth classes",
                  },
                }
              : c
          ),
          questions: firstStage.questions.map((q, idx) =>
            idx === 0
              ? {
                  ...q,
                  progress: {
                    ...q.progress,
                    status: "review",
                    bookmarked: true,
                    notes: "Double-check index offset",
                  },
                }
              : q
          ),
        },
        ...payload.stages.slice(1),
      ],
    };

    render(<ProgressView data={modifiedPayload} />);

    expect(
      screen.getByRole("heading", { name: /Solved by Difficulty/i })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: /7-Day Study Chart/i })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: /Topic-Level Completion \(19 Roadmap Topics\)/i })
    ).toBeInTheDocument();
    expect(screen.getByText("Review Big-O growth classes")).toBeInTheDocument();
    expect(screen.getByText("Double-check index offset")).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: /Revision Queue \(1\)/i })
    ).toBeInTheDocument();
    expect(
      screen.getByRole("heading", { name: /Bookmarks \(2\)/i })
    ).toBeInTheDocument();
  });

  it("renders SignInForm and SignUpForm with proper autocomplete attributes and password toggle", () => {
    const { unmount } = render(<SignInForm supabaseConfigured />);
    const emailInput = screen.getByLabelText(/Email address/i);
    const passwordInput = screen.getByLabelText("Password *");
    expect(emailInput).toHaveAttribute("autocomplete", "username");
    expect(passwordInput).toHaveAttribute("autocomplete", "current-password");
    expect(passwordInput).toHaveAttribute("type", "password");

    const toggleBtn = screen.getByRole("button", { name: "Show password" });
    fireEvent.click(toggleBtn);
    expect(passwordInput).toHaveAttribute("type", "text");
    unmount();

    render(<SignUpForm supabaseConfigured />);
    expect(screen.getByLabelText(/Full name/i)).toHaveAttribute("autocomplete", "name");
    expect(screen.getByLabelText("Password *")).toHaveAttribute(
      "autocomplete",
      "new-password"
    );
  });

  it("renders ResetPasswordForm with new-password autocomplete and mismatch validation", () => {
    render(<ResetPasswordForm supabaseConfigured />);
    const pwdInput = screen.getByLabelText("New password *");
    const confirmInput = screen.getByLabelText("Confirm new password *");
    expect(pwdInput).toHaveAttribute("autocomplete", "new-password");
    expect(confirmInput).toHaveAttribute("autocomplete", "new-password");

    fireEvent.change(pwdInput, { target: { value: "strongpass123" } });
    fireEvent.change(confirmInput, { target: { value: "differentpass" } });
    fireEvent.click(screen.getByRole("button", { name: "Update password" }));
    expect(screen.getByRole("alert")).toHaveTextContent(/Passwords do not match/i);
  });

  it("updates OnboardingView personalized roadmap preview dynamically", () => {
    const payload = buildMockRoadmapPayload();
    render(<OnboardingView data={payload} />);

    expect(
      screen.getByText(/Beginner Step-by-Step Foundation Track/i)
    ).toBeInTheDocument();

    fireEvent.click(screen.getByRole("radio", { name: /Interview Prep/i }));
    fireEvent.click(screen.getByRole("radio", { name: /60 min\/day/i }));

    expect(screen.getByText(/High-Yield Interview Prep Track/i)).toBeInTheDocument();
    expect(screen.getByText(/Recommended start: #6 Binary Search/i)).toBeInTheDocument();
    expect(
      screen.getByText(/60 min\/day · ~100 days to finish remaining topics/i)
    ).toBeInTheDocument();
  });

  it("supports collapsible desktop sidebar and mobile navigation drawer in AppShell", () => {
    localStorage.clear();
    render(
      <AppShell authenticated={false} pageTitle="Dashboard">
        <div>Main body content</div>
      </AppShell>
    );

    const collapseBtn = screen.getByRole("button", {
      name: "Collapse navigation sidebar",
    });
    expect(collapseBtn).toHaveAttribute("aria-expanded", "true");
    fireEvent.click(collapseBtn);

    const expandBtn = screen.getByRole("button", {
      name: "Expand navigation sidebar",
    });
    expect(expandBtn).toHaveAttribute("aria-expanded", "false");
    expect(localStorage.getItem("dsa-sidebar-collapsed")).toBe("true");
  });

  it("renders DsaTutorPanel gracefully without an AI API key using built-in study guide hints", async () => {
    const fetchMock = vi.fn().mockResolvedValue({
      ok: true,
      json: async () => ({
        configured: false,
        provider: null,
        model: null,
        authRequired: false,
        authenticated: false,
        quota: {
          limit: 15,
          remaining: 15,
          used: 0,
          windowMinutes: 60,
          resetAtIso: "",
        },
      }),
    });
    vi.stubGlobal("fetch", fetchMock);

    try {
      render(
        <DsaTutorPanel
          contextType="question"
          targetSlug="two-sum"
          targetTitle="#1 Two Sum"
          fallbackHint="Store seen numbers in a hash map while scanning left to right."
          defaultOpen
        />
      );

      fireEvent(
        screen.getByText(/AI Study Tutor/i).closest("details")!,
        new Event("toggle")
      );

      await waitFor(() =>
        expect(
          screen.getByText(/Optional AI Tutor is disabled/i)
        ).toBeInTheDocument()
      );
      expect(
        screen.getByText(/Store seen numbers in a hash map/i)
      ).toBeInTheDocument();
      expect(
        screen.getByRole("button", { name: "Explain this concept simply" })
      ).toBeDisabled();
    } finally {
      vi.unstubAllGlobals();
    }
  });

  it("supports progressive hints, explicit full explanation, approach review, and practice quiz in DsaTutorPanel", async () => {
    const fetchMock = vi
      .fn()
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({
          configured: true,
          provider: "gemini",
          model: "gemini-2.5-flash",
          authRequired: false,
          authenticated: true,
          quota: {
            limit: 15,
            remaining: 15,
            used: 0,
            windowMinutes: 60,
            resetAtIso: "2026-12-19T22:00:00Z",
          },
        }),
      })
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({
          action: "hint",
          hintLevel: 1,
          reply: "Ask yourself what complement you need for the current value x.",
          quiz: null,
          provider: "gemini",
          model: "gemini-2.5-flash",
          quota: {
            limit: 15,
            remaining: 14,
            used: 1,
            windowMinutes: 60,
            resetAtIso: "2026-12-19T22:00:00Z",
          },
        }),
      })
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({
          action: "practice_quiz",
          hintLevel: null,
          reply: "Generated quiz",
          quiz: [
            {
              question: "Which lookup complexity does a Java HashMap give on average?",
              options: ["O(1)", "O(log n)", "O(n)", "O(n^2)"],
              correctIndex: 0,
              explanation: "Hash table lookups take O(1) expected time.",
            },
          ],
          provider: "gemini",
          model: "gemini-2.5-flash",
          quota: {
            limit: 15,
            remaining: 13,
            used: 2,
            windowMinutes: 60,
            resetAtIso: "2026-12-19T22:00:00Z",
          },
        }),
      })
      .mockResolvedValueOnce({
        ok: true,
        json: async () => ({
          action: "full_explanation",
          hintLevel: null,
          reply: "Complete walkthrough with O(n) hash map pass.",
          quiz: null,
          provider: "gemini",
          model: "gemini-2.5-flash",
          quota: {
            limit: 15,
            remaining: 12,
            used: 3,
            windowMinutes: 60,
            resetAtIso: "2026-12-19T22:00:00Z",
          },
        }),
      });
    vi.stubGlobal("fetch", fetchMock);

    try {
      render(
        <DsaTutorPanel
          contextType="question"
          targetSlug="two-sum"
          targetTitle="#1 Two Sum"
          defaultOpen
        />
      );

      fireEvent(
        screen.getByText(/AI Study Tutor/i).closest("details")!,
        new Event("toggle")
      );

      await waitFor(() =>
        expect(screen.getByText(/15\/15 requests left/i)).toBeInTheDocument()
      );

      // 1. Progressive hint Level 1
      fireEvent.click(screen.getByRole("button", { name: "Give me a hint" }));
      await waitFor(() =>
        expect(
          screen.getByText(/Ask yourself what complement you need/i)
        ).toBeInTheDocument()
      );

      // 2. Interactive short practice quiz
      fireEvent.click(
        screen.getByRole("button", { name: "Generate a short practice quiz" })
      );
      await waitFor(() =>
        expect(
          screen.getByText(/Which lookup complexity does a Java HashMap give/i)
        ).toBeInTheDocument()
      );
      fireEvent.click(screen.getByRole("radio", { name: "O(1)" }));
      fireEvent.click(
        screen.getByRole("button", { name: "Check Quiz Answers" })
      );
      expect(screen.getByText("Score: 1/1")).toBeInTheDocument();

      // 3. Explicit 2-step Full Explanation confirmation
      fireEvent.click(
        screen.getByRole("button", { name: /Request full explanation/i })
      );
      const confirmBtn = screen.getByRole("button", {
        name: "Confirm Full Explanation",
      });
      fireEvent.click(confirmBtn);
      await waitFor(() =>
        expect(
          screen.getByText(/Complete walkthrough with O\(n\) hash map pass\./i)
        ).toBeInTheDocument()
      );
    } finally {
      vi.unstubAllGlobals();
    }
  });
});
