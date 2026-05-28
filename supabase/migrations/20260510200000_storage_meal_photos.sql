-- Fresh Start v0.0.2 — Migration 13
-- Private Storage bucket for meal photos. Path scheme: {user_id}/{yyyy-mm-dd}/{uuid}.jpg.
-- Owner-only RLS derived from the first path segment so each user can only
-- read/write objects under their own auth.uid() folder. Public URLs are not
-- generated; consumers must use createSignedUrl.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
    'meal-photos',
    'meal-photos',
    false,
    5 * 1024 * 1024,                       -- 5 MB cap (768px JPEGs are ~150-300 KB)
    array['image/jpeg','image/png','image/webp']
)
on conflict (id) do nothing;

create policy "owner_read_meal_photos"
on storage.objects for select
using (
    bucket_id = 'meal-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "owner_insert_meal_photos"
on storage.objects for insert
with check (
    bucket_id = 'meal-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);

create policy "owner_delete_meal_photos"
on storage.objects for delete
using (
    bucket_id = 'meal-photos'
    and (storage.foldername(name))[1] = (select auth.uid())::text
);
