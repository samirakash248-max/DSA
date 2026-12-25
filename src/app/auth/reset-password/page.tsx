import type { Metadata } from "next";
import { ResetPasswordForm } from "@/components/auth/AuthForms";
import { isSupabaseConfigured } from "@/lib/supabase/config";

export const metadata: Metadata = {
  title: "Set New Password",
};

export default function ResetPasswordPage() {
  return <ResetPasswordForm supabaseConfigured={isSupabaseConfigured()} />;
}
