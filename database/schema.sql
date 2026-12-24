-- ============================================================================
-- Astro With You v2 - Multi-Role PostgreSQL Schema (User + Astrologer + Admin + KYC)
-- Paste into Supabase Dashboard -> SQL Editor -> Run
-- ============================================================================

create extension if not exists "pgcrypto";

-- 1. User Profiles (Customer, Astrologer, Admin)
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null default 'User',
  email text,
  phone text,
  role text not null default 'customer' check (role in ('customer', 'astrologer', 'admin')),
  free_chat_used boolean not null default false,
  created_at timestamptz not null default now()
);

-- 2. Saved Birth Profiles (Customer Kundli & Auto-Sharing in Chat)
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

-- 3. Astrologers Directory (Published after Admin KYC Approval)
create table if not exists public.astrologers (
  id uuid primary key default gen_random_uuid(),
  user_id uuid references public.profiles(id) on delete set null,
  display_name text not null,
  email text unique,
  phone text,
  bio text not null default '',
  specialties text[] not null default '{}',
  languages text[] not null default '{Hindi, English}',
  experience_years int not null default 5,
  rating numeric(2,1) not null default 4.8,
  total_orders int not null default 0,
  chat_rate_per_min numeric(10,2) not null default 15.00,
  commission_percent numeric(5,2) not null default 40.00,
  status text not null default 'offline' check (status in ('online', 'busy', 'offline')),
  kyc_status text not null default 'pending' check (kyc_status in ('pending', 'approved', 'rejected')),
  is_verified boolean not null default false,
  is_suspended boolean not null default false,
  avatar_url text,
  created_at timestamptz not null default now()
);

-- 4. Astrologer First-Time Registration & KYC Documents
-- Note: Store actual PDF/JPG files in a private Supabase Storage bucket named `kyc-documents`
create table if not exists public.astrologer_kyc_applications (
  id uuid primary key default gen_random_uuid(),
  astrologer_id uuid references public.astrologers(id) on delete cascade,
  user_id uuid references public.profiles(id) on delete cascade,
  full_name text not null,
  email text not null,
  phone text not null,
  bio text not null default '',
  specialties text[] not null default '{}',
  languages text[] not null default '{Hindi, English}',
  experience_years int not null default 1,
  requested_rate_per_min numeric(10,2) not null default 15.00,

  -- KYC Identity & Bank Payout Details
  aadhaar_last4 text not null,
  aadhaar_hash text, -- Never store raw unencrypted Aadhaar in logs
  pan_number text not null,
  bank_account_holder text not null,
  bank_account_number text not null,
  ifsc_code text not null,
  upi_id text,

  -- Uploaded Document Paths (Supabase Storage: kyc-documents/<user_id>/...)
  govt_id_doc_path text not null,
  pan_card_doc_path text not null,
  certificate_doc_path text not null,
  profile_photo_path text not null, -- Uploaded public profile picture
  live_photo_path text not null,    -- Live camera-captured KYC selfie
  live_photo_captured_at timestamptz not null default now(),

  -- Admin Review State
  verification_status text not null default 'pending' check (verification_status in ('pending', 'approved', 'rejected')),
  admin_remarks text,
  reviewed_by uuid references public.profiles(id),
  submitted_at timestamptz not null default now(),
  reviewed_at timestamptz
);

-- 5. Prepaid Wallets
create table if not exists public.wallets (
  user_id uuid primary key references public.profiles(id) on delete cascade,
  balance numeric(12,2) not null default 0.00 check (balance >= 0),
  updated_at timestamptz not null default now()
);

-- 6. Immutable Wallet Ledger
create table if not exists public.wallet_transactions (
  id uuid primary key default gen_random_uuid(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  tx_type text not null check (tx_type in ('recharge', 'chat_debit', 'gift_debit', 'refund', 'bonus', 'payout')),
  amount numeric(12,2) not null,
  balance_after numeric(12,2) not null,
  reference_id text,
  description text not null,
  created_at timestamptz not null default now()
);

-- 7. 1-on-1 Metered Chat Sessions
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

-- 8. Chat Messages
create table if not exists public.chat_messages (
  id uuid primary key default gen_random_uuid(),
  session_id uuid not null references public.chat_sessions(id) on delete cascade,
  sender_role text not null check (sender_role in ('user', 'astrologer', 'system')),
  content text not null,
  created_at timestamptz not null default now()
);

-- 9. Kundli API Cache
create table if not exists public.kundli_cache (
  cache_key text primary key,
  response_json jsonb not null,
  created_at timestamptz not null default now()
);

-- 10. One-to-Many Live Sessions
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

create index if not exists idx_kyc_status on public.astrologer_kyc_applications(verification_status, submitted_at desc);
create index if not exists idx_wallet_tx_user on public.wallet_transactions(user_id, created_at desc);
create index if not exists idx_chat_messages_session on public.chat_messages(session_id, created_at asc);
