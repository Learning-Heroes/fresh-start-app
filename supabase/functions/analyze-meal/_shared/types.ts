export type MealType = 'breakfast' | 'lunch' | 'dinner' | 'snack';

export interface AnalyzeRequest {
  photo_path: string;
  eaten_at: string; // ISO timestamptz
  meal_type: MealType;
  note?: string;
}

export interface AnalyzedItem {
  name: string;
  qty: number;
  unit: string;
  kcal: number;
  protein_g: number;
  carbs_g: number;
  fats_g: number;
  ai_confidence: number;
}

export interface AnalyzeOutput {
  items: AnalyzedItem[];
}

export interface AnalyzeResponse {
  meal_id: string;
  cached: boolean;
  bites_charged: 0 | 1;
  bites_balance_after: number;
  items: AnalyzedItem[];
}

export interface UsageStats {
  tokens_in: number;
  tokens_out: number;
}
