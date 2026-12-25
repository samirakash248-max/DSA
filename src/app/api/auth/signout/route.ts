import { NextResponse } from "next/server";
import { jsonError } from "@/lib/api/responses";
import { createSupabaseServerClient } from "@/lib/supabase/server";

export async function POST() {
  try {
    const supabase = await createSupabaseServerClient();
    if (supabase) {
      await supabase.auth.signOut();
    }
    return NextResponse.json(
      { signedOut: true },
      {
        status: 200,
        headers: {
          "Clear-Site-Data": '"cookies", "storage", "cache"',
        },
      }
    );
  } catch (error) {
    return jsonError(error, "Failed to sign out.");
  }
}
