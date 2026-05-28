-- Fresh Start v0.0.2 — Migration 14
-- Atomic optimistic-debit helper for the analyze-meal Edge Function.
-- Reads the latest balance_after for the user, inserts a single -1 ledger
-- row, and raises 'insufficient_bites' if the post-debit balance would
-- go negative. Edge Function calls OpenAI only after this returns.
--
-- ref_id is intentionally left null here; the Edge Function backfills it
-- with the ai_jobs.id once that row exists, per Database Schema §10.

create or replace function public.rpc_debit_bites_for_meal_analysis(p_user uuid)
returns table(ledger_id uuid, balance_after int)
language plpgsql
set search_path = public
as $$
declare
    cur_balance int;
    new_balance int;
    new_id uuid;
begin
    select coalesce(max(b.balance_after), 0) into cur_balance
    from bite_ledger b where b.user_id = p_user;

    new_balance := cur_balance - 1;
    if new_balance < 0 then
        raise exception 'insufficient_bites';
    end if;

    insert into bite_ledger (user_id, delta, balance_after, reason, ref_table)
    values (p_user, -1, new_balance, 'meal_analysis', 'ai_jobs')
    returning id into new_id;

    ledger_id := new_id;
    balance_after := new_balance;
    return next;
end
$$;

-- The Edge Function uses the service role, but grant authenticated too in case
-- a future client-side path wants to invoke this RPC directly.
grant execute on function public.rpc_debit_bites_for_meal_analysis(uuid) to authenticated, service_role;
