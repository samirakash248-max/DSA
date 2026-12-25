import { z } from "zod";
import { getAiTutorConfig, type AiTutorProvider } from "@/lib/ai/config";
import { buildTutorPromptPayload, resolveTutorTarget } from "@/lib/ai/prompts";
import {
  consumeTutorQuota,
  type TutorQuotaStatus,
} from "@/lib/ai/rate-limiter";
import type { TutorAction, TutorRequestInput } from "@/lib/domain/validators";

export interface TutorQuizQuestion {
  question: string;
  options: string[];
  correctIndex: number;
  explanation: string;
}

const tutorQuizPayloadSchema = z.object({
  questions: z
    .array(
      z.object({
        question: z.string().trim().min(5),
        options: z.array(z.string().trim().min(1)).length(4),
        correctIndex: z.number().int().min(0).max(3),
        explanation: z.string().trim().min(5),
      })
    )
    .min(1)
    .max(5),
});

export class TutorServiceError extends Error {
  readonly code:
    | "AI_NOT_CONFIGURED"
    | "UNAUTHORIZED"
    | "NOT_FOUND"
    | "VALIDATION_ERROR"
    | "RATE_LIMITED"
    | "PROVIDER_ERROR"
    | "TIMEOUT";
  readonly status: number;
  readonly retryAfterSeconds?: number;

  constructor(
    code: TutorServiceError["code"],
    message: string,
    status: number,
    retryAfterSeconds?: number
  ) {
    super(message);
    this.code = code;
    this.status = status;
    this.retryAfterSeconds = retryAfterSeconds;
  }
}

export interface TutorResponsePayload {
  action: TutorAction;
  hintLevel: number | null;
  contextType: "concept" | "question";
  targetSlug: string;
  targetTitle: string;
  reply: string;
  quiz: TutorQuizQuestion[] | null;
  provider: AiTutorProvider;
  model: string;
  quota: TutorQuotaStatus;
}

function stripJsonCodeFences(raw: string): string {
  const trimmed = raw.trim();
  const match = trimmed.match(/^```(?:json)?\s*([\s\S]*?)\s*```$/i);
  return match ? match[1].trim() : trimmed;
}

export function parseTutorQuizJson(rawText: string): TutorQuizQuestion[] {
  const cleaned = stripJsonCodeFences(rawText);
  let parsedJson: unknown;
  try {
    parsedJson = JSON.parse(cleaned);
  } catch {
    throw new TutorServiceError(
      "PROVIDER_ERROR",
      "The AI Tutor returned an unexpected quiz format. Please try generating the quiz again.",
      502
    );
  }

  const validated = tutorQuizPayloadSchema.safeParse(parsedJson);
  if (!validated.success) {
    throw new TutorServiceError(
      "PROVIDER_ERROR",
      "Generated practice quiz was incomplete. Please try again.",
      502
    );
  }
  return validated.data.questions;
}

async function callGeminiProvider(params: {
  apiKey: string;
  model: string;
  systemPrompt: string;
  userPrompt: string;
  expectJsonQuiz: boolean;
}): Promise<string> {
  const url = `https://generativelanguage.googleapis.com/v1beta/models/${encodeURIComponent(
    params.model
  )}:generateContent`;

  const response = await fetch(url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      "x-goog-api-key": params.apiKey,
    },
    body: JSON.stringify({
      system_instruction: {
        parts: [{ text: params.systemPrompt }],
      },
      contents: [
        {
          role: "user",
          parts: [{ text: params.userPrompt }],
        },
      ],
      generationConfig: {
        temperature: 0.4,
        maxOutputTokens: 750,
        ...(params.expectJsonQuiz ? { responseMimeType: "application/json" } : {}),
      },
    }),
    signal: AbortSignal.timeout(20_000),
  });

  if (response.status === 429) {
    throw new TutorServiceError(
      "RATE_LIMITED",
      "The AI provider rate limit was temporarily reached. Please wait a moment and try again.",
      429,
      30
    );
  }

  if (!response.ok) {
    throw new TutorServiceError(
      "PROVIDER_ERROR",
      "Unable to reach the configured Gemini AI Tutor right now. Verify your server API key and model name.",
      502
    );
  }

  const data = (await response.json()) as {
    candidates?: Array<{
      content?: { parts?: Array<{ text?: string }> };
    }>;
  };
  const text =
    data.candidates?.[0]?.content?.parts
      ?.map((p) => p.text ?? "")
      .join("")
      .trim() ?? "";

  if (!text) {
    throw new TutorServiceError(
      "PROVIDER_ERROR",
      "The AI Tutor returned an empty response. Please try again.",
      502
    );
  }
  return text;
}

async function callOpenAiProvider(params: {
  apiKey: string;
  model: string;
  baseUrl: string | null;
  systemPrompt: string;
  userPrompt: string;
  expectJsonQuiz: boolean;
}): Promise<string> {
  const endpointBase = (params.baseUrl || "https://api.openai.com/v1").replace(
    /\/+$/,
    ""
  );
  const url = `${endpointBase}/chat/completions`;

  const response = await fetch(url, {
    method: "POST",
    headers: {
      "Content-Type": "application/json",
      Authorization: `Bearer ${params.apiKey}`,
    },
    body: JSON.stringify({
      model: params.model,
      temperature: 0.4,
      max_tokens: 750,
      ...(params.expectJsonQuiz
        ? { response_format: { type: "json_object" } }
        : {}),
      messages: [
        { role: "system", content: params.systemPrompt },
        { role: "user", content: params.userPrompt },
      ],
    }),
    signal: AbortSignal.timeout(20_000),
  });

  if (response.status === 429) {
    throw new TutorServiceError(
      "RATE_LIMITED",
      "The AI provider rate limit was temporarily reached. Please wait a moment and try again.",
      429,
      30
    );
  }

  if (!response.ok) {
    throw new TutorServiceError(
      "PROVIDER_ERROR",
      "Unable to reach the configured OpenAI Tutor right now. Verify your server API key and model name.",
      502
    );
  }

  const data = (await response.json()) as {
    choices?: Array<{
      message?: { content?: string | null };
    }>;
  };
  const text = data.choices?.[0]?.message?.content?.trim() ?? "";
  if (!text) {
    throw new TutorServiceError(
      "PROVIDER_ERROR",
      "The AI Tutor returned an empty response. Please try again.",
      502
    );
  }
  return text;
}

export async function generateTutorResponse(
  input: TutorRequestInput,
  requesterKey: string
): Promise<TutorResponsePayload> {
  const config = getAiTutorConfig();
  if (!config.configured || !config.provider || !config.apiKey) {
    throw new TutorServiceError(
      "AI_NOT_CONFIGURED",
      "AI Tutor is disabled because no server API key (GEMINI_API_KEY or OPENAI_API_KEY) is configured.",
      503
    );
  }

  const target = resolveTutorTarget(input.contextType, input.targetSlug);
  if (!target) {
    throw new TutorServiceError(
      "NOT_FOUND",
      "Referenced concept or question was not found in the DSA Path curriculum.",
      404
    );
  }

  const quota = consumeTutorQuota(
    requesterKey,
    config.rateLimitMax,
    config.rateLimitWindowMinutes
  );

  if (!quota.allowed) {
    throw new TutorServiceError(
      "RATE_LIMITED",
      `AI Tutor usage limit reached (${quota.limit} requests per ${quota.windowMinutes} minutes). Please try again later.`,
      429,
      quota.retryAfterSeconds
    );
  }

  const { systemPrompt, userPrompt, expectJsonQuiz } = buildTutorPromptPayload(
    target,
    input
  );

  let rawOutput: string;
  try {
    if (config.provider === "gemini") {
      rawOutput = await callGeminiProvider({
        apiKey: config.apiKey,
        model: config.model,
        systemPrompt,
        userPrompt,
        expectJsonQuiz,
      });
    } else {
      rawOutput = await callOpenAiProvider({
        apiKey: config.apiKey,
        model: config.model,
        baseUrl: config.baseUrl,
        systemPrompt,
        userPrompt,
        expectJsonQuiz,
      });
    }
  } catch (err) {
    if (err instanceof TutorServiceError) {
      throw err;
    }
    if (
      err instanceof Error &&
      (err.name === "TimeoutError" || err.name === "AbortError")
    ) {
      throw new TutorServiceError(
        "TIMEOUT",
        "The AI Tutor took too long to respond. Please try a shorter request or try again in a moment.",
        504
      );
    }
    throw new TutorServiceError(
      "PROVIDER_ERROR",
      "Unable to reach the AI Tutor service right now. Please try again later.",
      502
    );
  }

  const quiz = expectJsonQuiz ? parseTutorQuizJson(rawOutput) : null;
  const reply = quiz
    ? `Generated a ${quiz.length}-question practice check for ${target.targetTitle}.`
    : rawOutput;

  return {
    action: input.action,
    hintLevel: input.action === "hint" ? input.hintLevel ?? 1 : null,
    contextType: target.contextType,
    targetSlug: target.targetSlug,
    targetTitle: target.targetTitle,
    reply,
    quiz,
    provider: config.provider,
    model: config.model,
    quota,
  };
}
