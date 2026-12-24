-- ============================================================================
-- AstroVani MVP - PostgreSQL Schema for Supabase Free Tier
-- Paste this entire file into Supabase Dashboard -> SQL Editor -> Run
-- ============================================================================

create extension if not exists "pgcrypto";

-- 1. User Profiles (links to Supabase auth.users)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default 'User',
  email text,
  phone text,
  role text not null default 'customer' check (role in ('customer', 'astrologer', 'admin')),
  free_chat_used boolean not null default false,
  created_at timestamptz not null default now()
);

-- 2. Saved Birth Profiles (for Free Kundli & Auto-Sharing in Chat)
create table if not exists public.birth_profiles (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  full_name text not null,
  gender text not null default 'Male',
  birth_date date not null,
  birth_time time not null,
  birth_place text not null,
  latitude double precision not null,
  longitude double precision not null,
  timezone_offset double precision not null default 5.5,
  is_primary boolean not null default false,
  created_at timestamptz not null default now()
);

-- 3. Astrologers Directory
create table if not exists public.astrologers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete set null,
  display_name text not null,
  bio text not null default '',
  specialties text[] not null default '{}',
  languages text[] not null default '{Hindi, English}',
  experience_years int not null default 5,
  rating numeric(2,1) not null default 4.8,
  total_orders int not null default 0,
  chat_rate_per_min numeric(10,2) not null default 15.00,
  commission_percent numeric(5,2) not null default 40.00,
  status text not null default 'offline' check (status in ('online', 'busy', 'offline')),
  is_verified boolean not null default false,
  avatar_url text,
  created_at timestamptz not null default now()
);

-- 4. Prepaid Wallets (1 row per user, ACID balance)
create table if not exists public.wallets (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  balance numeric(12,2) not null default 0.00 check (balance >= 0),
  updated_at timestamptz not null default now()
);

-- 5. Immutable Wallet Ledger (Every Recharge, Minute Deduction, Gift & Refund)
create table if not exists public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  tx_type text not null check (tx_type in ('recharge', 'chat_debit', 'gift_debit', 'refund', 'bonus')),
  amount numeric(12,2) not null,
  balance_after numeric(12,2) not null,
  reference_id text,
  description text not null,
  created_at timestamptz not null default now()
);

-- 6. 1-on-1 Metered Chat Sessions
create table if not exists public.chat_sessions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id),
  astrologer_id uuid not null references public.astrologers(id),
  birth_profile_id uuid references public.birth_profiles(id),
  rate_per_min numeric(10,2) not null,
  is_free_trial boolean not null default false,
  status text not null default 'active' check (status in ('queued', 'active', 'ended', 'cancelled')),
  started_at timestamptz not null default now(),
  ended_at timestamptz,
  billed_minutes int not null default 0,
  total_charged numeric(12,2) not null default 0.00
);

-- 7. Chat Messages
create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.chat_sessions(id) on delete cascade,
  sender_role text not null check (sender_role in ('user', 'astrologer', 'system')),
  content text not null,
  created_at timestamptz not null default now()
);

-- 8. Kundli API Cache (Saves API credits by never fetching the same birth chart twice)
create table if not exists public.kundli_cache (
  cache_key text primary key, -- format: YYYY-MM-DD_HH:MM_LAT_LNG
  response_json jsonb not null,
  created_at timestamptz not null default now()
);

-- 9. One-to-Many Live Sessions
create table if not exists public.live_sessions (
  id uuid primary key default gen_random_uuid(),
  astrologer_id uuid not null references public.astrologers(id),
  title text not null,
  stream_provider text not null default 'agora' check (stream_provider in ('agora', 'cloudflare', 'youtube')),
  stream_channel_id text not null,
  is_live boolean not null default true,
  viewer_count int not null default 0,
  started_at timestamptz not null default now(),
  ended_at timestamptz
);

-- 10. Indian Cities Reference (Zero-cost replacement for Google Places API)
create table if not exists public.indian_cities (
  id serial primary key,
  city_name text not null,
  state_name text not null,
  latitude double precision not null,
  longitude double precision not null
);

insert into public.indian_cities (city_name, state_name, latitude, longitude) values
  ('New Delhi', 'Delhi', 28.6139, 77.2090),
  ('Mumbai', 'Maharashtra', 19.0760, 72.8777),
  ('Bengaluru', 'Karnataka', 12.9716, 77.5946),
  ('Hyderabad', 'Telangana', 17.3850, 78.4867),
  ('Chennai', 'Tamil Nadu', 13.0827, 80.2707),
  ('Kolkata', 'West Bengal', 22.5726, 88.3639),
  ('Pune', 'Maharashtra', 18.5204, 75.8577),
  ('Jaipur', 'Rajasthan', 26.9124, 75.7873),
  ('Lucknow', 'Uttar Pradesh', 26.8467, 80.9462),
  ('Ahmedabad', 'Gujarat', 23.0225, 72.5714),
  ('Chandigarh', 'Chandigarh', 30.7333, 76.7794),
  ('Varanasi', 'Uttar Pradesh', 25.3176, 82.9739),
  ('Indore', 'Madhya Pradesh', 22.7196, 75.8577),
  ('Patna', 'Bihar', 25.5941, 85.1376),
  ('Noida', 'Uttar Pradesh', 28.5355, 77.3910),
  ('Gurugram', 'Haryana', 28.4595, 77.0266)
on conflict do nothing;

-- Seed Demo Astrologers
insert into public.astrologers (display_name, bio, specialties, languages, experience_years, rating, total_orders, chat_rate_per_min, status, is_verified) values
  ('Acharya Raghav Sharma', 'Vedic Jyotish specialist in career, marriage timing, and Kundli Dosha remedies.', '{Vedic,Kundli,Career}', '{Hindi,English}', 12, 4.9, 4820, 20.00, 'online', true),
  ('Tarot Meera Joshi', 'Intuitive Tarot reader helping with relationships, clarity, and life decisions.', '{Tarot,Love,Numerology}', '{English,Hindi}', 7, 4.8, 2390, 15.00, 'online', true),
  ('Pandit Devendra Shastri', 'KP Astrology & Vastu consultant with 18+ years of traditional experience.', '{Vedic,Vastu,KP}', '{Hindi,Sanskrit}', 18, 4.9, 8150, 25.00, 'busy', true),
  ('Ananya Numerology', 'Name correction, business numerology, and compatibility specialist.', '{Numerology,Love,Career}', '{English,Hindi,Marathi}', 6, 4.7, 1540, 12.00, 'online', true)
on conflict do nothing;

-- Indexes for fast queries
create index if not exists idx_wallet_tx_user on public.wallet_transactions(user_id, created_at desc);
create index if not exists idx_chat_messages_session on public.chat_messages(session_id, created_at asc);
create index if not exists idx_cities_name on public.indian_cities(lower(city_name));
