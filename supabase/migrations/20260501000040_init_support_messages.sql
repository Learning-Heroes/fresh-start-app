-- Fresh Start v0.0.2 — Migration 06
-- Support inbox: user-submitted issues, triaged by admin role.

-- support_messages: user contacts admin; admin_note is private (admin-only via RLS)
create table support_messages (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references profiles on delete cascade,
    subject text,
    body text not null,
    screenshot_url text,
    status text default 'open' check (status in ('open','in_progress','closed')),
    admin_note text,
    created_at timestamptz default now(),
    closed_at timestamptz
);
