export type AiTutorProvider = "gemini" | "openai";

export interface AiTutorConfig {
  configured: boolean;
  provider: AiTutorProvider | null;
  apiKey: string | null;
  model: string;
  baseUrl: string | null;
  rateLimitMax: number;
  rateLimitWindowMinutes: number;
}

const PLACEHOLDER_API_KEYS = new Set([
  "",
  "your-openai-api-key",
  "your-gemini-api-key",
  "sk-...",
  "replace-me",
]);

function isRealSecret(value: string | undefined): string | null {
  const trimmed = value?.trim() ?? "";
  if (!trimmed || PLACEHOLDER_API_KEYS.has(trimmed)) {
    return null;
  }
  return trimmed;
}

function parsePositiveInt(
  raw: string | undefined,
  fallback: number,
  min: number,
  max: number
): number {
  const parsed = Number(raw);
  if (!Number.isFinite(parsed)) return fallback;
  const intVal = Math.trunc(parsed);
  if (intVal < min || intVal > max) return fallback;
  return intVal;
}

function sanitizeOpenAiBaseUrl(raw: string | undefined): string | null {
  const trimmed = raw?.trim() ?? "";
  if (!trimmed) return null;
  try {
    const parsed = new URL(trimmed);
    const isLocalHttp =
      parsed.protocol === "http:" &&
      process.env.NODE_ENV !== "production" &&
      (parsed.hostname === "localhost" || parsed.hostname === "127.0.0.1");
    if (parsed.protocol !== "https:" && !isLocalHttp) {
      return null;
    }
    return parsed.toString().replace(/\/+$/, "");
  } catch {
    return null;
  }
}

/**
 * Reads AI Tutor configuration strictly from server-side environment variables.
 * Never reads or exposes NEXT_PUBLIC_* API keys.
 */
export function getAiTutorConfig(): AiTutorConfig {
  const openAiKey = isRealSecret(process.env.OPENAI_API_KEY);
  const geminiKey = isRealSecret(process.env.GEMINI_API_KEY);
  const preferredProvider = process.env.DSA_TUTOR_PROVIDER?.trim().toLowerCase();

  let provider: AiTutorProvider | null = null;
  let apiKey: string | null = null;

  if (preferredProvider === "openai" && openAiKey) {
    provider = "openai";
    apiKey = openAiKey;
  } else if (preferredProvider === "gemini" && geminiKey) {
    provider = "gemini";
    apiKey = geminiKey;
  } else if (geminiKey) {
    provider = "gemini";
    apiKey = geminiKey;
  } else if (openAiKey) {
    provider = "openai";
    apiKey = openAiKey;
  }

  const defaultModel =
    provider === "openai" ? "gpt-4o-mini" : "gemini-2.5-flash";

  const rateLimitMax = parsePositiveInt(
    process.env.DSA_TUTOR_RATE_LIMIT_MAX,
    15,
    1,
    500
  );
  const rateLimitWindowMinutes = parsePositiveInt(
    process.env.DSA_TUTOR_RATE_LIMIT_WINDOW_MINUTES,
    60,
    1,
    1440
  );

  return {
    configured: Boolean(provider && apiKey),
    provider,
    apiKey,
    model: process.env.DSA_TUTOR_MODEL?.trim() || defaultModel,
    baseUrl: sanitizeOpenAiBaseUrl(process.env.OPENAI_BASE_URL),
    rateLimitMax,
    rateLimitWindowMinutes,
  };
}
