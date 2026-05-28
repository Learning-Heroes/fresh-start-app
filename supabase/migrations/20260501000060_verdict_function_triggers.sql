-- Fresh Start v0.0.2 — Migration 08
-- Verdict computation + daily-summary refresh triggers.
-- Verdict bands are locked to the Brand Book §5 rules (perfect / close / off / pending).
-- Refresh is timezone-aware: dates are bucketed using profiles.timezone, not UTC.

-- compute_verdict: pure function, no IO, immutable so the planner can fold it
create or replace function compute_verdict(
    kcal_in int, kcal_out int,
    protein_g int, fats_g int,
    target_kcal int, target_protein int, target_fats int
) returns text language plpgsql immutable as $$
declare
    net int := kcal_in - kcal_out;
    kcal_off numeric;
    protein_off numeric;
    fats_off numeric;
    misses int := 0;
begin
    -- without an active goal we can't grade the day
    if target_kcal is null or target_kcal = 0
       or target_protein is null or target_protein = 0
       or target_fats is null or target_fats = 0 then
        return 'pending';
    end if;

    kcal_off    := abs(net - target_kcal)::numeric / target_kcal;
    protein_off := abs(protein_g - target_protein)::numeric / target_protein;
    fats_off    := abs(fats_g - target_fats)::numeric / target_fats;

    if kcal_off    > 0.15 then misses := misses + 1; end if;
    if protein_off > 0.20 then misses := misses + 1; end if;
    if fats_off    > 0.15 then misses := misses + 1; end if;

    if misses = 0 then return 'perfect'; end if;
    if misses = 1 and kcal_off <= 0.20 then return 'close'; end if;
    return 'off';
end $$;

-- refresh_daily_summary: re-aggregates one (user, date) row from meals/meal_items + activities.
-- Date bucketing uses the user's stored timezone, so a meal logged at 23:30 local stays on the right day.
create or replace function refresh_daily_summary(p_user uuid, p_date date)
returns void language plpgsql as $$
declare
    g goals%rowtype;
    user_tz text;
    agg record;
    kcal_out_total int;
    activities_total int;
begin
    select * into g from goals where user_id = p_user and active = true;
    select timezone into user_tz from profiles where user_id = p_user;
    if user_tz is null then
        user_tz := 'UTC';
    end if;

    select
        coalesce(sum(mi.kcal),0)::int        as kcal_in,
        coalesce(sum(mi.protein_g),0)::int    as protein_g,
        coalesce(sum(mi.carbs_g),0)::int      as carbs_g,
        coalesce(sum(mi.fats_g),0)::int       as fats_g,
        count(distinct m.id)::int             as meals_count
    into agg
    from meals m
    left join meal_items mi on mi.meal_id = m.id
    where m.user_id = p_user
      and (m.eaten_at at time zone user_tz)::date = p_date;

    select
        coalesce(sum(kcal_burned),0)::int,
        count(*)::int
    into kcal_out_total, activities_total
    from activities
    where user_id = p_user
      and (performed_at at time zone user_tz)::date = p_date;

    insert into daily_summaries (
        user_id, date, kcal_in, protein_g, carbs_g, fats_g,
        kcal_out, meals_count, activities_count, verdict, recomputed_at
    )
    values (
        p_user, p_date,
        agg.kcal_in, agg.protein_g, agg.carbs_g, agg.fats_g,
        kcal_out_total, agg.meals_count, activities_total,
        compute_verdict(agg.kcal_in, 0, agg.protein_g, agg.fats_g, g.daily_kcal, g.protein_g, g.fats_g),
        now()
    )
    on conflict (user_id, date) do update set
        kcal_in          = excluded.kcal_in,
        protein_g        = excluded.protein_g,
        carbs_g          = excluded.carbs_g,
        fats_g           = excluded.fats_g,
        kcal_out         = excluded.kcal_out,
        meals_count      = excluded.meals_count,
        activities_count = excluded.activities_count,
        verdict          = excluded.verdict,
        recomputed_at    = now();
end $$;

-- trigger fn: re-aggregate the affected (user, date) when a meal_item changes
create or replace function trg_meal_items_refresh() returns trigger language plpgsql as $$
declare
    m meals%rowtype;
    user_tz text;
begin
    select * into m from meals where id = coalesce(new.meal_id, old.meal_id);
    if m.user_id is null then
        return null;
    end if;
    select timezone into user_tz from profiles where user_id = m.user_id;
    if user_tz is null then
        user_tz := 'UTC';
    end if;
    perform refresh_daily_summary(m.user_id, (m.eaten_at at time zone user_tz)::date);
    return null;
end $$;

create trigger meal_items_refresh
after insert or update or delete on meal_items
for each row execute function trg_meal_items_refresh();

-- trigger fn: re-aggregate when an activity changes
create or replace function trg_activities_refresh() returns trigger language plpgsql as $$
declare
    a_user uuid;
    a_at timestamptz;
    user_tz text;
begin
    a_user := coalesce(new.user_id, old.user_id);
    a_at   := coalesce(new.performed_at, old.performed_at);
    select timezone into user_tz from profiles where user_id = a_user;
    if user_tz is null then
        user_tz := 'UTC';
    end if;
    perform refresh_daily_summary(a_user, (a_at at time zone user_tz)::date);
    return null;
end $$;

create trigger activities_refresh
after insert or update or delete on activities
for each row execute function trg_activities_refresh();
