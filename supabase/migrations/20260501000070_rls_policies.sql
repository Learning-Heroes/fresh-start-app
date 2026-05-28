-- Fresh Start v0.0.2 — Migration 09
-- Row-Level Security: lock every public-schema table.
-- Patterns:
--   owner_read / owner_write   → user-owned rows keyed by user_id
--   meal_items                 → inherits authorization from its parent meal
--   public_read                → catalog/lookup tables anyone can read
--   admin_*                    → JWT role claim ((auth.jwt() ->> 'role') = 'admin')
-- Note: UPDATE in Postgres RLS requires a matching SELECT policy too, so each
-- owner_write table also gets owner_read.

------------------------------------------------------------------------------
-- profiles
------------------------------------------------------------------------------
alter table profiles enable row level security;

create policy profiles_owner_read on profiles
    for select using (auth.uid() = user_id);

create policy profiles_owner_write on profiles
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- goals
------------------------------------------------------------------------------
alter table goals enable row level security;

create policy goals_owner_read on goals
    for select using (auth.uid() = user_id);

create policy goals_owner_write on goals
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- weight_logs
------------------------------------------------------------------------------
alter table weight_logs enable row level security;

create policy weight_logs_owner_read on weight_logs
    for select using (auth.uid() = user_id);

create policy weight_logs_owner_write on weight_logs
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- meals
------------------------------------------------------------------------------
alter table meals enable row level security;

create policy meals_owner_read on meals
    for select using (auth.uid() = user_id);

create policy meals_owner_write on meals
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- meal_items: inherits authorization from the parent meal row
------------------------------------------------------------------------------
alter table meal_items enable row level security;

create policy meal_items_inherit_read on meal_items
    for select using (
        exists (
            select 1 from meals m
            where m.id = meal_items.meal_id and m.user_id = auth.uid()
        )
    );

create policy meal_items_inherit_write on meal_items
    for all
    using (
        exists (
            select 1 from meals m
            where m.id = meal_items.meal_id and m.user_id = auth.uid()
        )
    )
    with check (
        exists (
            select 1 from meals m
            where m.id = meal_items.meal_id and m.user_id = auth.uid()
        )
    );

------------------------------------------------------------------------------
-- activities
------------------------------------------------------------------------------
alter table activities enable row level security;

create policy activities_owner_read on activities
    for select using (auth.uid() = user_id);

create policy activities_owner_write on activities
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- saved_meals
------------------------------------------------------------------------------
alter table saved_meals enable row level security;

create policy saved_meals_owner_read on saved_meals
    for select using (auth.uid() = user_id);

create policy saved_meals_owner_write on saved_meals
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- bite_purchases
------------------------------------------------------------------------------
alter table bite_purchases enable row level security;

create policy bite_purchases_owner_read on bite_purchases
    for select using (auth.uid() = user_id);

create policy bite_purchases_owner_write on bite_purchases
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- bite_ledger
------------------------------------------------------------------------------
alter table bite_ledger enable row level security;

create policy bite_ledger_owner_read on bite_ledger
    for select using (auth.uid() = user_id);

create policy bite_ledger_owner_write on bite_ledger
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- ai_jobs
------------------------------------------------------------------------------
alter table ai_jobs enable row level security;

create policy ai_jobs_owner_read on ai_jobs
    for select using (auth.uid() = user_id);

create policy ai_jobs_owner_write on ai_jobs
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- daily_summaries
------------------------------------------------------------------------------
alter table daily_summaries enable row level security;

create policy daily_summaries_owner_read on daily_summaries
    for select using (auth.uid() = user_id);

create policy daily_summaries_owner_write on daily_summaries
    for all
    using (auth.uid() = user_id)
    with check (auth.uid() = user_id);

------------------------------------------------------------------------------
-- bite_packs (catalog) — public read
------------------------------------------------------------------------------
alter table bite_packs enable row level security;

create policy bite_packs_public_read on bite_packs
    for select using (true);

------------------------------------------------------------------------------
-- meal_types (lookup) — public read
------------------------------------------------------------------------------
alter table meal_types enable row level security;

create policy meal_types_public_read on meal_types
    for select using (true);

------------------------------------------------------------------------------
-- activity_types (lookup) — public read
------------------------------------------------------------------------------
alter table activity_types enable row level security;

create policy activity_types_public_read on activity_types
    for select using (true);

------------------------------------------------------------------------------
-- support_messages — admin-only via JWT role claim
-- (Users submit via Edge Function running with service role; clients do not
--  read or write this table directly under the anon/authenticated roles.)
------------------------------------------------------------------------------
alter table support_messages enable row level security;

create policy support_messages_admin_read_all on support_messages
    for select using ((auth.jwt() ->> 'role') = 'admin');

create policy support_messages_admin_write on support_messages
    for all
    using ((auth.jwt() ->> 'role') = 'admin')
    with check ((auth.jwt() ->> 'role') = 'admin');
