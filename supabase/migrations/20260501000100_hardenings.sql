-- Fresh Start v0.0.2 — Migration 12
-- Hardening pass against Supabase advisor warnings from migrations 08 & 09:
--   1. function_search_path_mutable → pin search_path on all four plpgsql fns
--   2. auth_rls_initplan            → wrap auth.uid() / auth.jwt() in (select ...)
--                                      so they evaluate once per query, not per row
--   3. multiple_permissive_policies → split owner_write (FOR ALL) into separate
--                                      INSERT/UPDATE/DELETE policies so it no
--                                      longer overlaps owner_read on SELECT

------------------------------------------------------------------------------
-- 1. Pin search_path on every function we own
------------------------------------------------------------------------------
alter function public.compute_verdict(int,int,int,int,int,int,int) set search_path = public;
alter function public.refresh_daily_summary(uuid, date)             set search_path = public;
alter function public.trg_meal_items_refresh()                      set search_path = public;
alter function public.trg_activities_refresh()                      set search_path = public;

------------------------------------------------------------------------------
-- 2 + 3. Rebuild RLS policies with (select auth.uid()) and split FOR ALL.
-- Pattern per owner table:
--   <t>_owner_read   FOR SELECT  using (auth.uid() = user_id)
--   <t>_owner_insert FOR INSERT  with check (auth.uid() = user_id)
--   <t>_owner_update FOR UPDATE  using + with check (auth.uid() = user_id)
--   <t>_owner_delete FOR DELETE  using (auth.uid() = user_id)
------------------------------------------------------------------------------

-- profiles
drop policy profiles_owner_read  on profiles;
drop policy profiles_owner_write on profiles;
create policy profiles_owner_read   on profiles for select using ((select auth.uid()) = user_id);
create policy profiles_owner_insert on profiles for insert with check ((select auth.uid()) = user_id);
create policy profiles_owner_update on profiles for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy profiles_owner_delete on profiles for delete using ((select auth.uid()) = user_id);

-- goals
drop policy goals_owner_read  on goals;
drop policy goals_owner_write on goals;
create policy goals_owner_read   on goals for select using ((select auth.uid()) = user_id);
create policy goals_owner_insert on goals for insert with check ((select auth.uid()) = user_id);
create policy goals_owner_update on goals for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy goals_owner_delete on goals for delete using ((select auth.uid()) = user_id);

-- weight_logs
drop policy weight_logs_owner_read  on weight_logs;
drop policy weight_logs_owner_write on weight_logs;
create policy weight_logs_owner_read   on weight_logs for select using ((select auth.uid()) = user_id);
create policy weight_logs_owner_insert on weight_logs for insert with check ((select auth.uid()) = user_id);
create policy weight_logs_owner_update on weight_logs for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy weight_logs_owner_delete on weight_logs for delete using ((select auth.uid()) = user_id);

-- meals
drop policy meals_owner_read  on meals;
drop policy meals_owner_write on meals;
create policy meals_owner_read   on meals for select using ((select auth.uid()) = user_id);
create policy meals_owner_insert on meals for insert with check ((select auth.uid()) = user_id);
create policy meals_owner_update on meals for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy meals_owner_delete on meals for delete using ((select auth.uid()) = user_id);

-- meal_items (inherits via meals join; auth.uid() also wrapped)
drop policy meal_items_inherit_read  on meal_items;
drop policy meal_items_inherit_write on meal_items;
create policy meal_items_inherit_read   on meal_items for select using (
    exists (select 1 from meals m where m.id = meal_items.meal_id and m.user_id = (select auth.uid()))
);
create policy meal_items_inherit_insert on meal_items for insert with check (
    exists (select 1 from meals m where m.id = meal_items.meal_id and m.user_id = (select auth.uid()))
);
create policy meal_items_inherit_update on meal_items for update
    using (exists (select 1 from meals m where m.id = meal_items.meal_id and m.user_id = (select auth.uid())))
    with check (exists (select 1 from meals m where m.id = meal_items.meal_id and m.user_id = (select auth.uid())));
create policy meal_items_inherit_delete on meal_items for delete using (
    exists (select 1 from meals m where m.id = meal_items.meal_id and m.user_id = (select auth.uid()))
);

-- activities
drop policy activities_owner_read  on activities;
drop policy activities_owner_write on activities;
create policy activities_owner_read   on activities for select using ((select auth.uid()) = user_id);
create policy activities_owner_insert on activities for insert with check ((select auth.uid()) = user_id);
create policy activities_owner_update on activities for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy activities_owner_delete on activities for delete using ((select auth.uid()) = user_id);

-- saved_meals
drop policy saved_meals_owner_read  on saved_meals;
drop policy saved_meals_owner_write on saved_meals;
create policy saved_meals_owner_read   on saved_meals for select using ((select auth.uid()) = user_id);
create policy saved_meals_owner_insert on saved_meals for insert with check ((select auth.uid()) = user_id);
create policy saved_meals_owner_update on saved_meals for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy saved_meals_owner_delete on saved_meals for delete using ((select auth.uid()) = user_id);

-- bite_purchases
drop policy bite_purchases_owner_read  on bite_purchases;
drop policy bite_purchases_owner_write on bite_purchases;
create policy bite_purchases_owner_read   on bite_purchases for select using ((select auth.uid()) = user_id);
create policy bite_purchases_owner_insert on bite_purchases for insert with check ((select auth.uid()) = user_id);
create policy bite_purchases_owner_update on bite_purchases for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy bite_purchases_owner_delete on bite_purchases for delete using ((select auth.uid()) = user_id);

-- bite_ledger
drop policy bite_ledger_owner_read  on bite_ledger;
drop policy bite_ledger_owner_write on bite_ledger;
create policy bite_ledger_owner_read   on bite_ledger for select using ((select auth.uid()) = user_id);
create policy bite_ledger_owner_insert on bite_ledger for insert with check ((select auth.uid()) = user_id);
create policy bite_ledger_owner_update on bite_ledger for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy bite_ledger_owner_delete on bite_ledger for delete using ((select auth.uid()) = user_id);

-- ai_jobs
drop policy ai_jobs_owner_read  on ai_jobs;
drop policy ai_jobs_owner_write on ai_jobs;
create policy ai_jobs_owner_read   on ai_jobs for select using ((select auth.uid()) = user_id);
create policy ai_jobs_owner_insert on ai_jobs for insert with check ((select auth.uid()) = user_id);
create policy ai_jobs_owner_update on ai_jobs for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy ai_jobs_owner_delete on ai_jobs for delete using ((select auth.uid()) = user_id);

-- daily_summaries
drop policy daily_summaries_owner_read  on daily_summaries;
drop policy daily_summaries_owner_write on daily_summaries;
create policy daily_summaries_owner_read   on daily_summaries for select using ((select auth.uid()) = user_id);
create policy daily_summaries_owner_insert on daily_summaries for insert with check ((select auth.uid()) = user_id);
create policy daily_summaries_owner_update on daily_summaries for update using ((select auth.uid()) = user_id) with check ((select auth.uid()) = user_id);
create policy daily_summaries_owner_delete on daily_summaries for delete using ((select auth.uid()) = user_id);

-- support_messages (admin via JWT role claim — wrap auth.jwt() once per query)
drop policy support_messages_admin_read_all on support_messages;
drop policy support_messages_admin_write    on support_messages;
create policy support_messages_admin_read   on support_messages for select using (((select auth.jwt()) ->> 'role') = 'admin');
create policy support_messages_admin_insert on support_messages for insert with check (((select auth.jwt()) ->> 'role') = 'admin');
create policy support_messages_admin_update on support_messages for update
    using (((select auth.jwt()) ->> 'role') = 'admin')
    with check (((select auth.jwt()) ->> 'role') = 'admin');
create policy support_messages_admin_delete on support_messages for delete using (((select auth.jwt()) ->> 'role') = 'admin');
