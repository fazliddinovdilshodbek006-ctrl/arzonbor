import { generateObject } from 'ai';
import { z } from 'zod';

const translationSchema = z.object({
  ru: z.string().describe('Product name in Russian, as a Russian-speaking grocery shopper in Uzbekistan would recognize it'),
  en: z.string().describe('Product name in English, as an English-speaking grocery shopper in Uzbekistan would recognize it'),
});

/**
 * Best-effort translation of a product name from Uzbek into Russian/English.
 * Returns null on any failure (no AI Gateway billing set up yet, network
 * error, etc.) — callers must treat translation as optional and never let
 * it block product create/update.
 */
export async function translateProductName(name: string): Promise<{ ru: string; en: string } | null> {
  try {
    const { object } = await generateObject({
      model: 'openai/gpt-5-mini',
      schema: translationSchema,
      maxRetries: 1,
      prompt: `Translate this Uzbek grocery/goods product name into Russian and English. Keep it short and natural — how a shopper would actually search for or recognize this item, not a literal word-for-word translation. If the name is already a brand name or a loanword commonly used as-is, keep it as-is.\n\nProduct name (Uzbek): "${name}"`,
    });
    return object;
  } catch (err) {
    console.error(`[translateProductName] failed for "${name}":`, err instanceof Error ? err.message : err);
    return null;
  }
}
