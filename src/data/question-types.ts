import type { QuestionDifficulty } from "@/types/database";

export interface RawSeedQuestion {
  stageSlug: string;
  conceptSlug: string;
  slug: string;
  leetcodeNumber: number;
  title: string;
  difficulty: QuestionDifficulty;
  leetcodeUrl: string;
  patternName: string;
  additionalPatterns: string[];
  isFoundational: boolean;
  estimatedMinutes: number;
  whyRecommended: string;
  beginnerHint: string;
  expectedTimeComplexity: string;
  expectedSpaceComplexity: string;
  tags: string[];
}

export interface SeedQuestion extends RawSeedQuestion {
  orderIndex: number;
}
