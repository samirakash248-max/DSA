const MS_PER_DAY = 86_400_000;

export function parseIsoDateToDayNumber(isoDate: string): number | null {
  const match = /^(\d{4})-(\d{2})-(\d{2})$/.exec(isoDate.trim());
  if (!match) return null;
  const year = Number(match[1]);
  const month = Number(match[2]);
  const day = Number(match[3]);
  const utc = Date.UTC(year, month - 1, day);
  const check = new Date(utc);
  if (
    check.getUTCFullYear() !== year ||
    check.getUTCMonth() !== month - 1 ||
    check.getUTCDate() !== day
  ) {
    return null;
  }
  return Math.floor(utc / MS_PER_DAY);
}

export function dayNumberToIsoDate(dayNum: number): string {
  return new Date(dayNum * MS_PER_DAY).toISOString().slice(0, 10);
}

export function getTodayIsoDate(now: Date = new Date()): string {
  return now.toISOString().slice(0, 10);
}

export interface StreakResult {
  currentStreak: number;
  longestStreak: number;
  lastStudyDate: string | null;
}

/**
 * Calculates current and longest daily study streaks from activity dates.
 * Current streak stays active if the user studied today or yesterday.
 */
export function calculateStudyStreak(
  activityDates: string[],
  todayIso: string = getTodayIsoDate()
): StreakResult {
  const todayDay = parseIsoDateToDayNumber(todayIso);
  if (todayDay === null) {
    throw new Error(`Invalid todayIso date: ${todayIso}`);
  }

  const uniqueDays = Array.from(
    new Set(
      activityDates
        .map(parseIsoDateToDayNumber)
        .filter((d): d is number => d !== null && d <= todayDay)
    )
  ).sort((a, b) => b - a);

  if (uniqueDays.length === 0) {
    return {
      currentStreak: 0,
      longestStreak: 0,
      lastStudyDate: null,
    };
  }

  const lastStudyDay = uniqueDays[0];
  const lastStudyDate = dayNumberToIsoDate(lastStudyDay);

  // Longest streak across all study history
  let longestStreak = 1;
  let runningStreak = 1;
  for (let i = 1; i < uniqueDays.length; i++) {
    if (uniqueDays[i - 1] - uniqueDays[i] === 1) {
      runningStreak += 1;
      if (runningStreak > longestStreak) {
        longestStreak = runningStreak;
      }
    } else {
      runningStreak = 1;
    }
  }

  // Current streak is active only if user studied today or yesterday
  let currentStreak = 0;
  if (todayDay - lastStudyDay <= 1) {
    currentStreak = 1;
    for (let i = 1; i < uniqueDays.length; i++) {
      if (uniqueDays[i - 1] - uniqueDays[i] === 1) {
        currentStreak += 1;
      } else {
        break;
      }
    }
  }

  return {
    currentStreak,
    longestStreak,
    lastStudyDate,
  };
}
