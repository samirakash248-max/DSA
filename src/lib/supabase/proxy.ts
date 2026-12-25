import { createServerClient } from "@supabase/ssr";
import { NextResponse, type NextRequest } from "next/server";
import { getSupabaseConfig } from "./config";

const PROTECTED_PREFIXES = ["/dashboard", "/progress", "/settings", "/onboarding"];
const AUTH_PAGES = ["/auth/signin", "/auth/signup"];
const MUTATING_METHODS = new Set(["POST", "PUT", "PATCH", "DELETE"]);

export function isCrossSiteApiMutation(request: NextRequest): boolean {
  const { pathname } = request.nextUrl;
  if (!pathname.startsWith("/api/") || !MUTATING_METHODS.has(request.method)) {
    return false;
  }

  const fetchSite = request.headers.get("sec-fetch-site");
  if (fetchSite === "cross-site") {
    return true;
  }

  const origin = request.headers.get("origin");
  if (origin) {
    try {
      const parsedOrigin = new URL(origin);
      const requestHost =
        (process.env.VERCEL === "1"
          ? request.headers.get("x-forwarded-host")
          : null) ||
        request.headers.get("host") ||
        request.nextUrl.host;
      if (parsedOrigin.host !== requestHost) {
        return true;
      }
    } catch {
      return true;
    }
  }

  return false;
}

export function isProtectedPathname(pathname: string): boolean {
  return PROTECTED_PREFIXES.some(
    (prefix) => pathname === prefix || pathname.startsWith(`${prefix}/`)
  );
}

export function isAuthPathname(pathname: string): boolean {
  return AUTH_PAGES.some(
    (prefix) => pathname === prefix || pathname.startsWith(`${prefix}/`)
  );
}

export async function updateSessionAndGuardRoutes(request: NextRequest) {
  if (isCrossSiteApiMutation(request)) {
    return NextResponse.json(
      { error: "Cross-site requests are forbidden.", code: "FORBIDDEN" },
      {
        status: 403,
        headers: {
          Vary: "Sec-Fetch-Dest, Sec-Fetch-Mode, Sec-Fetch-Site",
        },
      }
    );
  }

  let response = NextResponse.next({ request });
  if (request.nextUrl.pathname.startsWith("/api/")) {
    response.headers.set(
      "Vary",
      "Sec-Fetch-Dest, Sec-Fetch-Mode, Sec-Fetch-Site"
    );
  }

  const config = getSupabaseConfig();
  if (!config) {
    return response;
  }

  const supabase = createServerClient(config.url, config.anonKey, {
    cookies: {
      getAll() {
        return request.cookies.getAll();
      },
      setAll(cookiesToSet) {
        for (const { name, value } of cookiesToSet) {
          request.cookies.set(name, value);
        }
        response = NextResponse.next({ request });
        if (request.nextUrl.pathname.startsWith("/api/")) {
          response.headers.set(
            "Vary",
            "Sec-Fetch-Dest, Sec-Fetch-Mode, Sec-Fetch-Site"
          );
        }
        for (const { name, value, options } of cookiesToSet) {
          response.cookies.set(name, value, options);
        }
      },
    },
  });

  const {
    data: { user },
  } = await supabase.auth.getUser();

  const { pathname, search } = request.nextUrl;

  if (!user && isProtectedPathname(pathname)) {
    const redirectUrl = request.nextUrl.clone();
    redirectUrl.pathname = "/auth/signin";
    redirectUrl.searchParams.set("next", `${pathname}${search}`);
    return NextResponse.redirect(redirectUrl);
  }

  if (user && isAuthPathname(pathname)) {
    const redirectUrl = request.nextUrl.clone();
    redirectUrl.pathname = "/dashboard";
    redirectUrl.search = "";
    return NextResponse.redirect(redirectUrl);
  }

  return response;
}
