-- Fresh Start v0.0.2 — Migration 04
-- Bites economy: catalog of purchasable packs, IAP receipts, and append-only ledger.
-- The ledger snapshots balance_after on each row so audits don't require summing the whole history.

-- bite_packs: SKUs available in the store; price_usd_cents is the canonical price
create table bite_packs (
    id uuid primary key default gen_random_uuid(),
    sku text unique not null,
    name text not null,
    bites int not null,
    price_usd_cents int not null,
    apple_product_id text,
    google_product_id text,
    active boolean default true
);

-- bite_purchases: one row per IAP transaction; idempotent on (store, store_txn_id) and revenuecat_event_id
create table bite_purchases (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references profiles on delete cascade,
    pack_id uuid not null references bite_packs,
    bites int not null,
    price_paid_cents int not null,
    store text check (store in ('apple','google','signup_bonus')),
    store_txn_id text,
    revenuecat_event_id text unique,
    status text check (status in ('pending','active','refunded','revoked')),
    purchased_at timestamptz default now(),
    unique(store, store_txn_id)
);

-- bite_ledger: append-only balance changes; delta + balance_after snapshot per row
create table bite_ledger (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references profiles on delete cascade,
    delta int not null,
    balance_after int not null,
    reason text not null check (reason in ('purchase','signup_bonus','meal_analysis','refund','admin_grant')),
    ref_table text,
    ref_id uuid,
    created_at timestamptz default now()
);
