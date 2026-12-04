import { redirect } from "next/navigation";
import Link from "next/link";
import { createOrganization, signOut } from "@/app/auth/actions";
import { createClient } from "@/lib/supabase/server";

export default async function OnboardingPage({ searchParams }: { searchParams: Promise<{ error?: string }> }) {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (!user) redirect("/login");
  const { data: memberships } = await supabase.from("memberships").select("organization_id").limit(1);
  if (memberships?.length) redirect("/dashboard");
  const params = await searchParams;
  return <main className="auth-shell"><div className="auth-card"><Link href="/" className="brand"><span className="brand-mark">g</span><span>get<span className="brand-accent">workforce</span></span></Link><div className="eyebrow">ONE LAST STEP</div><h1>Set up your company.</h1><p>This creates your private workspace and starts you on the Free plan.</p>{params.error && <div className="auth-alert">{params.error}</div>}<form action={createOrganization} className="auth-form"><label>Company or organisation name<input name="organizationName" required minLength={2} placeholder="e.g. Acme Studio"/></label><button className="btn btn-orange" type="submit">Create workspace <span>→</span></button></form><form action={signOut}><button className="auth-back auth-plain-button" type="submit">Sign out</button></form></div></main>;
}
