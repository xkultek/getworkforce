# GetWorkforce

**One platform. Your entire workforce.**

GetWorkforce is an XKULTEK workforce operations SaaS concept for employee records, attendance, leave, shift planning, tasks, performance and payroll preparation.

## Stack
- Next.js 15 + React 19 + TypeScript
- Custom responsive design system using XKULTEK's warm orange, charcoal, peach and ivory palette
- Lucide icons

## Run locally
```bash
npm install
npm run dev
```

## Current implementation status
The repository currently contains the marketing site and an interactive dashboard preview with sample data. Dashboard module navigation, search, quick actions, preview dialogs and notifications are client-side demonstrations. They are not yet connected to persistent storage or real user accounts.

## Subscription tiers
| Plan | Monthly price | Maximum active employees |
|---|---:|---:|
| Free | ₹0 | 5 |
| Starter | ₹1,000 | 10 |
| Growth | ₹1,999 | 30 |
| Business | ₹4,999 | 100 |

Paid plans may be purchased by teams below their maximum seat limit.

## Production work still required
Supabase Auth and tenant-isolated PostgreSQL schema, server-side authorization/RLS, real CRUD and attendance events, email notifications, subscription checkout/webhooks, audit logging, backups, security and end-to-end testing. Do not use the sample dashboard as a production HR/payroll system.

Built by **XKULTEK**.
