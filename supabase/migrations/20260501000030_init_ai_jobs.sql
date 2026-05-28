-- Fresh Start v0.0.2 — Migration 05
-- AI job log: every meal-analysis (and future kinds) recorded with cost + ledger linkage.
-- Also retro-attaches the FK from meals.ai_job_id to ai_jobs.id, now that ai_jobs exists.

-- ai_jobs: durable record of an AI inference run; ledger_id ties it to the bite charge
create table ai_jobs (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references profiles on delete cascade,
    kind text not null default 'meal_analysis',
    input_ref text,
    input_sha256 text,
    output_json jsonb,
    model text,
    tokens_in int, tokens_out int,
    cost_usd numeric(10,6),
    bites_charged int default 0,
    ledger_id uuid references bite_ledger,
    status text check (status in ('success','failed','refunded')) default 'success',
    created_at timestamptz default now()
);

alter table meals add constraint meals_ai_job_fk foreign key (ai_job_id) references ai_jobs;
