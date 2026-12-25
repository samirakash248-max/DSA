import type { ThemePreference } from "@/types/database";

const STORAGE_KEY = "color-scheme";

export function getSystemColorScheme(): "light" | "dark" {
  if (typeof window === "undefined") return "light";
  return window.matchMedia("(prefers-color-scheme: dark)").matches
    ? "dark"
    : "light";
}

export function getStoredThemeOverride(): "light" | "dark" | null {
  if (typeof window === "undefined") return null;
  try {
    const val = window.localStorage.getItem(STORAGE_KEY);
    if (val === "light" || val === "dark") return val;
    return null;
  } catch {
    return null;
  }
}

export function getThemePreference(): ThemePreference {
  return getStoredThemeOverride() ?? "system";
}

export function getRenderedColorScheme(): "light" | "dark" {
  return getStoredThemeOverride() ?? getSystemColorScheme();
}

export function syncMetaColorScheme(value: "light" | "dark" | "light dark"): void {
  if (typeof document === "undefined") return;
  const metas = document.querySelectorAll<HTMLMetaElement>(
    'meta[name="color-scheme"]'
  );
  if (metas.length === 0) {
    const meta = document.createElement("meta");
    meta.name = "color-scheme";
    meta.content = value;
    document.head.appendChild(meta);
    return;
  }
  const primary = metas[0];
  if (primary.content !== value) {
    primary.content = value;
  }
  for (let i = 1; i < metas.length; i += 1) {
    metas[i].remove();
  }
}

export function applyThemePreference(preference: ThemePreference): void {
  if (typeof window === "undefined") return;
  try {
    if (preference === "system") {
      window.localStorage.removeItem(STORAGE_KEY);
    } else {
      window.localStorage.setItem(STORAGE_KEY, preference);
    }
  } catch {
    // Still apply to the DOM even if storage is blocked
  }

  syncMetaColorScheme(preference === "system" ? "light dark" : preference);
}

/**
 * Two-state toggle rule:
 * 1. Target = opposite of currently rendered scheme.
 * 2. If target matches system preference, remove stored value ("light dark")
 *    so OS changes continue to apply naturally.
 * 3. Otherwise persist explicit override ("light" or "dark").
 */
export function toggleTwoStateColorScheme(): "light" | "dark" {
  const rendered = getRenderedColorScheme();
  const target: "light" | "dark" = rendered === "dark" ? "light" : "dark";
  const system = getSystemColorScheme();

  if (target === system) {
    applyThemePreference("system");
  } else {
    applyThemePreference(target);
  }
  return target;
}
