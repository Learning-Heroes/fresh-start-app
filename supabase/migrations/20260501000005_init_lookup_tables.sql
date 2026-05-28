-- Fresh Start v0.0.2 — Migration 02
-- Public-read lookup tables for meal categories and activity categories.
-- Seeded with the canonical 4 meal types and 8 activity types from the design system.

-- meal_types: stable codes used as FK from meals.meal_type
create table meal_types (
    code text primary key,
    label_en text not null,
    label_es text not null,
    emoji text not null,
    sort_order int not null default 0,
    active boolean default true
);

-- activity_types: stable codes used as FK from activities.type
create table activity_types (
    code text primary key,
    label_en text not null,
    label_es text not null,
    emoji text not null,
    default_intensity text check (default_intensity in ('low','medium','high')),
    sort_order int not null default 0,
    active boolean default true
);

insert into meal_types (code, label_en, label_es, emoji, sort_order) values
    ('breakfast', 'Breakfast', 'Desayuno',  '🍳', 10),
    ('lunch',     'Lunch',     'Comida',    '🥗', 20),
    ('dinner',    'Dinner',    'Cena',      '🍝', 30),
    ('snack',     'Snack',     'Tentempié', '🍪', 40);

insert into activity_types (code, label_en, label_es, emoji, default_intensity, sort_order) values
    ('run',     'Run',     'Correr',    '🏃',   'medium', 10),
    ('gym',     'Gym',     'Gimnasio',  '🏋️', 'high',   20),
    ('cycling', 'Cycling', 'Ciclismo',  '🚴',   'medium', 30),
    ('walk',    'Walk',    'Caminar',   '🚶',   'low',    40),
    ('yoga',    'Yoga',    'Yoga',      '🧘',   'low',    50),
    ('swim',    'Swim',    'Natación',  '🏊',   'medium', 60),
    ('hiit',    'HIIT',    'HIIT',      '🔥',   'high',   70),
    ('custom',  'Custom',  'Otro',      '✨',   'medium', 99);
