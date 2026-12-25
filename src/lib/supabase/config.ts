export interface SupabaseConfig {
  url: string;
  anonKey: string;
}

const PLACEHOLDER_URLS = new Set([
  "",
  "https://your-project-ref.supabase.co",
  "https://example.supabase.co",
]);

const PLACEHOLDER_KEYS = new Set(["", "your-supabase-anon-key"]);

export function getSupabaseConfig(): SupabaseConfig | null {
  const url = process.env.NEXT_PUBLIC_SUPABASE_URL?.trim() ?? "";
  const anonKey = process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY?.trim() ?? "";

  if (PLACEHOLDER_URLS.has(url) || PLACEHOLDER_KEYS.has(anonKey)) {
    return null;
  }

  try {
    const parsed = new URL(url);
    if (parsed.protocol !== "https:" && parsed.protocol !== "http:") {
      return null;
    }
  } catch {
    return null;
  }

  return { url, anonKey };
}

export function isSupabaseConfigured(): boolean {
  return getSupabaseConfig() !== null;
}

export function getSiteUrl(): string {
  const configured = process.env.NEXT_PUBLIC_SITE_URL?.trim();
  if (configured) {
    return configured.replace(/\/+$/, "");
  }
  if (process.env.VERCEL_URL) {
    return `https://${process.env.VERCEL_URL}`;
  }
  return "http://localhost:3000";
}
