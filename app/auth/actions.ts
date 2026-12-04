"use server";

import { redirect } from "next/navigation";
import { createClient } from "@/lib/supabase/server";

export async function signIn(formData: FormData) {
  const email = String(formData.get("email") || "").trim();
  const password = String(formData.get("password") || "");
  if (!email || !password) redirect("/login?error=Enter%20your%20email%20and%20password");
  const supabase = await createClient();
  const { error } = await supabase.auth.signInWithPassword({ email, password });
  if (error) redirect("/login?error=" + encodeURIComponent(error.message));
  redirect("/dashboard");
}

export async function signUp(formData: FormData) {
  const fullName = String(formData.get("fullName") || "").trim();
  const email = String(formData.get("email") || "").trim();
  const password = String(formData.get("password") || "");
  if (!fullName || !email || password.length < 8) {
    redirect("/signup?error=Enter%20your%20name%20and%20email%2C%20and%20use%20a%20password%20with%20at%20least%208%20characters");
  }
  const supabase = await createClient();
  const { data, error } = await supabase.auth.signUp({
    email,
    password,
    options: { data: { full_name: fullName }, emailRedirectTo: process.env.NEXT_PUBLIC_SITE_URL ? process.env.NEXT_PUBLIC_SITE_URL + "/auth/callback" : undefined },
  });
  if (error) redirect("/signup?error=" + encodeURIComponent(error.message));
  if (data.session) redirect("/onboarding");
  redirect("/signup?message=Check%20your%20email%20to%20confirm%20your%20account");
}

export async function signOut() {
  const supabase = await createClient();
  await supabase.auth.signOut();
  redirect("/login");
}

export async function createOrganization(formData: FormData) {
  const name = String(formData.get("organizationName") || "").trim();
  if (name.length < 2) redirect("/onboarding?error=Enter%20a%20company%20name");
  const supabase = await createClient();
  const { error } = await supabase.rpc("create_organization_for_current_user", { organization_name: name });
  if (error) redirect("/onboarding?error=" + encodeURIComponent(error.message));
  redirect("/dashboard");
}
