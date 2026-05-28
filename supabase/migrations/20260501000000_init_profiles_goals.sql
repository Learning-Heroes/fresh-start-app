-- Fresh Start v0.0.2 — Migration 01
-- Core user state: profiles (extends auth.users), goals (history kept, one active per user),
-- and weight_logs (one entry per user per calendar date).

-- profiles: per-user demographics, locale/units, gamification counters (bites_balance, streak)
create table profiles (
    user_id uuid primary key references auth.users on delete cascade,
    height_cm numeric,
    dob date,
    sex text check (sex in ('male','female','other')),
    activity_level text check (activity_level in ('sedentary','light','moderate','active','very_active')),
    timezone text default 'Europe/Andorra',
    locale text default 'en' check (locale in ('en','es')),
    units text default 'metric' check (units in ('metric','imperial')),
    bites_balance int default 0,
    streak_days int default 0,
    streak_last_perfect_day date,
    onboarded_at timestamptz,
    created_at timestamptz default now(),
    updated_at timestamptz default now()
);

-- goals: macro targets snapshot per user; only one row may be active at a time per user
create table goals (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references profiles on delete cascade,
    goal_type text check (goal_type in ('lose','maintain','gain')),
    target_weight_kg numeric,
    target_date date,
    daily_kcal int not null,
    protein_g int not null,
    carbs_g int not null,
    fats_g int not null,
    computed_at timestamptz default now(),
    active boolean default true
);

create unique index one_active_goal_per_user on goals(user_id) where active = true;

-- weight_logs: daily weight entries (manual or HealthKit), one per user per day
create table weight_logs (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references profiles on delete cascade,
    date date not null,
    weight_kg numeric not null,
    source text default 'manual' check (source in ('manual','healthkit')),
    unique(user_id, date)
);
