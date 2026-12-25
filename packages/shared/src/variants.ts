/**
 * Flavour cards: the same product (same brand, same size, about the same
 * price) in several flavours or kinds is shown as ONE card with the flavours
 * inside. Every flavour stays its own product (own prices, photo, cart line);
 * the database only stores which products belong together (ProductVariant).
 *
 * The card's title and each flavour's label are worked out here from the
 * names, so they follow every correction of a name by themselves.
 */

import { toUzbekLatin } from './script.js';

/** Pack sizes: "0,5 L", "500 ml", "120 dona", "20*1,8 g". The card shows the size once. */
const SIZE = /(?:\d+\s?[x×х*]\s?)?\d+(?:[.,]\d+)?\s?(?:kg|gr|g|ml|mg|litr|lt|l|dona|sht|pcs|pc|кг|гр|г|мл|литр|лт|л|шт|дона|та)(?![\p{L}\p{N}])\.?/giu;

/** One spelling for comparing words: small letters, Latin script ("Динай" = "Dinay"). */
const folded = new Map<string, string>();
const fold = (w: string): string => {
  let f = folded.get(w);
  if (f === undefined) {
    f = toUzbekLatin(w).toLowerCase();
    if (folded.size > 50_000) folded.clear();
    folded.set(w, f);
  }
  return f;
};
const foldAll = (list: string) => new Set(list.split(' ').map(fold));

/** Kinds of drink: part of the title when all flavours share them, never a flavour. */
const KIND = foldAll('ichimlik ichimligi sharbat sharbati sharbatli nektar nektari напиток сок нектар ичимлик ичимлиги шарбат шарбати шарбатли нектари juice drink');

/** Store spellings of a flavour that shoppers know under another one. */
const SPELLING: Record<string, string> = { onor: 'anor', онор: 'анор' };

/** Packaging and filler words: they don't tell one flavour from another. */
const NOISE = foldAll(
  "ta'mli tamli ta'mi tamlio ta'm taъмли таъмли таъми вкусом вкус со с с/б ж/б va ва и and with " +
  'pet butilka butilkada butilkali alyuminiy temir banka bankada tetra pak pakda paket paketda shisha qutida quti stakanda plastik karton ' +
  'пет бутилка бутылка бутылке бутилкада алюминий алюминиевая темир банка банкада банке тетра пак пакет пакете шиша стекло қутида стаканда пластик картон ' +
    'butilkasi bottle can box pack banishniy banichniy',
);

const words = (name: string): string[] =>
  name
    .replace(SIZE, ' ')
    .replace(/[‘’ʻʼ`´]/g, "'")
    .split(/(?:,(?!\d)|[\s()"«»;])+/)
    .filter((w) => /[\p{L}\p{N}%]/u.test(w));

export interface VariantNames {
  /** "Dinay 0,5 L": the words every flavour shares, then the pack size. */
  title: string;
  /** For each given name: "nok", "olma-qulupnay"; null when the name says no flavour. */
  labels: Array<string | null>;
}

/** Title of the shared card and the label of each flavour, from their full names (same language). */
export function variantNames(names: string[]): VariantNames {
  const split = names.map(words);
  const sets = split.map((ws) => new Set(ws.map(fold)));
  const need = Math.max(2, Math.ceil(names.length * 0.6));
  const count = (w: string) => sets.filter((s) => s.has(w)).length;

  // The words most of the names share, in the order of the name that has the most of them.
  const score = split.map((ws) => new Set(ws.map(fold).filter((w) => count(w) >= need)).size);
  // Among equals, the name that starts like most of the others ("Milka plitka", not "plitka Milka").
  const firsts = split.map((ws) => (ws[0] ? split.filter((o) => o[0] && fold(o[0]) === fold(ws[0])).length : 0));
  const rank = score.map((n, i) => n * 1000 + firsts[i]);
  const base = split[rank.indexOf(Math.max(...rank))] ?? [];
  const seen = new Set<string>();
  const shared = base.filter((w) => {
    const f = fold(w);
    if (seen.has(f) || count(f) < need) return false;
    seen.add(f);
    return true;
  });
  const titleWords = shared.filter((w) => !NOISE.has(fold(w)));
  const size = names.map((n) => n.match(SIZE)?.at(-1)?.trim()).find(Boolean) ?? '';
  // Nothing shared but the size (names in two scripts): the shortest name speaks for the card.
  const shortest = [...names].sort((a, b) => a.length - b.length)[0] ?? '';
  const title = titleWords.length > 0 ? `${titleWords.join(' ')}${size ? ` ${size}` : ''}` : shortest;

  const labels = split.map((ws) => {
    const own = ws
      .filter((w) => !seen.has(fold(w)) && !NOISE.has(fold(w)) && !KIND.has(fold(w)))
      .map((w) => SPELLING[w.toLowerCase()] ?? w);
    if (own.length === 0) return null;
    const label = own.join(' ');
    return label[0].toUpperCase() + label.slice(1);
  });
  return { title, labels };
}
