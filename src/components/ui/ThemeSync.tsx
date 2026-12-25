"use client";

import { useEffect } from "react";
import { applyThemePreference } from "@/lib/theme";
import type { ThemePreference } from "@/types/database";

export function ThemeSync({
  preference,
}: {
  preference: ThemePreference | null | undefined;
}) {
  useEffect(() => {
    if (!preference) return;
    applyThemePreference(preference);
  }, [preference]);

  return null;
}
