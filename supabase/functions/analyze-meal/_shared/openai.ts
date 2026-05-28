import type { AnalyzeOutput, UsageStats } from './types.ts';

// gpt-4o-mini pricing (USD per 1M tokens). Pinned here so cost_usd in ai_jobs
// stays stable even if OpenAI list pricing drifts; bump on contract review.
const PRICE_PER_1M_INPUT = 0.15;
const PRICE_PER_1M_OUTPUT = 0.60;

export const OPENAI_MODEL = 'gpt-4o-mini';

const SYSTEM_PROMPT =
  'You are a nutrition estimation assistant. Given a photo of a meal, ' +
  'identify each visible food item and estimate kcal, protein (g), carbs (g), ' +
  'and fats (g) per item using standard food databases (USDA-equivalent). ' +
  'Be conservative — when uncertain, lean toward the median estimate, not the ' +
  'maximum. Always return at least one item.';

const RESPONSE_SCHEMA = {
  type: 'object',
  properties: {
    items: {
      type: 'array',
      items: {
        type: 'object',
        properties: {
          name: { type: 'string' },
          qty: { type: 'number' },
          unit: { type: 'string' },
          kcal: { type: 'integer' },
          protein_g: { type: 'number' },
          carbs_g: { type: 'number' },
          fats_g: { type: 'number' },
          ai_confidence: { type: 'number', minimum: 0, maximum: 1 },
        },
        required: [
          'name',
          'qty',
          'unit',
          'kcal',
          'protein_g',
          'carbs_g',
          'fats_g',
          'ai_confidence',
        ],
        additionalProperties: false,
      },
    },
  },
  required: ['items'],
  additionalProperties: false,
} as const;

export interface AnalyzeResult {
  output: AnalyzeOutput;
  usage: UsageStats;
}

export function computeCostUsd(usage: UsageStats): number {
  const inCost = (usage.tokens_in / 1_000_000) * PRICE_PER_1M_INPUT;
  const outCost = (usage.tokens_out / 1_000_000) * PRICE_PER_1M_OUTPUT;
  // Round to 6 decimals to match the numeric(10,6) column.
  return Math.round((inCost + outCost) * 1_000_000) / 1_000_000;
}

/// Calls OpenAI Chat Completions with vision input + JSON-schema strict
/// structured outputs. Throws on any non-2xx, network failure, or parse error
/// so the caller can route to the refund branch.
export async function analyzeMealPhoto(
  apiKey: string,
  signedImageUrl: string,
): Promise<AnalyzeResult> {
  const res = await fetch('https://api.openai.com/v1/chat/completions', {
    method: 'POST',
    headers: {
      Authorization: `Bearer ${apiKey}`,
      'content-type': 'application/json',
    },
    body: JSON.stringify({
      model: OPENAI_MODEL,
      messages: [
        { role: 'system', content: SYSTEM_PROMPT },
        {
          role: 'user',
          content: [
            {
              type: 'image_url',
              image_url: { url: signedImageUrl, detail: 'low' },
            },
          ],
        },
      ],
      response_format: {
        type: 'json_schema',
        json_schema: {
          name: 'meal_items',
          strict: true,
          schema: RESPONSE_SCHEMA,
        },
      },
    }),
  });

  if (!res.ok) {
    const text = await res.text().catch(() => '');
    throw new Error(`openai_http_${res.status}: ${text.slice(0, 500)}`);
  }

  const body = await res.json() as {
    choices: Array<{ message: { content: string } }>;
    usage?: { prompt_tokens?: number; completion_tokens?: number };
  };

  const content = body.choices?.[0]?.message?.content;
  if (!content) throw new Error('openai_empty_content');

  const parsed = JSON.parse(content) as AnalyzeOutput;
  if (!parsed.items?.length) throw new Error('openai_no_items');

  return {
    output: parsed,
    usage: {
      tokens_in: body.usage?.prompt_tokens ?? 0,
      tokens_out: body.usage?.completion_tokens ?? 0,
    },
  };
}
