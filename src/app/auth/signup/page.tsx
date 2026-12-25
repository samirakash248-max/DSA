import type { Metadata } from "next";
import { SignUpForm } from "@/components/auth/AuthForms";
import { isSupabaseConfigured } from "@/lib/supabase/config";

export const metadata: Metadata = {
  title: "Create Account",
};

export default function SignUpPage() {
  return <SignUpForm supabaseConfigured={isSupabaseConfigured()} />;
}
