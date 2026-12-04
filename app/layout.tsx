import type { Metadata } from "next";
import "./globals.css";
export const metadata: Metadata = { title: "GetWorkforce — One platform. Your entire workforce.", description: "A smarter workspace for employee operations, attendance, leave, shifts and team performance.", applicationName: "GetWorkforce" };
export default function RootLayout({children}:{children:React.ReactNode}) { return <html lang="en"><body>{children}</body></html>; }
