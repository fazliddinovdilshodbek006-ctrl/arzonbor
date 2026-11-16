import { localizedProductName as sharedLocalizedProductName, type ProductDto } from '@arzonbor/shared';

/**
 * Store catalogues arrive with names partly in Cyrillic ("7 Утра, каширланган
 * фольга 200 g") while the whole Uzbek interface is in Latin script. For the
 * Uzbek language we show such names in Latin letters. Only what is drawn on
 * screen changes: the stored name, search and the admin panel are untouched.
 */
const LOWER: Record<string, string> = {
  а: 'a', б: 'b', в: 'v', г: 'g', д: 'd', ж: 'j', з: 'z', и: 'i', й: 'y', к: 'k',
  л: 'l', м: 'm', н: 'n', о: 'o', п: 'p', р: 'r', с: 's', т: 't', у: 'u', ф: 'f',
  х: 'x', ц: 'ts', ч: 'ch', ш: 'sh', щ: 'sh', ъ: "'", ы: 'i', ь: '', э: 'e',
  ё: 'yo', ю: 'yu', я: 'ya',
  // Uzbek letters
  ў: "o'", қ: 'q', ғ: "g'", ҳ: 'h',
};

const CYRILLIC = /[Ѐ-ӿ]/;
const VOWELS = 'аеёиоуэюяўыАЕЁИОУЭЮЯЎЫ';

export function latinizeUzbek(text: string): string {
  if (!CYRILLIC.test(text)) return text;
  const chars = [...text];
  let out = '';
  for (let i = 0; i < chars.length; i++) {
    const ch = chars[i];
    const lower = ch.toLowerCase();
    const prev = chars[i - 1];
    let latin: string | undefined;
    if (lower === 'е') {
      // "ye" at the start of a word and after a vowel or ъ/ь (елим → yelim), plain "e" elsewhere (сметана → smetana).
      const startsWord = !prev || !CYRILLIC.test(prev);
      latin = startsWord || VOWELS.includes(prev) || 'ъьЪЬ'.includes(prev) ? 'ye' : 'e';
    } else {
      latin = LOWER[lower];
    }
    if (latin === undefined) {
      out += ch;
      continue;
    }
    if (ch !== lower && latin.length > 0) {
      // Keep the capitalisation: "Ш" → "Sh", but "ШОКОЛАД" → "SHOKOLAD".
      const next = chars[i + 1];
      const allCaps = !!next && next !== next.toLowerCase() && CYRILLIC.test(next);
      latin = allCaps ? latin.toUpperCase() : latin[0].toUpperCase() + latin.slice(1);
    }
    out += latin;
  }
  return out;
}

/** Product name for the current app language; Uzbek names are shown in Latin script. */
export function localizedProductName(product: Pick<ProductDto, 'name' | 'nameRu' | 'nameEn'>, language: 'uz' | 'ru' | 'en'): string {
  const name = sharedLocalizedProductName(product, language);
  return language === 'uz' ? latinizeUzbek(name) : name;
}
