"use client";

import Link from "next/link";
import { usePathname, useRouter } from "next/navigation";
import { useState, useSyncExternalStore, type ReactNode } from "react";
import {
  BarChart3,
  BookOpen,
  Compass,
  Flame,
  LayoutDashboard,
  ListChecks,
  LogIn,
  LogOut,
  Map as MapIcon,
  Menu,
  PanelLeftClose,
  PanelLeftOpen,
  Settings,
  UserPlus,
} from "lucide-react";
import { ModalDialog } from "@/components/ui/ModalDialog";
import { ThemeSync } from "@/components/ui/ThemeSync";
import { ThemeToggle } from "@/components/ui/ThemeToggle";
import { createSupabaseBrowserClient } from "@/lib/supabase/client";
import type { ProfileRow } from "@/types/database";

interface NavItem {
  href: string;
  label: string;
  icon: typeof LayoutDashboard;
  matchPrefix?: string;
}

const NAV_ITEMS: NavItem[] = [
  { href: "/dashboard", label: "Dashboard", icon: LayoutDashboard },
  { href: "/roadmap", label: "DSA Roadmap", icon: MapIcon },
  {
    href: "/concepts",
    label: "Concepts Library",
    icon: BookOpen,
    matchPrefix: "/concepts",
  },
  {
    href: "/questions",
    label: "Recommended Questions",
    icon: ListChecks,
  },
  { href: "/progress", label: "My Progress", icon: BarChart3 },
  { href: "/settings", label: "Profile & Settings", icon: Settings },
];

const SIDEBAR_STORAGE_KEY = "dsa-sidebar-collapsed";
const sidebarListeners = new Set<() => void>();

function subscribeSidebarState(listener: () => void) {
  sidebarListeners.add(listener);
  if (typeof window !== "undefined") {
    const onStorage = (e: StorageEvent) => {
      if (e.key === SIDEBAR_STORAGE_KEY) listener();
    };
    window.addEventListener("storage", onStorage);
    return () => {
      sidebarListeners.delete(listener);
      window.removeEventListener("storage", onStorage);
    };
  }
  return () => {
    sidebarListeners.delete(listener);
  };
}

function getSidebarCollapsedSnapshot(): boolean {
  if (typeof window === "undefined") return false;
  try {
    return window.localStorage.getItem(SIDEBAR_STORAGE_KEY) === "true";
  } catch {
    return false;
  }
}

function toggleSidebarCollapsedPreference() {
  if (typeof window === "undefined") return;
  const next = !getSidebarCollapsedSnapshot();
  try {
    window.localStorage.setItem(SIDEBAR_STORAGE_KEY, String(next));
  } catch {
    // Ignore storage quota errors cleanly
  }
  for (const listener of sidebarListeners) {
    listener();
  }
}

interface AppShellProps {
  children: ReactNode;
  authenticated: boolean;
  userEmail?: string | null;
  profile?: ProfileRow | null;
  pageTitle?: string;
}

function isRouteActive(pathname: string, item: NavItem): boolean {
  if (item.matchPrefix) {
    return (
      pathname === item.matchPrefix ||
      pathname.startsWith(`${item.matchPrefix}/`)
    );
  }
  return pathname === item.href || pathname.startsWith(`${item.href}/`);
}

export function AppShell({
  children,
  authenticated,
  userEmail,
  profile,
  pageTitle,
}: AppShellProps) {
  const pathname = usePathname();
  const router = useRouter();
  const [mobileMenuOpen, setMobileMenuOpen] = useState(false);
  const [signingOut, setSigningOut] = useState(false);

  const sidebarCollapsed = useSyncExternalStore(
    subscribeSidebarState,
    getSidebarCollapsedSnapshot,
    () => false
  );

  async function handleSignOut() {
    setSigningOut(true);
    try {
      const supabase = createSupabaseBrowserClient();
      await supabase?.auth.signOut();
      await fetch("/api/auth/signout", { method: "POST" });
      router.push("/auth/signin");
      router.refresh();
    } finally {
      setSigningOut(false);
    }
  }

  function renderNavLinks(opts?: { collapsed?: boolean; onNavigate?: () => void }) {
    const isCollapsed = Boolean(opts?.collapsed);
    return (
      <ul className="space-y-1">
        {NAV_ITEMS.map((item) => {
          const active = isRouteActive(pathname, item);
          const Icon = item.icon;
          return (
            <li key={item.href}>
              <Link
                href={item.href}
                onClick={opts?.onNavigate}
                title={isCollapsed ? item.label : undefined}
                aria-current={active ? "page" : undefined}
                className={`group relative flex min-h-11 items-center rounded-lg py-2 text-sm font-medium transition-colors ${
                  isCollapsed ? "justify-center px-2" : "gap-3 px-3"
                } ${
                  active
                    ? "dsa-nav-active bg-brand-soft text-brand font-semibold"
                    : "text-ink-secondary hover:bg-elevated hover:text-ink"
                }`}
              >
                {active && !isCollapsed ? (
                  <span
                    aria-hidden="true"
                    className="absolute inset-y-2 start-0 w-1 rounded-e-full bg-brand"
                  />
                ) : null}
                <Icon
                  className={`h-4 w-4 shrink-0 ${
                    active ? "text-brand" : "text-ink-muted group-hover:text-ink"
                  }`}
                  aria-hidden="true"
                />
                <span
                  className={
                    isCollapsed ? "visually-hidden" : "truncate whitespace-nowrap"
                  }
                >
                  {item.label}
                </span>
              </Link>
            </li>
          );
        })}
      </ul>
    );
  }

  function renderAccountBlock(opts?: { collapsed?: boolean; onNavigate?: () => void }) {
    const isCollapsed = Boolean(opts?.collapsed);

    if (authenticated) {
      const displayName =
        profile?.full_name?.trim() || userEmail?.split("@")[0] || "Learner";
      return (
        <div className="border-t border-line pt-4">
          <div
            className={`mb-3 flex items-center ${
              isCollapsed ? "justify-center px-0" : "gap-3 px-2"
            }`}
          >
            <div
              aria-hidden="true"
              title={isCollapsed ? displayName : undefined}
              className="flex h-9 w-9 shrink-0 items-center justify-center rounded-full bg-brand text-xs font-bold text-brand-ink"
            >
              {displayName.slice(0, 2).toUpperCase()}
            </div>
            {!isCollapsed ? (
              <div className="min-w-0">
                <p className="truncate text-sm font-semibold text-ink">
                  {displayName}
                </p>
                {userEmail ? (
                  <p className="truncate text-xs text-ink-muted">{userEmail}</p>
                ) : null}
              </div>
            ) : null}
          </div>
          <button
            type="button"
            onClick={handleSignOut}
            disabled={signingOut}
            title={isCollapsed ? "Sign out" : undefined}
            aria-label={isCollapsed ? "Sign out" : undefined}
            className={`flex min-h-11 w-full items-center rounded-lg border border-line bg-surface text-sm font-medium text-ink-secondary transition-colors hover:bg-elevated hover:text-ink disabled:opacity-60 cursor-pointer ${
              isCollapsed ? "justify-center px-2" : "gap-2.5 px-3"
            }`}
          >
            <LogOut className="h-4 w-4 shrink-0" aria-hidden="true" />
            <span className={isCollapsed ? "visually-hidden" : ""}>
              {signingOut ? "Signing out..." : "Sign out"}
            </span>
          </button>
        </div>
      );
    }

    return (
      <div className="space-y-2 border-t border-line pt-4">
        <Link
          href="/auth/signin"
          onClick={opts?.onNavigate}
          title={isCollapsed ? "Sign in" : undefined}
          className={`flex min-h-11 w-full items-center justify-center rounded-lg border border-line bg-surface text-sm font-semibold text-ink hover:bg-elevated ${
            isCollapsed ? "px-2" : "gap-2 px-3"
          }`}
        >
          <LogIn className="h-4 w-4 shrink-0" aria-hidden="true" />
          <span className={isCollapsed ? "visually-hidden" : ""}>Sign in</span>
        </Link>
        {!isCollapsed ? (
          <Link
            href="/auth/signup"
            onClick={opts?.onNavigate}
            className="flex min-h-11 w-full items-center justify-center gap-2 rounded-lg bg-brand px-3 text-sm font-semibold text-brand-ink hover:bg-brand-hover"
          >
            <UserPlus className="h-4 w-4 shrink-0" aria-hidden="true" />
            <span>Create account</span>
          </Link>
        ) : null}
      </div>
    );
  }

  return (
    <div className="flex min-h-screen flex-1 bg-canvas text-ink">
      <ThemeSync preference={profile?.theme_preference} />

      {/* Desktop Collapsible Sidebar */}
      <aside
        id="primary-sidebar"
        aria-label="Workspace sidebar"
        className={`hidden overflow-hidden lg:sticky lg:top-0 lg:flex lg:h-[100svh] lg:shrink-0 lg:flex-col lg:border-e lg:border-line lg:bg-surface motion-safe:transition-[width] motion-safe:duration-200 ${
          sidebarCollapsed ? "lg:w-[4.75rem]" : "lg:w-68"
        }`}
      >
        <div
          className={`flex min-h-14 items-center border-b border-line py-2 ${
            sidebarCollapsed ? "justify-center px-2" : "justify-between px-4"
          }`}
        >
          {!sidebarCollapsed ? (
            <Link
              href={authenticated ? "/dashboard" : "/"}
              className="flex items-center gap-2.5 text-ink no-underline"
            >
              <span className="flex h-8 w-8 items-center justify-center rounded-lg bg-brand text-brand-ink">
                <Compass className="h-4 w-4" aria-hidden="true" />
              </span>
              <span className="text-base font-bold tracking-tight">
                DSA Path
              </span>
            </Link>
          ) : null}

          <button
            type="button"
            onClick={toggleSidebarCollapsedPreference}
            aria-expanded={!sidebarCollapsed}
            aria-controls="primary-sidebar"
            aria-label={
              sidebarCollapsed
                ? "Expand navigation sidebar"
                : "Collapse navigation sidebar"
            }
            title={sidebarCollapsed ? "Expand sidebar" : "Collapse sidebar"}
            className="inline-flex min-h-9 min-w-9 items-center justify-center rounded-lg text-ink-secondary transition-colors hover:bg-elevated hover:text-ink cursor-pointer"
          >
            {sidebarCollapsed ? (
              <PanelLeftOpen className="h-4 w-4" aria-hidden="true" />
            ) : (
              <PanelLeftClose className="h-4 w-4" aria-hidden="true" />
            )}
          </button>
        </div>

        <div
          className={`flex flex-1 flex-col justify-between overflow-y-auto ${
            sidebarCollapsed ? "p-2.5" : "p-4"
          }`}
        >
          <nav aria-label="Primary">
            {renderNavLinks({ collapsed: sidebarCollapsed })}
          </nav>
          {renderAccountBlock({ collapsed: sidebarCollapsed })}
        </div>
      </aside>

      {/* Main Column */}
      <div className="flex min-w-0 flex-1 flex-col">
        <header className="sticky top-0 z-20 flex min-h-14 items-center justify-between gap-4 border-b border-line bg-surface/95 px-4 py-2 backdrop-blur sm:px-6 lg:px-8">
          <div className="flex min-w-0 items-center gap-3">
            <button
              type="button"
              onClick={() => setMobileMenuOpen(true)}
              aria-label="Open navigation menu"
              aria-expanded={mobileMenuOpen}
              className="inline-flex min-h-10 min-w-10 items-center justify-center rounded-lg border border-line bg-surface text-ink hover:bg-elevated lg:hidden cursor-pointer"
            >
              <Menu className="h-5 w-5" aria-hidden="true" />
            </button>
            <Link
              href={authenticated ? "/dashboard" : "/"}
              className="flex items-center gap-2 font-bold text-ink lg:hidden"
            >
              <Compass className="h-5 w-5 text-brand" aria-hidden="true" />
              <span>DSA Path</span>
            </Link>
            {pageTitle ? (
              <span className="hidden truncate text-sm font-medium text-ink-muted lg:inline">
                {pageTitle}
              </span>
            ) : null}
          </div>

          <div className="flex items-center gap-2.5">
            {profile ? (
              <div className="hidden items-center gap-1.5 rounded-full border border-line bg-elevated px-3 py-1 text-xs font-semibold text-ink-secondary sm:inline-flex">
                <Flame className="h-3.5 w-3.5 text-warning" aria-hidden="true" />
                <span className="font-mono tabular-nums">
                  {profile.current_streak}d streak
                </span>
              </div>
            ) : null}
            <ThemeToggle />
          </div>
        </header>

        <main
          id="main-content"
          tabIndex={-1}
          className="mx-auto w-full max-w-6xl flex-1 px-4 py-6 sm:px-6 lg:px-8 lg:py-8"
        >
          {children}
        </main>
      </div>

      {/* Mobile & Tablet Navigation Slide Drawer */}
      <ModalDialog
        open={mobileMenuOpen}
        onClose={() => setMobileMenuOpen(false)}
        title="DSA Path"
        variant="drawer"
      >
        <div className="flex h-full flex-col justify-between gap-6">
          {mobileMenuOpen ? (
            <nav aria-label="Mobile navigation">
              {renderNavLinks({ onNavigate: () => setMobileMenuOpen(false) })}
            </nav>
          ) : null}
          {renderAccountBlock({ onNavigate: () => setMobileMenuOpen(false) })}
        </div>
      </ModalDialog>
    </div>
  );
}
