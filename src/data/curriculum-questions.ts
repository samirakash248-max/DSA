import type { SeedQuestion } from "./question-types";
import { QUESTIONS_PART_1 } from "./questions-part1";
import { QUESTIONS_PART_2 } from "./questions-part2";
import { QUESTIONS_PART_3 } from "./questions-part3";

export type { SeedQuestion };

export const SEED_QUESTIONS: SeedQuestion[] = [
  ...QUESTIONS_PART_1,
  ...QUESTIONS_PART_2,
  ...QUESTIONS_PART_3,
].map((q, index) => ({
  ...q,
  orderIndex: index + 1,
}));
