-- Fresh Start v0.0.2 — Migration 07
-- daily_summaries: cached per-user-per-day rollup; maintained by triggers in migration 08.
-- net_kcal is generated/stored so client queries can sort/filter on it cheaply.

create table daily_summaries (
    user_id uuid not null references profiles on delete cascade,
    date date not null,
    kcal_in int default 0,
    protein_g int default 0,
    carbs_g int default 0,
    fats_g int default 0,
    kcal_out int default 0,
    net_kcal int generated always as (kcal_in - kcal_out) stored,
    verdict text check (verdict in ('perfect','close','off','pending')),
    meals_count int default 0,
    activities_count int default 0,
    recomputed_at timestamptz default now(),
    primary key (user_id, date)
);
