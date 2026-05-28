-- Fresh Start v0.0.2 — Migration 03
-- User-generated nutrition + activity data: saved_meals (favorites), meals (per-event log),
-- meal_items (line items per meal), activities (workouts).
-- meals.ai_job_id is intentionally an unconstrained uuid here; the FK to ai_jobs is added in migration 05.

-- saved_meals: user-curated favorites for one-tap re-logging
create table saved_meals (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references profiles on delete cascade,
    name text not null,
    kcal int not null,
    protein_g numeric, carbs_g numeric, fats_g numeric,
    items_json jsonb,
    last_used_at timestamptz,
    use_count int default 0,
    created_at timestamptz default now()
);

-- meals: a single eating event; line-item nutrition lives in meal_items
create table meals (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references profiles on delete cascade,
    eaten_at timestamptz not null,
    meal_type text not null references meal_types(code),
    source text check (source in ('photo','manual','saved','barcode')),
    photo_url text,
    note text,
    ai_job_id uuid,
    saved_meal_id uuid references saved_meals on delete set null
);

-- meal_items: individual foods within a meal; cascade on meal delete
create table meal_items (
    id uuid primary key default gen_random_uuid(),
    meal_id uuid not null references meals on delete cascade,
    name text not null,
    qty numeric, unit text,
    kcal int,
    protein_g numeric, carbs_g numeric, fats_g numeric,
    ai_confidence numeric,
    edited_by_user boolean default false
);

-- activities: workout entries (manual or HealthKit); contributes kcal_out to daily summary
create table activities (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references profiles on delete cascade,
    performed_at timestamptz not null,
    type text not null references activity_types(code),
    duration_min int not null,
    intensity text check (intensity in ('low','medium','high')),
    kcal_burned int,
    source text default 'manual' check (source in ('manual','healthkit'))
);
