# Quiz Game — Multiplayer Trivia

Hard trivia for 2–4 players, 7 rounds, real-time multiplayer.

## Setup

### 1. Supabase

1. Create a free account at [supabase.com](https://supabase.com)
2. Create a new project
3. Go to SQL Editor and run the contents of `scripts/schema.sql`
4. Go to Project Settings → API and copy your URL and anon key

### 2. Environment

```bash
cp .env.local.example .env.local
```

Edit `.env.local` with your Supabase credentials:

```
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
```

### 3. Install & Run

```bash
npm install
npm run dev
```

Open `http://localhost:3000` in 2–4 browser tabs to test.

## How to Play

1. One player clicks **Create** → gets a 6-character room code
2. Other players click **Join** → enter the code and their name
3. Host clicks **Start Game** (needs 2+ players)
4. 7 rounds, 20 seconds each, hardest trivia you've seen
5. Correct answer = +10 points
6. Final results show podium based on player count

## Architecture

- **Frontend:** Next.js 14 + TypeScript + Tailwind CSS
- **Backend:** Supabase (PostgreSQL + Realtime) — no dedicated server
- **Multiplayer:** Database-as-Realtime-Server pattern
- **Deployment:** Vercel (free)

See `docs/` for full architecture, roadmap, and testing strategy.

## Stack

| Why this? | Choice |
|-----------|--------|
| Zero server cost | Supabase free tier |
| Real-time sync | Supabase Realtime |
| Mobile later | React Native + Supabase SDK |
| Fast UI | Next.js + Tailwind |
