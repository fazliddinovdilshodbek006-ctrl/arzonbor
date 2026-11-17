import { toUzbekCyrillic } from '@arzonbor/shared';

/**
 * The Uzbek interface in Cyrillic script, made from the Latin texts with the
 * same rules as product names — so there is only one copy of the Uzbek texts
 * to keep up to date. Words the rules can't get right are fixed here.
 */
const FIXES: Array<[RegExp, string]> = [
  // brand names keep their own spelling
  [/Арзонбор/g, 'АрзонБор'],
  [/Чоосе а лангуаге/g, 'Choose a language'],
  [/Commons'dan/g, 'Commons’дан'],
];

// @handles, e-mail and web addresses stay exactly as they are.
const KEEP = /(@[\w.]+|[\w.+-]+@[\w-]+\.[\w.]+|https?:\/\/\S+|\bMini App\b)/g;

export function uzbekToCyrillic(text: string): string {
  let out = text
    .split(KEEP)
    .map((part, i) => {
      if (i % 2 === 1) return part;
      // keep the spaces around the piece (the converter trims them)
      const [, lead, body, trail] = part.match(/^(\s*)([\s\S]*?)(\s*)$/)!;
      return lead + toUzbekCyrillic(body) + trail;
    })
    .join('');
  for (const [re, to] of FIXES) out = out.replace(re, to);
  return out;
}

/** Converts every string in a texts object (functions too: their results are converted). */
export function deepToCyrillic<T>(value: T): T {
  if (typeof value === 'string') return uzbekToCyrillic(value) as T;
  if (typeof value === 'function') {
    const fn = value as unknown as (...args: unknown[]) => unknown;
    return ((...args: unknown[]) => deepToCyrillic(fn(...args))) as T;
  }
  if (Array.isArray(value)) return value.map((v) => deepToCyrillic(v)) as T;
  if (value && typeof value === 'object') {
    return Object.fromEntries(Object.entries(value).map(([k, v]) => [k, deepToCyrillic(v)])) as T;
  }
  return value;
}
