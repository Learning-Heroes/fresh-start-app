-- Fresh Start — Migration: add pregnancy fields to profiles
-- See change: openspec/changes/add-pregnancy-onboarding-step/
--
-- Adds the two columns needed to capture pregnancy state during onboarding
-- and to drive the kcal/protein adjustment in GoalEngine.
--
-- `is_pregnant` defaults to false so existing rows remain valid without a
-- backfill; `due_date` is nullable because it is only set when is_pregnant
-- is true. RLS is not changed: the existing `profiles_owner_write`/`_read`
-- policies are `for all`/`for select` on the row, so they already cover
-- every column on the row.

alter table profiles
    add column is_pregnant boolean not null default false,
    add column due_date    date    null;
