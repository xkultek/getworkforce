import Link from "next/link";
import { signIn } from "@/app/auth/actions";
import { createClient } from "@/lib/supabase/server";
import { redirect } from "next/navigation";

export default async function LoginPage({ searchParams }: { searchParams: Promise<{ error?: string }> }) {
  const supabase = await createClient();
  const { data: { user } } = await supabase.auth.getUser();
  if (user) redirect("/dashboard");
  const params = await searchParams;
  return <main className="auth-shell"><div className="auth-card"><Link href="/" className="brand"><span className="brand-mark">g</span><span>get<span className="brand-accent">workforce</span></span></Link><div className="eyebrow">WELCOME BACK</div><h1>Sign in to your workspace.</h1><p>Pick up where your team left off.</p>{params.error && <div className="auth-alert">{params.error}</div>}<form action={signIn} className="auth-form"><label>Email address<input name="email" type="email" autoComplete="email" required placeholder="you@company.com"/></label><label>Password<input name="password" type="password" autoComplete="current-password" required placeholder="Your password"/></label><button className="btn btn-orange" type="submit">Sign in <span>→</span></button></form><div className="auth-switch">New to GetWorkforce? <Link href="/signup">Create an account</Link></div><Link className="auth-back" href="/">← Back to home</Link></div></main>;
}
