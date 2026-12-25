import { describe, expect, it } from "vitest";
import {
  computeDashboardGuidance,
  computeProgressAnalytics,
  computeRecommendedNextAction,
  computeRecommendedNextTopic,
  computeRecommendedQuestions,
  computeRoadmapPersonalization,
  isQuestionRevisionDue,
  mergeRoadmapData,
} from "@/lib/domain/progress";
import { calculateStudyStreak } from "@/lib/domain/streak";
import {
  conceptProgressPatchSchema,
  onboardingSchema,
  profileUpdateSchema,
  questionProgressPatchSchema,
  resetProgressSchema,
  topicProgressPatchSchema,
} from "@/lib/domain/validators";
import type {
  ConceptRow,
  QuestionRow,
  RoadmapStageRow,
  StudyActivityLogRow,
  UserConceptProgressRow,
  UserQuestionProgressRow,
  UserTopicProgressRow,
} from "@/types/database";

const MOCK_STAGES: RoadmapStageRow[] = [
  {
    id: "st-1",
    slug: "fundamentals",
    title: "Fundamentals",
    subtitle: "Intro",
    description: "Desc",
    phase: "Phase 1: Foundations",
    subtopics: ["Big O", "Recursion basics"],
    order_index: 1,
    estimated_hours: 3,
    difficulty_band: "beginner",
    prerequisite_stage_id: null,
    prerequisite_slugs: [],
    created_at: "2026-01-01T00:00:00Z",
  },
  {
    id: "st-2",
    slug: "arrays",
    title: "Arrays",
    subtitle: "Traversal & Pointers",
    description: "Desc",
    phase: "Phase 1: Foundations",
    subtopics: ["Traversal", "Two pointers"],
    order_index: 2,
    estimated_hours: 6,
    difficulty_band: "beginner",
    prerequisite_stage_id: "st-1",
    prerequisite_slugs: ["fundamentals"],
    created_at: "2026-01-01T00:00:00Z",
  },
];

const MOCK_CONCEPTS: ConceptRow[] = [
  {
    id: "c-1",
    stage_id: "st-1",
    slug: "big-o",
    title: "Big-O",
    category: "Foundations",
    summary: "Summary",
    why_useful: "Why useful",
    intuition: "Intuition",
    overview: "Overview",
    walkthrough_steps: [],
    worked_example: {
      title: "Linear scan trace",
      input: "n = 4",
      trace: ["i=0", "i=1"],
      output: "O(n)",
    },
    key_takeaways: [],
    common_pitfalls: [],
    when_to_use: ["Estimate constraint bounds"],
    diagram_type: "complexity_growth",
    code_snippets: { java: "class Solution {}" },
    time_complexity: "O(n)",
    space_complexity: "O(1)",
    order_index: 1,
    read_time_minutes: 7,
    created_at: "2026-01-01T00:00:00Z",
  },
  {
    id: "c-2",
    stage_id: "st-2",
    slug: "arrays-and-memory",
    title: "Arrays",
    category: "Arrays & Strings",
    summary: "Summary",
    why_useful: "Why useful",
    intuition: "Intuition",
    overview: "Overview",
    walkthrough_steps: [],
    worked_example: {
      title: "Accumulate values",
      input: "nums = [1, 2]",
      trace: ["acc=1", "acc=3"],
      output: "3",
    },
    key_takeaways: [],
    common_pitfalls: [],
    when_to_use: ["Index access in O(1)"],
    diagram_type: "two_pointers",
    code_snippets: { java: "class Solution {}" },
    time_complexity: "O(n)",
    space_complexity: "O(1)",
    order_index: 2,
    read_time_minutes: 8,
    created_at: "2026-01-01T00:00:00Z",
  },
];

const MOCK_QUESTIONS: QuestionRow[] = [
  {
    id: "q-1",
    stage_id: "st-1",
    concept_id: "c-1",
    slug: "fibonacci-number",
    leetcode_number: 509,
    title: "Fibonacci Number",
    difficulty: "easy",
    leetcode_url: "https://leetcode.com/problems/fibonacci-number/",
    pattern_name: "Recursion",
    order_index: 1,
    estimated_minutes: 15,
    why_recommended: "Great first problem",
    beginner_hint: "Base cases n <= 1",
    expected_time_complexity: "O(n)",
    expected_space_complexity: "O(1)",
    tags: ["recursion"],
    additional_patterns: ["Memoization"],
    is_foundational: true,
    created_at: "2026-01-01T00:00:00Z",
  },
  {
    id: "q-2",
    stage_id: "st-2",
    concept_id: "c-2",
    slug: "running-sum-of-1d-array",
    leetcode_number: 1480,
    title: "Running Sum of 1d Array",
    difficulty: "easy",
    leetcode_url: "https://leetcode.com/problems/running-sum-of-1d-array/",
    pattern_name: "Prefix Sum",
    order_index: 2,
    estimated_minutes: 15,
    why_recommended: "Practice prefix sums",
    beginner_hint: "Accumulate sum",
    expected_time_complexity: "O(n)",
    expected_space_complexity: "O(1)",
    tags: ["array"],
    additional_patterns: ["Linear Pass"],
    is_foundational: true,
    created_at: "2026-01-01T00:00:00Z",
  },
];

describe("calculateStudyStreak", () => {
  it("returns zeroes when there is no activity", () => {
    expect(calculateStudyStreak([], "2026-12-19")).toEqual({
      currentStreak: 0,
      longestStreak: 0,
      lastStudyDate: null,
    });
  });

  it("keeps current streak active when studied today or yesterday and deduplicates same-day entries", () => {
    const res = calculateStudyStreak(
      ["2026-12-19", "2026-12-19", "2026-12-18", "2026-12-17", "2026-12-10"],
      "2026-12-19"
    );
    expect(res).toEqual({
      currentStreak: 3,
      longestStreak: 3,
      lastStudyDate: "2026-12-19",
    });

    const yesterdayActive = calculateStudyStreak(
      ["2026-12-18", "2026-12-17"],
      "2026-12-19"
    );
    expect(yesterdayActive.currentStreak).toBe(2);
    expect(yesterdayActive.longestStreak).toBe(2);
  });

  it("resets current streak after a missed day while keeping historical longestStreak", () => {
    const res = calculateStudyStreak(
      ["2026-12-10", "2026-12-11", "2026-12-12", "2026-12-13", "2026-12-17"],
      "2026-12-19"
    );
    expect(res.currentStreak).toBe(0);
    expect(res.longestStreak).toBe(4);
    expect(res.lastStudyDate).toBe("2026-12-17");
  });
});

describe("mergeRoadmapData, computeRecommendedNextTopic, computeRecommendedNextAction, computeProgressAnalytics", () => {
  it("highlights Fundamentals as recommended next topic initially", () => {
    const stages = mergeRoadmapData(MOCK_STAGES, MOCK_CONCEPTS, MOCK_QUESTIONS, [], [], []);
    const nextTopic = computeRecommendedNextTopic(stages);
    expect(nextTopic?.slug).toBe("fundamentals");

    const next = computeRecommendedNextAction(stages);
    expect(next.kind).toBe("concept");
    expect(next.title).toBe("Big-O");
  });

  it("advances recommended next topic to Arrays when Fundamentals is completed", () => {
    const tp: UserTopicProgressRow[] = [
      {
        id: "tp-1",
        user_id: "u1",
        stage_id: "st-1",
        status: "completed",
        updated_at: "2026-12-19T00:00:00Z",
      },
    ];
    const stages = mergeRoadmapData(MOCK_STAGES, MOCK_CONCEPTS, MOCK_QUESTIONS, [], [], tp);
    expect(stages[0].stats.stageStatus).toBe("completed");
    expect(stages[1].stats.isPrerequisiteMet).toBe(true);

    const nextTopic = computeRecommendedNextTopic(stages);
    expect(nextTopic?.slug).toBe("arrays");
  });

  it("recommends next unsolved question once topic concepts are mastered", () => {
    const cp: UserConceptProgressRow[] = [
      {
        id: "ucp-1",
        user_id: "u1",
        concept_id: "c-1",
        status: "completed",
        notes: "",
        bookmarked: false,
        completed_at: "2026-12-19T00:00:00Z",
        updated_at: "2026-12-19T00:00:00Z",
      },
    ];
    const stages = mergeRoadmapData(MOCK_STAGES, MOCK_CONCEPTS, MOCK_QUESTIONS, cp, [], []);
    const next = computeRecommendedNextAction(stages);
    expect(next.kind).toBe("question");
    expect(next.title).toBe("#509 Fibonacci Number");
    expect(stages[0].stats.completionPercent).toBe(50);
    expect(stages[1].stats.isPrerequisiteMet).toBe(false);
  });

  it("computes topic counts, difficulty breakdown, weekly velocity, and 70-day heatmap", () => {
    const cp: UserConceptProgressRow[] = [
      {
        id: "ucp-1",
        user_id: "u1",
        concept_id: "c-1",
        status: "completed",
        notes: "",
        bookmarked: true,
        completed_at: "2026-12-19T00:00:00Z",
        updated_at: "2026-12-19T00:00:00Z",
      },
    ];
    const qp: UserQuestionProgressRow[] = [
      {
        id: "uqp-1",
        user_id: "u1",
        question_id: "q-1",
        status: "solved",
        confidence: 5,
        attempts_count: 1,
        time_spent_minutes: 18,
        solution_language: "java",
        notes: "Iterative",
        bookmarked: false,
        last_practiced_at: "2026-12-19T00:00:00Z",
        solved_at: "2026-12-19T00:00:00Z",
        updated_at: "2026-12-19T00:00:00Z",
      },
    ];
    const logs: StudyActivityLogRow[] = [
      {
        id: "l1",
        user_id: "u1",
        activity_date: "2026-12-19",
        activity_type: "question_solved",
        entity_id: "q-1",
        entity_title: "#509 Fibonacci Number",
        minutes_spent: 18,
        created_at: "2026-12-19T00:00:00Z",
      },
    ];

    const stages = mergeRoadmapData(MOCK_STAGES, MOCK_CONCEPTS, MOCK_QUESTIONS, cp, qp, []);
    const analytics = computeProgressAnalytics(
      stages,
      logs,
      {
        daily_goal_minutes: 45,
        weekly_question_target: 5,
        current_streak: 1,
        longest_streak: 3,
      },
      "2026-12-19"
    );

    expect(analytics.totalTopics).toBe(2);
    expect(analytics.completedTopics).toBe(1);
    expect(analytics.completedConcepts).toBe(1);
    expect(analytics.solvedQuestions).toBe(1);
    expect(analytics.overallCompletionPercent).toBe(50);
    expect(analytics.difficultyBreakdown.easy).toEqual({ solved: 1, total: 2 });
    expect(analytics.weeklySolvedCount).toBe(1);
    expect(analytics.todayMinutesPracticed).toBe(18);
    expect(analytics.activityHeatmap).toHaveLength(70);
    expect(analytics.activityHeatmap[69]).toEqual({
      date: "2026-12-19",
      count: 1,
      minutes: 18,
    });
  });
});

describe("Zod request validators", () => {
  it("validates topic, concept, question, profile, and reset payloads", () => {
    expect(topicProgressPatchSchema.safeParse({ status: "in_progress" }).success).toBe(true);
    expect(topicProgressPatchSchema.safeParse({ status: "locked" }).success).toBe(false);

    expect(conceptProgressPatchSchema.safeParse({ status: "completed" }).success).toBe(true);
    expect(conceptProgressPatchSchema.safeParse({}).success).toBe(false);

    expect(
      questionProgressPatchSchema.safeParse({
        status: "solved",
        confidence: 4,
        timeSpentMinutes: 25,
      }).success
    ).toBe(true);
    expect(
      questionProgressPatchSchema.safeParse({ confidence: 6 }).success
    ).toBe(false);

    expect(
      profileUpdateSchema.safeParse({
        fullName: "Ada Lovelace",
        username: "ada_lovelace",
        experienceLevel: "beginner",
        preferredLanguage: "java",
        dailyGoalMinutes: 45,
        weeklyQuestionTarget: 5,
        themePreference: "dark",
      }).success
    ).toBe(true);

    expect(resetProgressSchema.safeParse({ confirmation: "RESET" }).success).toBe(true);
    expect(resetProgressSchema.safeParse({ confirmation: "reset" }).success).toBe(false);
  });
});

describe("computeRecommendedQuestions 4-tier priority engine", () => {
  const EXTRA_QUESTIONS: QuestionRow[] = [
    {
      ...MOCK_QUESTIONS[0],
      id: "q-found",
      slug: "concatenation-of-array",
      leetcode_number: 1929,
      title: "Concatenation of Array",
      pattern_name: "Linear Indexing",
      is_foundational: true,
      order_index: 1,
    },
    {
      ...MOCK_QUESTIONS[0],
      id: "q-pattern",
      slug: "powx-n",
      leetcode_number: 50,
      title: "Pow(x, n)",
      difficulty: "medium",
      pattern_name: "Binary Exponentiation",
      is_foundational: false,
      order_index: 2,
    },
    {
      ...MOCK_QUESTIONS[0],
      id: "q-rev",
      slug: "fibonacci-number-rev",
      leetcode_number: 509,
      title: "Fibonacci Number",
      is_foundational: true,
      order_index: 3,
    },
    {
      ...MOCK_QUESTIONS[1],
      id: "q-unstudied",
      stage_id: "st-2",
      concept_id: "c-2",
      slug: "running-sum-of-1d-array",
      leetcode_number: 1480,
      title: "Running Sum of 1d Array",
      is_foundational: true,
      order_index: 4,
    },
    {
      ...MOCK_QUESTIONS[1],
      id: "q-done-high",
      stage_id: "st-2",
      concept_id: "c-2",
      slug: "subarray-sum-equals-k",
      leetcode_number: 560,
      title: "Subarray Sum Equals K",
      is_foundational: false,
      order_index: 5,
    },
  ];

  it("ranks understood foundational -> understood next pattern -> next pattern starter -> revision -> study concept -> completed", () => {
    const cp: UserConceptProgressRow[] = [
      {
        id: "ucp-c1",
        user_id: "u1",
        concept_id: "c-1",
        status: "completed",
        notes: "",
        bookmarked: false,
        completed_at: "2026-12-19T00:00:00Z",
        updated_at: "2026-12-19T00:00:00Z",
      },
    ];

    const qp: UserQuestionProgressRow[] = [
      {
        id: "qp-rev",
        user_id: "u1",
        question_id: "q-rev",
        status: "solved",
        confidence: 2,
        attempts_count: 1,
        time_spent_minutes: 20,
        solution_language: "java",
        notes: "",
        bookmarked: false,
        last_practiced_at: "2026-12-19T00:00:00Z",
        solved_at: "2026-12-19T00:00:00Z",
        updated_at: "2026-12-19T00:00:00Z",
      },
      {
        id: "qp-done",
        user_id: "u1",
        question_id: "q-done-high",
        status: "solved",
        confidence: 5,
        attempts_count: 1,
        time_spent_minutes: 15,
        solution_language: "java",
        notes: "",
        bookmarked: false,
        last_practiced_at: "2026-12-19T00:00:00Z",
        solved_at: "2026-12-19T00:00:00Z",
        updated_at: "2026-12-19T00:00:00Z",
      },
    ];

    const stages = mergeRoadmapData(
      MOCK_STAGES,
      MOCK_CONCEPTS,
      EXTRA_QUESTIONS,
      cp,
      qp,
      []
    );
    const queue = computeRecommendedQuestions(stages, "2026-12-19");

    expect(queue.map((e) => [e.question.id, e.bucket])).toEqual([
      ["q-found", "understood_foundational"],
      ["q-pattern", "understood_next_pattern"],
      ["q-unstudied", "next_pattern_intro"],
      ["q-rev", "needs_revision"],
      ["q-done-high", "completed"],
    ]);
  });

  it("flags questions solved 14+ days ago as due for revision", () => {
    const stages = mergeRoadmapData(
      MOCK_STAGES,
      MOCK_CONCEPTS,
      [MOCK_QUESTIONS[0]],
      [],
      [
        {
          id: "qp-old",
          user_id: "u1",
          question_id: "q-1",
          status: "solved",
          confidence: 5,
          attempts_count: 1,
          time_spent_minutes: 10,
          solution_language: "java",
          notes: "",
          bookmarked: false,
          last_practiced_at: "2026-12-01T00:00:00Z",
          solved_at: "2026-12-01T00:00:00Z",
          updated_at: "2026-12-01T00:00:00Z",
        },
      ],
      []
    );
    const q = stages[0].questions[0];
    expect(isQuestionRevisionDue(q, "2026-12-19")).toBe(true);
    expect(isQuestionRevisionDue(q, "2026-12-10")).toBe(false);
  });

  it("drives the 5-step Dashboard workflow from new learner -> understood -> solved -> next concept", () => {
    // 1. Fresh user: step 1 ("Read the recommended concept")
    const stages0 = mergeRoadmapData(MOCK_STAGES, MOCK_CONCEPTS, MOCK_QUESTIONS, [], [], []);
    const analytics0 = computeProgressAnalytics(stages0, [], null, "2026-12-19");
    const g0 = computeDashboardGuidance(stages0, analytics0, "2026-12-19");
    expect(g0.learnerStage).toBe("new");
    expect(g0.workflowStep).toBe(1);
    expect(g0.continueLearning.statusLabel).toBe("Start Here");
    expect(g0.recommendedNextConcept?.id).toBe("c-1");

    // 2. User marks c-1 in_progress -> step 2 ("Mark it as understood")
    const stages2 = mergeRoadmapData(
      MOCK_STAGES,
      MOCK_CONCEPTS,
      MOCK_QUESTIONS,
      [
        {
          id: "ucp-1",
          user_id: "u1",
          concept_id: "c-1",
          status: "in_progress",
          notes: "",
          bookmarked: false,
          completed_at: null,
          updated_at: "2026-12-19T00:00:00Z",
        },
      ],
      [],
      []
    );
    const analytics2 = computeProgressAnalytics(stages2, [], null, "2026-12-19");
    const g2 = computeDashboardGuidance(stages2, analytics2, "2026-12-19");
    expect(g2.workflowStep).toBe(2);
    expect(g2.continueLearning.statusLabel).toBe("In Progress");

    // 3. User marks c-1 completed -> step 3 ("Solve recommended questions on LeetCode")
    const stages3 = mergeRoadmapData(
      MOCK_STAGES,
      MOCK_CONCEPTS,
      MOCK_QUESTIONS,
      [
        {
          id: "ucp-1",
          user_id: "u1",
          concept_id: "c-1",
          status: "completed",
          notes: "",
          bookmarked: false,
          completed_at: "2026-12-19T00:00:00Z",
          updated_at: "2026-12-19T00:00:00Z",
        },
      ],
      [],
      []
    );
    const analytics3 = computeProgressAnalytics(stages3, [], null, "2026-12-19");
    const g3 = computeDashboardGuidance(stages3, analytics3, "2026-12-19");
    expect(g3.workflowStep).toBe(3);
    expect(g3.recommendedNextQuestion?.question.id).toBe("q-1");

    // 4. User solves all linked questions of c-1 -> step 5 ("Continue to the next concept")
    const stages5 = mergeRoadmapData(
      MOCK_STAGES,
      MOCK_CONCEPTS,
      MOCK_QUESTIONS,
      [
        {
          id: "ucp-1",
          user_id: "u1",
          concept_id: "c-1",
          status: "completed",
          notes: "",
          bookmarked: false,
          completed_at: "2026-12-19T00:00:00Z",
          updated_at: "2026-12-19T00:00:00Z",
        },
      ],
      [
        {
          id: "qp-1",
          user_id: "u1",
          question_id: "q-1",
          status: "solved",
          confidence: 5,
          attempts_count: 1,
          time_spent_minutes: 15,
          solution_language: "java",
          notes: "Done",
          bookmarked: true,
          last_practiced_at: "2026-12-19T00:00:00Z",
          solved_at: "2026-12-19T00:00:00Z",
          updated_at: "2026-12-19T00:00:00Z",
        },
      ],
      []
    );
    const analytics5 = computeProgressAnalytics(stages5, [], null, "2026-12-19");
    const g5 = computeDashboardGuidance(stages5, analytics5, "2026-12-19");
    expect(g5.workflowStep).toBe(5);
    expect(g5.workflowNextConcept?.id).toBe("c-2");
  });
});

describe("computeRoadmapPersonalization & onboarding preferences", () => {
  it("adapts starting topic, pacing days, and highlighted stages by experience level and daily study time", () => {
    const stages = mergeRoadmapData(MOCK_STAGES, MOCK_CONCEPTS, MOCK_QUESTIONS, [], [], []);

    const beginnerSlow = computeRoadmapPersonalization(stages, {
      experience_level: "beginner",
      daily_goal_minutes: 30,
      weekly_question_target: 5,
    });
    expect(beginnerSlow.recommendedStartSlug).toBe("fundamentals");
    expect(beginnerSlow.pathLabel).toBe("Beginner Step-by-Step Foundation Track");
    expect(beginnerSlow.stageEstimatedDays.fundamentals).toBe(6); // 3h = 180m / 30m/day

    const intermediateFast = computeRoadmapPersonalization(stages, {
      experience_level: "intermediate",
      daily_goal_minutes: 60,
      weekly_question_target: 7,
    });
    expect(intermediateFast.recommendedStartSlug).toBe("arrays");
    expect(intermediateFast.optionalWarmupStageSlugs).toContain("fundamentals");
    expect(intermediateFast.stageEstimatedDays.arrays).toBe(6); // 6h = 360m / 60m/day

    // With zero progress, intermediate track starts at Arrays rather than Fundamentals
    const nextTopic = computeRecommendedNextTopic(stages, {
      experience_level: "intermediate",
      daily_goal_minutes: 60,
      weekly_question_target: 7,
    });
    expect(nextTopic?.slug).toBe("arrays");
  });

  it("validates onboarding bounds cleanly", () => {
    expect(
      onboardingSchema.safeParse({
        experienceLevel: "interview_prep",
        dailyGoalMinutes: 45,
        preferredLanguage: "java",
      }).success
    ).toBe(true);

    expect(
      onboardingSchema.safeParse({
        experienceLevel: "beginner",
        dailyGoalMinutes: 5,
      }).success
    ).toBe(false);
  });
});
