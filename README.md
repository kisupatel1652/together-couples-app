# Together — Secure MVP Starter

A secure-architecture starter for the couples app.

## Stack
- Next.js App Router + TypeScript
- Supabase Auth + Postgres + Row Level Security
- Supabase Realtime-ready data model
- Couple invitations
- Private couple data
- Question Date + Sweet/Funny/Deep/Romantic/Spicy/Surprise prompts
- Memory ideas
- Video-call page placeholder for a production WebRTC/LiveKit integration

## Setup

1. Create a Supabase project.
2. In Supabase SQL Editor, run `supabase/schema.sql`.
3. Copy `.env.example` to `.env.local` and fill in your Supabase URL and publishable key.
4. Create a Next.js app and copy the files in `app/` into the project's `app/` directory.
5. Install:
   `npm install @supabase/supabase-js @supabase/ssr`
6. Run:
   `npm run dev`

Do NOT put a Supabase secret/service-role key in browser code. The publishable key is intended for frontend use when RLS is correctly configured.
