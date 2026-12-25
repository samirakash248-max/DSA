export interface TutorQuotaStatus {
  allowed: boolean;
  limit: number;
  remaining: number;
  used: number;
  windowMinutes: number;
  resetAtIso: string;
  retryAfterSeconds: number;
}

interface QuotaBucket {
  timestamps: number[];
}

const buckets = new Map<string, QuotaBucket>();
const MAX_BUCKETS = 2000;

function pruneExpired(
  nowMs: number,
  windowMs: number
): void {
  if (buckets.size <= MAX_BUCKETS) return;
  for (const [key, bucket] of buckets.entries()) {
    const active = bucket.timestamps.filter((t) => nowMs - t < windowMs);
    if (active.length === 0) {
      buckets.delete(key);
    } else {
      bucket.timestamps = active;
    }
  }
}

function buildStatus(
  activeTimestamps: number[],
  nowMs: number,
  limit: number,
  windowMinutes: number,
  allowed: boolean
): TutorQuotaStatus {
  const windowMs = windowMinutes * 60_000;
  const oldest = activeTimestamps[0] ?? nowMs;
  const resetAtMs = oldest + windowMs;
  const retryAfterSeconds = allowed
    ? 0
    : Math.max(1, Math.ceil((resetAtMs - nowMs) / 1000));

  return {
    allowed,
    limit,
    remaining: Math.max(0, limit - activeTimestamps.length),
    used: activeTimestamps.length,
    windowMinutes,
    resetAtIso: new Date(resetAtMs).toISOString(),
    retryAfterSeconds,
  };
}

export function getTutorQuotaStatus(
  key: string,
  limit: number,
  windowMinutes: number,
  nowMs = Date.now()
): TutorQuotaStatus {
  const windowMs = windowMinutes * 60_000;
  const bucket = buckets.get(key);
  const active = bucket
    ? bucket.timestamps.filter((t) => nowMs - t < windowMs)
    : [];

  if (bucket) {
    if (active.length === 0) {
      buckets.delete(key);
    } else {
      bucket.timestamps = active;
    }
  }

  return buildStatus(
    active,
    nowMs,
    limit,
    windowMinutes,
    active.length < limit
  );
}

export function consumeTutorQuota(
  key: string,
  limit: number,
  windowMinutes: number,
  nowMs = Date.now()
): TutorQuotaStatus {
  const windowMs = windowMinutes * 60_000;
  pruneExpired(nowMs, windowMs);

  const existing = buckets.get(key);
  const active = existing
    ? existing.timestamps.filter((t) => nowMs - t < windowMs)
    : [];

  if (active.length >= limit) {
    buckets.set(key, { timestamps: active });
    return buildStatus(active, nowMs, limit, windowMinutes, false);
  }

  const next = [...active, nowMs];
  buckets.set(key, { timestamps: next });
  return buildStatus(next, nowMs, limit, windowMinutes, true);
}

export function resetAllTutorQuotas(): void {
  buckets.clear();
}
