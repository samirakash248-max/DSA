import { jsonError, jsonOk } from "@/lib/api/responses";
import { getRoadmapPayload } from "@/lib/services/dsa-service";

export async function GET(request: Request) {
  try {
    const url = new URL(request.url);
    const stageSlug = url.searchParams.get("stage")?.trim() ?? "";
    const conceptSlug = url.searchParams.get("concept")?.trim() ?? "";
    const difficulty = url.searchParams.get("difficulty")?.trim() ?? "";
    const status = url.searchParams.get("status")?.trim() ?? "";
    const orderFilter = url.searchParams.get("order")?.trim() ?? "recommended";
    const bookmarked = url.searchParams.get("bookmarked") === "true";
    const query = url.searchParams.get("q")?.trim().toLowerCase() ?? "";

    const payload = await getRoadmapPayload();
    let entries = payload.recommendedQuestions;

    if (orderFilter === "sequence") {
      entries = [...entries].sort(
        (a, b) => a.question.order_index - b.question.order_index
      );
    } else if (orderFilter === "understood") {
      entries = entries.filter(
        (e) =>
          e.bucket === "understood_foundational" ||
          e.bucket === "understood_next_pattern"
      );
    } else if (orderFilter === "foundational") {
      entries = entries.filter((e) => e.question.is_foundational);
    } else if (orderFilter === "next_pattern") {
      entries = entries.filter(
        (e) =>
          e.bucket === "understood_next_pattern" ||
          e.bucket === "next_pattern_intro"
      );
    } else if (orderFilter === "revision") {
      entries = entries.filter((e) => e.needsRevision);
    } else if (orderFilter === "early") {
      entries = entries.filter((e) => e.question.order_index <= 55);
    } else if (orderFilter === "core") {
      entries = entries.filter(
        (e) => e.question.order_index >= 56 && e.question.order_index <= 112
      );
    } else if (orderFilter === "advanced") {
      entries = entries.filter((e) => e.question.order_index >= 113);
    }

    if (stageSlug && stageSlug !== "all") {
      entries = entries.filter((e) => e.question.stageSlug === stageSlug);
    }
    if (conceptSlug && conceptSlug !== "all") {
      entries = entries.filter((e) => e.question.conceptSlug === conceptSlug);
    }
    if (difficulty && difficulty !== "all") {
      entries = entries.filter((e) => e.question.difficulty === difficulty);
    }
    if (status && status !== "all") {
      if (status === "incomplete") {
        entries = entries.filter((e) => e.question.progress.status !== "solved");
      } else if (status === "needs_revision") {
        entries = entries.filter((e) => e.needsRevision);
      } else {
        entries = entries.filter((e) => e.question.progress.status === status);
      }
    }
    if (bookmarked) {
      entries = entries.filter((e) => e.question.progress.bookmarked);
    }
    if (query) {
      entries = entries.filter((e) => {
        const q = e.question;
        return (
          q.title.toLowerCase().includes(query) ||
          q.pattern_name.toLowerCase().includes(query) ||
          (q.conceptTitle?.toLowerCase().includes(query) ?? false) ||
          q.additional_patterns.some((p) => p.toLowerCase().includes(query)) ||
          String(q.leetcode_number).includes(query) ||
          q.tags.some((t) => t.toLowerCase().includes(query))
        );
      });
    }

    const questions = entries.map((e) => ({
      ...e.question,
      recommendation: {
        bucket: e.bucket,
        priorityRank: e.priorityRank,
        priorityLabel: e.priorityLabel,
        priorityReason: e.priorityReason,
        conceptUnderstood: e.conceptUnderstood,
        needsRevision: e.needsRevision,
      },
    }));

    return jsonOk({
      configured: payload.configured,
      authenticated: payload.authenticated,
      questions,
      summary: {
        total: payload.recommendedQuestions.length,
        solved: payload.analytics.solvedQuestions,
        readyFromUnderstood: payload.recommendedQuestions.filter(
          (e) =>
            e.bucket === "understood_foundational" ||
            e.bucket === "understood_next_pattern"
        ).length,
        foundationalCount: payload.recommendedQuestions.filter(
          (e) => e.question.is_foundational
        ).length,
        needsRevisionCount: payload.recommendedQuestions.filter(
          (e) => e.needsRevision
        ).length,
      },
    });
  } catch (error) {
    return jsonError(error, "Failed to load recommended questions.");
  }
}
