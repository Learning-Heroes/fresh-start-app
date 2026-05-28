-- Fresh Start v0.0.2 — Migration 10
-- Hot-path indexes for the queries the app runs most often:
-- per-user feeds (meals/activities/ledger), idempotency lookup on ai_jobs,
-- weight chart, recent saved-meals picker, support inbox triage.

create index meals_user_eaten_at_desc_idx
    on meals (user_id, eaten_at desc);

create index activities_user_performed_at_desc_idx
    on activities (user_id, performed_at desc);

create index bite_ledger_user_created_at_desc_idx
    on bite_ledger (user_id, created_at desc);

create index ai_jobs_user_input_sha256_idx
    on ai_jobs (user_id, input_sha256);

create index weight_logs_user_date_desc_idx
    on weight_logs (user_id, date desc);

create index saved_meals_user_last_used_at_desc_idx
    on saved_meals (user_id, last_used_at desc nulls last);

create index support_messages_status_created_at_desc_idx
    on support_messages (status, created_at desc);
