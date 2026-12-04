import Link from "next/link";
import { signUp } from "@/app/auth/actions";
import { createClient } from "@/lib/supabase/server";
import { redirect } from "next/navigation";

export default async function SignupPage({ searchParams }: { searchParams: Promise<{ error?: string; message?: string }> }) {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (user) redirect("/onboarding");
  const params = await searchParams;
  return <main className="auth-shell"><div className="auth-card"><Link href="/" className="brand"><span className="brand-mark">g</span><span>get<span className="brand-accent">workforce</span></span></Link><div className="eyebrow">GET STARTED</div><h1>Build a better workday.</h1><p>Create your account. Your first five employees are free.</p>{params.error && <div className="auth-alert">{params.error}</div>}{params.message && <div className="auth-success">{params.message}</div>}<form action={signUp} className="auth-form"><label>Your name<input name="fullName" autoComplete="name" required placeholder="Your full name"/></label><label>Work email<input name="email" type="email" autoComplete="email" required placeholder="you@company.com"/></label><label>Password<input name="password" type="password" minLength={8} autoComplete="new-password" required placeholder="At least 8 characters"/></label><button className="btn btn-orange" type="submit">Create free account <span>→</span></button></form><div className="auth-switch">Already have an account? <Link href="/login">Sign in</Link></div><Link className="auth-back" href="/">← Back to home</Link></div></main>;
}
