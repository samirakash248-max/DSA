const INTERNAL_BASE = "https://internal.local";

/**
 * Validates user-supplied post-auth redirect paths so only safe, relative
 * same-origin paths are accepted (blocking //host, /\host, control chars,
 * protocol schemes, and backslash browser normalization bypasses).
 */
export function sanitizeRedirectPath(
  raw: string | null | undefined,
  fallback = "/dashboard"
): string {
  if (!raw) return fallback;
  const candidate = raw.trim();
  if (
    !candidate.startsWith("/") ||
    candidate.startsWith("//") ||
    candidate.includes("\\") ||
    /[\u0000-\u001f\u007f]/.test(candidate)
  ) {
    return fallback;
  }

  try {
    const decoded = decodeURIComponent(candidate);
    if (
      !decoded.startsWith("/") ||
      decoded.startsWith("//") ||
      decoded.includes("\\") ||
      /[\u0000-\u001f\u007f]/.test(decoded)
    ) {
      return fallback;
    }

    const parsed = new URL(candidate, INTERNAL_BASE);
    if (parsed.origin !== INTERNAL_BASE) {
      return fallback;
    }
    return `${parsed.pathname}${parsed.search}${parsed.hash}`;
  } catch {
    return fallback;
  }
}
