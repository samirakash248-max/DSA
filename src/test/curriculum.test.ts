import fs from "node:fs";
import path from "node:path";
import { describe, expect, it } from "vitest";
import {
  SEED_CONCEPTS,
  SEED_QUESTIONS,
  SEED_STAGES,
} from "@/data/curriculum-data";

describe("DSA Path 19-topic curriculum integrity", () => {
  it("contains all 19 sequentially ordered roadmap topics with valid prerequisite DAG and subtopics", () => {
    expect(SEED_STAGES).toHaveLength(19);
    const stageSlugs = new Set(SEED_STAGES.map((s) => s.slug));
    expect(stageSlugs.size).toBe(19);

    const requiredTopicSlugs = [
      "fundamentals",
      "arrays",
      "strings",
      "hashing",
      "sorting",
      "binary-search",
      "linked-lists",
      "stacks",
      "queues",
      "recursion-backtracking",
      "trees",
      "heaps",
      "graphs",
      "disjoint-set-union",
      "greedy-algorithms",
      "dynamic-programming",
      "tries",
      "bit-manipulation",
      "advanced-topics",
    ];
    for (const slug of requiredTopicSlugs) {
      expect(stageSlugs.has(slug)).toBe(true);
    }

    SEED_STAGES.forEach((stage, idx) => {
      expect(stage.orderIndex).toBe(idx + 1);
      expect(stage.subtopics.length).toBeGreaterThanOrEqual(2);
      for (const prereqSlug of stage.prerequisiteSlugs) {
        expect(stageSlugs.has(prereqSlug)).toBe(true);
        const prereq = SEED_STAGES.find((s) => s.slug === prereqSlug)!;
        expect(prereq.orderIndex).toBeLessThan(stage.orderIndex);
      }
    });
  });

  it("contains 32 unique concepts covering every roadmap topic with Java lessons and worked examples", () => {
    expect(SEED_CONCEPTS).toHaveLength(32);
    const stageSlugs = new Set(SEED_STAGES.map((s) => s.slug));
    const conceptSlugs = new Set<string>();
    const coveredStages = new Set<string>();

    SEED_CONCEPTS.forEach((concept, idx) => {
      expect(concept.orderIndex).toBe(idx + 1);
      expect(stageSlugs.has(concept.stageSlug)).toBe(true);
      expect(conceptSlugs.has(concept.slug)).toBe(false);
      conceptSlugs.add(concept.slug);
      coveredStages.add(concept.stageSlug);

      expect(concept.category.trim().length).toBeGreaterThan(2);
      expect(concept.whyUseful.trim().length).toBeGreaterThan(20);
      expect(concept.walkthroughSteps.length).toBeGreaterThanOrEqual(2);
      expect(concept.workedExample.trace.length).toBeGreaterThanOrEqual(2);
      expect(concept.keyTakeaways.length).toBeGreaterThanOrEqual(2);
      expect(concept.commonPitfalls.length).toBeGreaterThanOrEqual(1);
      expect(concept.whenToUse.length).toBeGreaterThanOrEqual(1);
      expect(concept.diagramType.trim().length).toBeGreaterThan(1);
      expect(concept.codeSnippets.java.trim().length).toBeGreaterThan(20);
    });

    expect(coveredStages.size).toBe(19);
  });

  it("contains at least 150 (218) unique real LeetCode questions across all 19 topics & 32 concepts with valid links", () => {
    expect(SEED_QUESTIONS.length).toBeGreaterThanOrEqual(150);
    expect(SEED_QUESTIONS).toHaveLength(218);
    const stageSlugs = new Set(SEED_STAGES.map((s) => s.slug));
    const conceptSlugs = new Set(SEED_CONCEPTS.map((c) => c.slug));
    const seenSlugs = new Set<string>();
    const seenNumbers = new Set<number>();
    const seenTitles = new Set<string>();
    const coveredStages = new Set<string>();
    const coveredConcepts = new Set<string>();
    const foundationalConcepts = new Set<string>();

    SEED_QUESTIONS.forEach((q, idx) => {
      expect(q.orderIndex).toBe(idx + 1);
      expect(stageSlugs.has(q.stageSlug)).toBe(true);
      expect(conceptSlugs.has(q.conceptSlug)).toBe(true);
      expect(seenSlugs.has(q.slug)).toBe(false);
      expect(seenNumbers.has(q.leetcodeNumber)).toBe(false);
      expect(seenTitles.has(q.title.toLowerCase())).toBe(false);

      seenSlugs.add(q.slug);
      seenNumbers.add(q.leetcodeNumber);
      seenTitles.add(q.title.toLowerCase());
      coveredStages.add(q.stageSlug);
      coveredConcepts.add(q.conceptSlug);
      if (q.isFoundational) {
        foundationalConcepts.add(q.conceptSlug);
      }

      expect(q.leetcodeUrl).toMatch(/^https:\/\/leetcode\.com\/problems\/[a-z0-9-]+\/$/);
      expect(q.additionalPatterns.length).toBeGreaterThanOrEqual(1);
      expect(q.beginnerHint.length).toBeGreaterThan(15);
      expect(q.whyRecommended.length).toBeGreaterThan(15);
    });

    expect(coveredStages.size).toBe(19);
    expect(coveredConcepts.size).toBe(32);
    // All 32 concepts (including Fenwick Tree via Medium #1395) have a foundational starter
    expect(foundationalConcepts.size).toBe(32);
  });

  it("validates educational completeness, LeetCode URL canonical format, seed.sql parity, and strict RLS/atomic migrations", () => {
    const placeholderRegex = /\b(todo|tbd|lorem ipsum|placeholder|coming soon)\b/i;

    for (const c of SEED_CONCEPTS) {
      expect(c.timeComplexity).toMatch(/^O\(/);
      expect(c.spaceComplexity).toMatch(/^O\(/);
      const copy = [
        c.summary,
        c.overview,
        c.intuition,
        c.whyUseful,
        ...c.walkthroughSteps.map((s) => `${s.title} ${s.detail}`),
        ...c.commonPitfalls,
        ...c.whenToUse,
      ].join(" ");
      expect(copy).not.toMatch(placeholderRegex);
      expect(c.codeSnippets.java).toMatch(/\bclass\b/);
    }

    for (const q of SEED_QUESTIONS) {
      expect(q.leetcodeUrl).toBe(`https://leetcode.com/problems/${q.slug}/`);
    }

    const seedPath = path.resolve(process.cwd(), "supabase/seed.sql");
    const seedSql = fs.readFileSync(seedPath, "utf8");
    for (const s of SEED_STAGES) {
      expect(seedSql).toContain(`'${s.slug}'`);
    }
    for (const c of SEED_CONCEPTS) {
      expect(seedSql).toContain(`'${c.slug}'`);
    }
    for (const q of SEED_QUESTIONS) {
      expect(seedSql).toContain(q.leetcodeUrl);
    }

    const javaMigration = fs.readFileSync(
      path.resolve(
        process.cwd(),
        "supabase/migrations/20261219000010_switch_curriculum_to_java.sql"
      ),
      "utf8"
    );
    expect(javaMigration).toContain("set default 'java'");
    expect(javaMigration).toContain('"java":');

    const rlsMigration = fs.readFileSync(
      path.resolve(
        process.cwd(),
        "supabase/migrations/20261219000009_auth_rls_bookmarks_notes_onboarding.sql"
      ),
      "utf8"
    );
    expect(rlsMigration).toContain("enable row level security");
    expect(rlsMigration).toContain("to authenticated");
    expect(rlsMigration).toContain("public.is_admin()");
    expect(rlsMigration).toContain("(select auth.uid()) = user_id");
    expect(rlsMigration).toContain("prevent_profile_role_escalation");

    const atomicMigration = fs.readFileSync(
      path.resolve(
        process.cwd(),
        "supabase/migrations/20261220000012_atomic_saves_and_expanded_curriculum.sql"
      ),
      "utf8"
    );
    expect(atomicMigration).toContain("function public.save_concept_progress");
    expect(atomicMigration).toContain("function public.save_question_progress");
    expect(atomicMigration).toContain("security invoker");
    expect(atomicMigration).toContain("binary-tree-maximum-path-sum");
    expect(atomicMigration).toContain("burst-balloons");

    const expansionMigration = fs.readFileSync(
      path.resolve(
        process.cwd(),
        "supabase/migrations/20270101000013_expand_questions_218.sql"
      ),
      "utf8"
    );
    expect(expansionMigration).toContain("count-number-of-teams");
    expect(expansionMigration).toContain("reverse-pairs");
    expect(expansionMigration).toContain("number-of-ways-to-arrive-at-destination");
  });
});
