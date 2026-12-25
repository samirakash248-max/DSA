import { CONCEPTS_PART_1, type SeedConcept } from "./concepts-part1";
import { CONCEPTS_PART_2 } from "./concepts-part2";

export type { SeedConcept };
export const SEED_CONCEPTS: SeedConcept[] = [
  ...CONCEPTS_PART_1,
  ...CONCEPTS_PART_2,
];
