/**
 * The section of a new product, learnt from the products the app already has.
 *
 * Fixed word rules (importData.ts) only know the words someone wrote down. The
 * catalogue knows far more: thousands of checked names with their sections, in
 * both scripts and with the shops' own spellings. Every store added makes the
 * next one's sections better. A section is given only when the rules and the
 * catalogue agree, or when one of them is plainly sure; otherwise the product
 * stays "Aniqlanmagan" (hidden from sections) and is never labelled by guess.
 */
import type { ProductCategoryId } from './categories.js';
import { importKey, nameWords, type ProductClass } from './importRules.js';
import { HEAD_KINDS, NAME_KINDS, kindRegex } from './kindData.js';

/** Sections by the rule's own label: goods the rules used to leave out, and sections the app got later. */
const LABEL_SECTION: Array<[RegExp, ProductCategoryId]> = [
  [/^gigiyena/i, 'GIGIYENA'],
  [/^bolalar/i, 'BOLALAR'],
  [/o'yinchoq/i, 'OYINCHOQLAR'],
  [/kans/i, 'KANSTOVARLAR'],
  [/elektr|texnika|telefon/i, 'ELEKTRONIKA'],
  [/hayvon/i, 'HAYVONLAR'],
  [/ro'zg'or|idish|uy-/i, 'UY_BUYUMLARI'],
];
export function sectionOfClass(cls: ProductClass | null): ProductCategoryId | null {
  if (!cls) return null;
  return LABEL_SECTION.find(([rx]) => rx.test(cls.label))?.[1] ?? cls.section ?? null;
}

/** What a name is made of: its words, their beginnings (endings differ by case) and the first two together. */
function signs(name: string): string[] {
  const words = nameWords(importKey(name)).filter((w) => w.length >= 2).slice(0, 14);
  const out = new Set<string>();
  words.forEach((w, i) => {
    out.add(w);
    if (w.length >= 5) out.add(`${w.slice(0, 4)}~`);
    if (w.length >= 7) out.add(`${w.slice(0, 6)}~`);
    if (i === 0) out.add(`^${w.slice(0, 5)}`);
    if (i > 0) out.add(`${words[i - 1].slice(0, 5)}+${w.slice(0, 5)}`);
  });
  return [...out];
}

export interface SectionGuess {
  section: ProductCategoryId;
  /** 0–1: how much of the evidence points there. */
  sure: number;
  /** Signs of the name the catalogue has seen. */
  known: number;
}

export class SectionLearner {
  private counts = new Map<string, Map<ProductCategoryId, number>>();
  private total = new Map<ProductCategoryId, number>();
  private all = 0;

  constructor(products: Array<{ names: Array<string | null | undefined>; section: ProductCategoryId }>) {
    for (const p of products) {
      if (p.section === 'ANIQLANMAGAN') continue;
      const seen = new Set<string>();
      for (const n of p.names) if (n) for (const s of signs(n)) seen.add(s);
      if (!seen.size) continue;
      this.total.set(p.section, (this.total.get(p.section) ?? 0) + 1);
      this.all += 1;
      for (const s of seen) {
        const m = this.counts.get(s) ?? new Map<ProductCategoryId, number>();
        m.set(p.section, (m.get(p.section) ?? 0) + 1);
        this.counts.set(s, m);
      }
    }
  }

  guess(name: string): SectionGuess | null {
    const sections = [...this.total.keys()];
    if (!sections.length) return null;
    const score = new Map(sections.map((c) => [c, Math.log(this.total.get(c)! / this.all)]));
    let known = 0;
    for (const s of signs(name)) {
      const m = this.counts.get(s);
      if (!m) continue;
      known += 1;
      // a sign seen evenly in every section says nothing; weight it by how one-sided it is
      let sum = 0;
      let top = 0;
      for (const n of m.values()) (sum += n), (top = Math.max(top, n));
      const weight = (top / sum) ** 2 * (s[0] === '^' || s.includes('+') ? 1.2 : 1);
      for (const c of sections) {
        const share = this.total.get(c)! / this.all;
        // how much more often the sign stands in this section than chance would put it there
        score.set(c, score.get(c)! + weight * Math.log(((m.get(c) ?? 0) + 1.5 * share) / ((sum + 1.5) * share)));
      }
    }
    if (!known) return null;
    const list = [...score].sort((a, b) => b[1] - a[1]);
    const norm = list.reduce((x, [, v]) => x + Math.exp(v - list[0][1]), 0);
    return { section: list[0][0], sure: 1 / norm, known };
  }

  /** The section to store: null when nothing is sure (the product then waits in "Aniqlanmagan"). */
  decide(name: string, cls: ProductClass | null): ProductCategoryId | null {
    const text = name.toLowerCase().replace(/ё/g, 'е').replace(/[’‘`ʻʼ]/g, "'").trim();
    const rule = sectionOfClass(cls);
    const g = this.guess(name);
    const head = HEADS.find(([, rx]) => rx.test(text))?.[0] ?? null;
    if (head) {
      // "Шампунь детский" belongs to children, "сок" that the catalogue keeps with dairy stays there
      if (g && g.sure >= 0.9 && g.section === 'BOLALAR' && KIDS.test(text)) return 'BOLALAR';
      return head;
    }
    const kind = KINDS.find(([, rx]) => rx.test(text))?.[0] ?? null;
    if (kind && (kind === rule || kind === g?.section || !g || g.sure < 0.97)) return kind;
    if (!g) return rule;
    if (rule === g.section) return rule;
    if (g.sure >= 0.97 && g.known >= 3) return g.section;
    if (rule && cls!.by === 'rule' && g.sure < 0.9) return rule;
    if (g.sure >= 0.9 && g.known >= 2) return g.section;
    return null;
  }
}
const HEADS = HEAD_KINDS.map(([c, p]) => [c, kindRegex(p)] as const);
const KINDS = NAME_KINDS.map(([c, p]) => [c, kindRegex(p)] as const);
const KIDS = kindRegex("детс|детей|\\bkids|кидс|\\bbaby|бэби|няня|malyutk|малют|неженк|bebi|бебе|humana|юмол|bolalar|болалар");
