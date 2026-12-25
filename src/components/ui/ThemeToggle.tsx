"use client";

import { useEffect } from "react";
import { Moon, Sun } from "lucide-react";
import {
  getStoredThemeOverride,
  syncMetaColorScheme,
  toggleTwoStateColorScheme,
} from "@/lib/theme";

export function ThemeToggle() {
  useEffect(() => {
    const handleStorage = (event: StorageEvent) => {
      if (event.key !== "color-scheme") return;
      const override = getStoredThemeOverride();
      syncMetaColorScheme(override ?? "light dark");
    };

    window.addEventListener("storage", handleStorage);
    return () => window.removeEventListener("storage", handleStorage);
  }, []);

  return (
    <button
      type="button"
      onClick={() => toggleTwoStateColorScheme()}
      className="inline-flex min-h-10 min-w-10 items-center justify-center gap-2 rounded-lg border border-line bg-surface px-3 text-sm font-medium text-ink-secondary transition-colors hover:bg-elevated hover:text-ink cursor-pointer"
    >
      <span className="theme-indicator-light items-center gap-1.5">
        <Moon className="h-4 w-4" aria-hidden="true" />
        <span className="hidden sm:inline">Dark</span>
        <span className="visually-hidden">Switch to dark theme</span>
      </span>
      <span className="theme-indicator-dark items-center gap-1.5">
        <Sun className="h-4 w-4" aria-hidden="true" />
        <span className="hidden sm:inline">Light</span>
        <span className="visually-hidden">Switch to light theme</span>
      </span>
    </button>
  );
}
