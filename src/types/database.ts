export type DifficultyBand = "beginner" | "intermediate" | "advanced";
export type QuestionDifficulty = "easy" | "medium" | "hard";
export type ConceptStatus = "not_started" | "in_progress" | "completed";
export type TopicStatus = "not_started" | "in_progress" | "completed";
export type QuestionStatus = "todo" | "attempted" | "solved" | "review";
export type ExperienceLevel = "beginner" | "intermediate" | "interview_prep";
export type ProgrammingLanguage = "java" | "python" | "typescript" | "cpp";
export type ThemePreference = "system" | "light" | "dark";
export type ActivityType =
  | "concept_completed"
  | "concept_started"
  | "question_solved"
  | "question_attempted"
  | "question_review"
  | "topic_started"
  | "topic_completed";

export interface WalkthroughStep {
  title: string;
  detail: string;
  visual?: string;
}

export interface WorkedExample {
  title: string;
  input: string;
  trace: string[];
  output: string;
}

export type CodeSnippets = {
  java: string;
} & Partial<Record<ProgrammingLanguage, string>>;

export interface RoadmapStageRow {
  id: string;
  slug: string;
  title: string;
  subtitle: string;
  description: string;
  phase: string;
  subtopics: string[];
  order_index: number;
  estimated_hours: number;
  difficulty_band: DifficultyBand;
  prerequisite_stage_id: string | null;
  prerequisite_slugs: string[];
  created_at: string;
}

export interface ConceptRow {
  id: string;
  stage_id: string;
  slug: string;
  title: string;
  category: string;
  summary: string;
  intuition: string;
  overview: string;
  why_useful: string;
  worked_example: WorkedExample;
  when_to_use: string[];
  diagram_type: string;
  walkthrough_steps: WalkthroughStep[];
  key_takeaways: string[];
  common_pitfalls: string[];
  code_snippets: CodeSnippets;
  time_complexity: string;
  space_complexity: string;
  order_index: number;
  read_time_minutes: number;
  created_at: string;
}

export interface QuestionRow {
  id: string;
  stage_id: string;
  concept_id: string | null;
  slug: string;
  leetcode_number: number;
  title: string;
  difficulty: QuestionDifficulty;
  leetcode_url: string;
  pattern_name: string;
  order_index: number;
  estimated_minutes: number;
  why_recommended: string;
  beginner_hint: string;
  expected_time_complexity: string;
  expected_space_complexity: string;
  tags: string[];
  additional_patterns: string[];
  is_foundational: boolean;
  created_at: string;
}

export type UserRole = "learner" | "admin";

export interface ProfileRow {
  id: string;
  full_name: string;
  username: string | null;
  role: UserRole;
  onboarding_completed: boolean;
  experience_level: ExperienceLevel;
  preferred_language: ProgrammingLanguage;
  daily_goal_minutes: number;
  weekly_question_target: number;
  theme_preference: ThemePreference;
  current_streak: number;
  longest_streak: number;
  last_study_date: string | null;
  created_at: string;
  updated_at: string;
}

export interface QuestionConceptRow {
  id: string;
  question_id: string;
  concept_id: string;
  is_primary: boolean;
  created_at: string;
}

export interface UserBookmarkRow {
  id: string;
  user_id: string;
  concept_id: string | null;
  question_id: string | null;
  created_at: string;
}

export interface UserNoteRow {
  id: string;
  user_id: string;
  concept_id: string | null;
  question_id: string | null;
  content: string;
  created_at: string;
  updated_at: string;
}

export interface UserTopicProgressRow {
  id: string;
  user_id: string;
  stage_id: string;
  status: TopicStatus;
  updated_at: string;
}

export interface UserConceptProgressRow {
  id: string;
  user_id: string;
  concept_id: string;
  status: ConceptStatus;
  notes: string;
  bookmarked: boolean;
  completed_at: string | null;
  updated_at: string;
}

export interface UserQuestionProgressRow {
  id: string;
  user_id: string;
  question_id: string;
  status: QuestionStatus;
  confidence: number | null;
  attempts_count: number;
  time_spent_minutes: number;
  solution_language: ProgrammingLanguage | null;
  notes: string;
  bookmarked: boolean;
  last_practiced_at: string | null;
  solved_at: string | null;
  updated_at: string;
}

export interface StudyActivityLogRow {
  id: string;
  user_id: string;
  activity_date: string;
  activity_type: ActivityType;
  entity_id: string;
  entity_title: string;
  minutes_spent: number;
  created_at: string;
}

// Enriched Domain / API View Models
export interface ConceptWithProgress extends ConceptRow {
  stageSlug: string;
  stageTitle: string;
  stageOrderIndex: number;
  progress: {
    status: ConceptStatus;
    notes: string;
    bookmarked: boolean;
    completedAt: string | null;
    updatedAt: string | null;
  };
}

export interface QuestionWithProgress extends QuestionRow {
  stageSlug: string;
  stageTitle: string;
  stageOrderIndex: number;
  conceptSlug: string | null;
  conceptTitle: string | null;
  conceptStatus: ConceptStatus;
  progress: {
    status: QuestionStatus;
    confidence: number | null;
    attemptsCount: number;
    timeSpentMinutes: number;
    solutionLanguage: ProgrammingLanguage | null;
    notes: string;
    bookmarked: boolean;
    lastPracticedAt: string | null;
    solvedAt: string | null;
    updatedAt: string | null;
  };
}

export type RecommendationBucket =
  | "understood_foundational"
  | "understood_next_pattern"
  | "next_pattern_intro"
  | "needs_revision"
  | "study_concept_first"
  | "completed";

export interface RecommendedQuestionEntry {
  question: QuestionWithProgress;
  bucket: RecommendationBucket;
  priorityRank: number;
  priorityLabel: string;
  priorityReason: string;
  conceptUnderstood: boolean;
  needsRevision: boolean;
}

export type LearnerStage = "new" | "building" | "experienced";

export interface DashboardContinueCard {
  kind: "concept" | "question" | "completed";
  title: string;
  subtitle: string;
  href: string;
  stageTitle?: string;
  statusLabel: string;
  estimateMinutes?: number;
}

export interface DashboardGuidance {
  learnerStage: LearnerStage;
  continueLearning: DashboardContinueCard;
  recommendedNextConcept: ConceptWithProgress | null;
  recommendedNextQuestion: RecommendedQuestionEntry | null;
  workflowFocusConcept: ConceptWithProgress | null;
  workflowNextConcept: ConceptWithProgress | null;
  workflowQuestions: QuestionWithProgress[];
  workflowStep: 1 | 2 | 3 | 4 | 5;
}

export interface PrerequisiteRef {
  slug: string;
  title: string;
  orderIndex: number;
  completed: boolean;
}

export interface StageWithDetails extends RoadmapStageRow {
  prerequisiteStageSlug: string | null;
  prerequisiteStageTitle: string | null;
  prerequisites: PrerequisiteRef[];
  concepts: ConceptWithProgress[];
  questions: QuestionWithProgress[];
  stats: {
    totalConcepts: number;
    completedConcepts: number;
    totalQuestions: number;
    solvedQuestions: number;
    attemptedOrReviewQuestions: number;
    completionPercent: number;
    isPrerequisiteMet: boolean;
    stageStatus: TopicStatus;
    manualStatus: TopicStatus | null;
  };
}

export interface RecommendedNextAction {
  kind: "concept" | "question" | "review" | "completed";
  title: string;
  subtitle: string;
  href: string;
  stageSlug?: string;
  stageTitle?: string;
  stageOrderIndex?: number;
  difficulty?: QuestionDifficulty;
  leetcodeNumber?: number;
  estimatedMinutes?: number;
}

export interface RecommendedNextTopic {
  slug: string;
  title: string;
  orderIndex: number;
  phase: string;
  reason: string;
}

export interface ProgressAnalytics {
  totalTopics: number;
  completedTopics: number;
  inProgressTopics: number;
  totalConcepts: number;
  completedConcepts: number;
  inProgressConcepts: number;
  totalQuestions: number;
  solvedQuestions: number;
  attemptedQuestions: number;
  reviewQuestions: number;
  overallCompletionPercent: number;
  totalMinutesPracticed: number;
  weeklySolvedCount: number;
  weeklyMinutesPracticed: number;
  weeklyQuestionTarget: number;
  dailyGoalMinutes: number;
  todayMinutesPracticed: number;
  currentStreak: number;
  longestStreak: number;
  difficultyBreakdown: {
    easy: { solved: number; total: number };
    medium: { solved: number; total: number };
    hard: { solved: number; total: number };
  };
  activityHeatmap: Array<{
    date: string;
    count: number;
    minutes: number;
  }>;
  recentActivities: StudyActivityLogRow[];
}

export interface RoadmapPersonalization {
  experienceLevel: ExperienceLevel;
  dailyGoalMinutes: number;
  weeklyQuestionTarget: number;
  recommendedStartSlug: string;
  pathLabel: string;
  paceLabel: string;
  highlightStageSlugs: string[];
  optionalWarmupStageSlugs: string[];
  estimatedDaysRemaining: number;
  stageEstimatedDays: Record<string, number>;
}
