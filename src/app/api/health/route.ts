import { cookies } from "next/headers";
import { jsonOk } from "@/lib/api/responses";
import { isSupabaseConfigured } from "@/lib/supabase/config";
import { createSupabaseServerClient } from "@/lib/supabase/server";

export async function GET() {
  if (!process.env.VITEST) {
    await cookies();
  }
  const configured = isSupabaseConfigured();
  if (!configured) {
    return jsonOk({
      status: "ok",
      supabaseConfigured: false,
      databaseReachable: false,
      seeded: false,
    });
  }

  try {
    const supabase = await createSupabaseServerClient();
    if (!supabase) {
      return jsonOk({
        status: "ok",
        supabaseConfigured: false,
        databaseReachable: false,
        seeded: false,
      });
    }

    const {
      data: { user },
      error: authError,
    } = await supabase.auth.getUser();

    if (authError && authError.name !== "AuthSessionMissingError") {
      console.error("[Health check auth error]", authError.message);
      return jsonOk(
        {
          status: "degraded",
          supabaseConfigured: true,
          databaseReachable: false,
          seeded: null,
          detail: "auth_error",
        },
        503
      );
    }

    if (!user) {
      return jsonOk({
        status: "ok",
        supabaseConfigured: true,
        databaseReachable: true,
        seeded: null,
        detail: "RLS restricts curriculum table counts to authenticated sessions.",
      });
    }

    const { count, error } = await supabase
      .from("roadmap_stages")
      .select("id", { count: "exact", head: true });

    if (error) {
      console.error("[Health check database error]", error.message);
      return jsonOk(
        {
          status: "degraded",
          supabaseConfigured: true,
          databaseReachable: false,
          seeded: false,
          detail: "database_error",
        },
        503
      );
    }

    return jsonOk({
      status: "ok",
      supabaseConfigured: true,
      databaseReachable: true,
      seeded: (count ?? 0) > 0,
      stageCount: count ?? 0,
    });
  } catch (err) {
    console.error("[Health check unexpected error]", err);
    return jsonOk(
      {
        status: "degraded",
        supabaseConfigured: true,
        databaseReachable: false,
        seeded: false,
        detail: "health_check_failed",
      },
      503
    );
  }
}
