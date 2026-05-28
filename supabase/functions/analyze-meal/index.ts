// Fresh Start v0.0.2 — analyze-meal Edge Function
//
// Pipeline (Database Schema §10):
//   1. Authenticate the caller via Authorization: Bearer <jwt>
//   2. Download the photo from the meal-photos bucket; SHA-256 the bytes
//   3. Cache check: ai_jobs (user_id, input_sha256, status='success')
//        - hit  → free re-analysis: clone items into a new meals/meal_items
//                 + a fresh ai_jobs row with bites_charged=0, ledger_id=null
//        - miss → continue
//   4. Optimistic Bite debit (rpc_debit_bites_for_meal_analysis)
//   5. createSignedUrl(60s) → OpenAI gpt-4o-mini vision (strict JSON schema)
//   6. On success: insert meals + meal_items + ai_jobs (success), backfill
//      meals.ai_job_id and bite_ledger.ref_id, sync profiles.bites_balance
//   7. On AI failure: insert ai_jobs (failed) + refund ledger row (+1),
//      sync profiles.bites_balance, return 502
//
// Errors:
//   401 unauthorized · 400 invalid_image · 402 insufficient_bites · 502 ai_failed

import { createClient, type SupabaseClient } from 'https://esm.sh/@supabase/supabase-js@2.45.4';

import { corsHeaders, jsonHeaders } from './_shared/cors.ts';
import { sha256Hex } from './_shared/sha256.ts';
import {
  analyzeMealPhoto,
  computeCostUsd,
  OPENAI_MODEL,
} from './_shared/openai.ts';
import type {
  AnalyzedItem,
  AnalyzeOutput,
  AnalyzeRequest,
  AnalyzeResponse,
  MealType,
} from './_shared/types.ts';

const SUPABASE_URL = Deno.env.get('SUPABASE_URL')!;
const SUPABASE_SERVICE_ROLE_KEY = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY')!;
const OPENAI_API_KEY = Deno.env.get('OPENAI_API_KEY') ?? '';

const VALID_MEAL_TYPES: ReadonlySet<MealType> = new Set([
  'breakfast', 'lunch', 'dinner', 'snack',
]);

const json = (status: number, body: unknown) =>
  new Response(JSON.stringify(body), { status, headers: jsonHeaders });

Deno.serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }
  if (req.method !== 'POST') {
    return json(405, { error: 'method_not_allowed' });
  }

  // 1 · Auth ----------------------------------------------------------------
  const jwt = req.headers.get('Authorization')?.replace(/^Bearer\s+/i, '');
  if (!jwt) return json(401, { error: 'unauthorized' });

  const supabase = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const { data: userResp, error: userErr } = await supabase.auth.getUser(jwt);
  if (userErr || !userResp?.user) return json(401, { error: 'unauthorized' });
  const userId = userResp.user.id;

  // Parse + validate body --------------------------------------------------
  let body: AnalyzeRequest;
  try {
    body = await req.json();
  } catch {
    return json(400, { error: 'invalid_image' });
  }
  const { photo_path, eaten_at, meal_type, note } = body ?? {};
  if (
    typeof photo_path !== 'string' || !photo_path ||
    typeof eaten_at !== 'string' || !eaten_at ||
    typeof meal_type !== 'string' || !VALID_MEAL_TYPES.has(meal_type as MealType)
  ) {
    return json(400, { error: 'invalid_image' });
  }
  if (!photo_path.startsWith(`${userId}/`)) {
    // Path scheme is {user_id}/yyyy-mm-dd/{uuid}.jpg — refuse cross-user reads
    // even though Storage RLS would also reject. Belt and suspenders.
    return json(400, { error: 'invalid_image' });
  }

  // 2 · Download photo + SHA-256 -------------------------------------------
  const dl = await supabase.storage.from('meal-photos').download(photo_path);
  if (dl.error || !dl.data) return json(400, { error: 'invalid_image' });

  const bytes = new Uint8Array(await dl.data.arrayBuffer());
  if (bytes.byteLength === 0) return json(400, { error: 'invalid_image' });
  const hash = await sha256Hex(bytes);

  // 3 · Cache check --------------------------------------------------------
  const cacheLookup = await supabase
    .from('ai_jobs')
    .select('output_json')
    .eq('user_id', userId)
    .eq('input_sha256', hash)
    .eq('status', 'success')
    .order('created_at', { ascending: false })
    .limit(1)
    .maybeSingle();

  if (cacheLookup.data?.output_json) {
    const cachedOutput = cacheLookup.data.output_json as AnalyzeOutput;
    if (cachedOutput?.items?.length) {
      return await handleCacheHit({
        supabase, userId, photo_path, eaten_at,
        meal_type: meal_type as MealType, note, hash,
        items: cachedOutput.items,
      });
    }
  }

  // 4 · Optimistic Bite debit ----------------------------------------------
  const { data: debit, error: debitErr } = await supabase.rpc(
    'rpc_debit_bites_for_meal_analysis',
    { p_user: userId },
  );
  if (debitErr) {
    if ((debitErr.message ?? '').includes('insufficient_bites')) {
      return json(402, { error: 'insufficient_bites' });
    }
    console.error('debit_failed', debitErr);
    return json(500, { error: 'internal_error' });
  }
  const debitRow = (Array.isArray(debit) ? debit[0] : debit) as {
    ledger_id: string;
    balance_after: number;
  };
  const ledgerId = debitRow.ledger_id;
  let balanceAfter = debitRow.balance_after;

  // 5 · Signed URL for OpenAI ----------------------------------------------
  const signed = await supabase.storage
    .from('meal-photos')
    .createSignedUrl(photo_path, 60);
  if (signed.error || !signed.data?.signedUrl) {
    await refundOnFailure({
      supabase, userId, photo_path, hash, ledgerId, balanceAfter,
    });
    return json(400, { error: 'invalid_image' });
  }

  // 6 · OpenAI call --------------------------------------------------------
  let aiOutput: AnalyzeOutput;
  let tokensIn = 0;
  let tokensOut = 0;
  try {
    if (!OPENAI_API_KEY) throw new Error('missing_openai_key');
    const r = await analyzeMealPhoto(OPENAI_API_KEY, signed.data.signedUrl);
    aiOutput = r.output;
    tokensIn = r.usage.tokens_in;
    tokensOut = r.usage.tokens_out;
  } catch (e) {
    console.error('ai_failed', e);
    balanceAfter = await refundOnFailure({
      supabase, userId, photo_path, hash, ledgerId, balanceAfter,
    });
    return json(502, { error: 'ai_failed' });
  }

  // 7 · Persist success ----------------------------------------------------
  const costUsd = computeCostUsd({ tokens_in: tokensIn, tokens_out: tokensOut });

  const { data: mealRow, error: mealErr } = await supabase
    .from('meals')
    .insert({
      user_id: userId,
      eaten_at,
      meal_type,
      source: 'photo',
      photo_url: photo_path,
      note: note ?? null,
    })
    .select('id')
    .single();

  if (mealErr || !mealRow) {
    console.error('meal_insert_failed', mealErr);
    balanceAfter = await refundOnFailure({
      supabase, userId, photo_path, hash, ledgerId, balanceAfter,
    });
    return json(502, { error: 'ai_failed' });
  }
  const mealId = mealRow.id as string;

  const itemRows = aiOutput.items.map((it) => ({
    meal_id: mealId,
    name: it.name,
    qty: it.qty,
    unit: it.unit,
    kcal: it.kcal,
    protein_g: it.protein_g,
    carbs_g: it.carbs_g,
    fats_g: it.fats_g,
    ai_confidence: it.ai_confidence,
    edited_by_user: false,
  }));
  const { error: itemsErr } = await supabase.from('meal_items').insert(itemRows);
  if (itemsErr) {
    console.error('meal_items_insert_failed', itemsErr);
    // Undo the meal row so we don't leave an empty meal hanging.
    await supabase.from('meals').delete().eq('id', mealId);
    balanceAfter = await refundOnFailure({
      supabase, userId, photo_path, hash, ledgerId, balanceAfter,
    });
    return json(502, { error: 'ai_failed' });
  }

  const { data: jobRow } = await supabase
    .from('ai_jobs')
    .insert({
      user_id: userId,
      kind: 'meal_analysis',
      input_ref: photo_path,
      input_sha256: hash,
      output_json: aiOutput,
      model: OPENAI_MODEL,
      tokens_in: tokensIn,
      tokens_out: tokensOut,
      cost_usd: costUsd,
      bites_charged: 1,
      ledger_id: ledgerId,
      status: 'success',
    })
    .select('id')
    .single();

  const aiJobId = jobRow?.id as string | undefined;
  if (aiJobId) {
    await supabase.from('meals').update({ ai_job_id: aiJobId }).eq('id', mealId);
    await supabase.from('bite_ledger').update({ ref_id: aiJobId }).eq('id', ledgerId);
  }

  await supabase
    .from('profiles')
    .update({ bites_balance: balanceAfter })
    .eq('user_id', userId);

  const response: AnalyzeResponse = {
    meal_id: mealId,
    cached: false,
    bites_charged: 1,
    bites_balance_after: balanceAfter,
    items: aiOutput.items,
  };
  return json(200, response);
});

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

async function handleCacheHit(opts: {
  supabase: SupabaseClient;
  userId: string;
  photo_path: string;
  eaten_at: string;
  meal_type: MealType;
  note: string | undefined;
  hash: string;
  items: AnalyzedItem[];
}): Promise<Response> {
  const { supabase, userId, photo_path, eaten_at, meal_type, note, hash, items } = opts;

  const { data: mealRow, error: mealErr } = await supabase
    .from('meals')
    .insert({
      user_id: userId,
      eaten_at,
      meal_type,
      source: 'photo',
      photo_url: photo_path,
      note: note ?? null,
    })
    .select('id')
    .single();

  if (mealErr || !mealRow) {
    console.error('cache_meal_insert_failed', mealErr);
    return json(500, { error: 'internal_error' });
  }
  const mealId = mealRow.id as string;

  const { error: itemsErr } = await supabase.from('meal_items').insert(
    items.map((it) => ({
      meal_id: mealId,
      name: it.name,
      qty: it.qty,
      unit: it.unit,
      kcal: it.kcal,
      protein_g: it.protein_g,
      carbs_g: it.carbs_g,
      fats_g: it.fats_g,
      ai_confidence: it.ai_confidence,
      edited_by_user: false,
    })),
  );
  if (itemsErr) {
    await supabase.from('meals').delete().eq('id', mealId);
    return json(500, { error: 'internal_error' });
  }

  const { data: jobRow } = await supabase
    .from('ai_jobs')
    .insert({
      user_id: userId,
      kind: 'meal_analysis',
      input_ref: photo_path,
      input_sha256: hash,
      output_json: { items },
      model: OPENAI_MODEL,
      tokens_in: 0,
      tokens_out: 0,
      cost_usd: 0,
      bites_charged: 0,
      ledger_id: null,
      status: 'success',
    })
    .select('id')
    .single();

  const aiJobId = jobRow?.id as string | undefined;
  if (aiJobId) {
    await supabase.from('meals').update({ ai_job_id: aiJobId }).eq('id', mealId);
  }

  // Cache hit doesn't change the balance — read the current cached value so
  // the client can update its display without a separate round-trip.
  const balanceAfter = await readCurrentBalance(supabase, userId);

  const response: AnalyzeResponse = {
    meal_id: mealId,
    cached: true,
    bites_charged: 0,
    bites_balance_after: balanceAfter,
    items,
  };
  return json(200, response);
}

/// Records a failed ai_jobs row, inserts a +1 refund ledger row pointing at
/// it, and re-syncs profiles.bites_balance. Returns the new balance.
async function refundOnFailure(opts: {
  supabase: SupabaseClient;
  userId: string;
  photo_path: string;
  hash: string;
  ledgerId: string;
  balanceAfter: number;
}): Promise<number> {
  const { supabase, userId, photo_path, hash, ledgerId, balanceAfter } = opts;

  const { data: failedJob } = await supabase
    .from('ai_jobs')
    .insert({
      user_id: userId,
      kind: 'meal_analysis',
      input_ref: photo_path,
      input_sha256: hash,
      model: OPENAI_MODEL,
      bites_charged: 1,
      ledger_id: ledgerId,
      status: 'failed',
    })
    .select('id')
    .single();

  const failedJobId = failedJob?.id as string | undefined;
  if (failedJobId) {
    await supabase.from('bite_ledger').update({ ref_id: failedJobId }).eq('id', ledgerId);
  }

  const refundedBalance = balanceAfter + 1;
  await supabase.from('bite_ledger').insert({
    user_id: userId,
    delta: 1,
    balance_after: refundedBalance,
    reason: 'refund',
    ref_table: 'ai_jobs',
    ref_id: failedJobId ?? null,
  });

  await supabase
    .from('profiles')
    .update({ bites_balance: refundedBalance })
    .eq('user_id', userId);

  return refundedBalance;
}

async function readCurrentBalance(
  supabase: SupabaseClient,
  userId: string,
): Promise<number> {
  const { data } = await supabase
    .from('bite_ledger')
    .select('balance_after')
    .eq('user_id', userId)
    .order('created_at', { ascending: false })
    .limit(1)
    .maybeSingle();
  return (data?.balance_after as number | undefined) ?? 0;
}
