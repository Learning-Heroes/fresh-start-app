-- Fresh Start v0.0.2 — Migration 11
-- Seed the three launch bite packs (snack / meal / feast) with their Apple product IDs.
-- price_usd_cents = the storefront price in cents (199 = $1.99).

insert into bite_packs (sku, name, bites, price_usd_cents, apple_product_id, active) values
    ('bite_snack', 'Snack',  50, 199,  'com.iskrenmitov.freshstart.bites.snack', true),
    ('bite_meal',  'Meal',  200, 599,  'com.iskrenmitov.freshstart.bites.meal',  true),
    ('bite_feast', 'Feast', 500, 1499, 'com.iskrenmitov.freshstart.bites.feast', true);
