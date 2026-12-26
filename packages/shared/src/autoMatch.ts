/**
 * Joining a store's row to the catalogue without a person looking at it.
 *
 * The owner's rule: the brand and the size must be the same, the price the
 * same or a little different. Then
 *  - nothing else differs → one product ("same");
 *  - only the flavour, scent or line differs → another flavour on one card ("flavour");
 *  - anything else → its own product (null).
 * "Clearly different price" is about 70% dearer or more: such a pair with one
 * name is handed back as "price" and nothing is written until a person says.
 *
 * MatchIndex.find (importRules.ts) also returns pairs "to look at"; here a
 * doubt is never joined: a wrong pair shows a shopper another product's price.
 */
import { DESCRIPTION_WORDS, FLAVOR_SYNONYMS, PURPOSE_WORDS, VARIANT_WORDS } from './importData.js';
import { alike, importKey, lookupKeys, matchParts, nameSizes, soundKey, type CatalogueItem } from './importRules.js';

/** What kind of thing a word names, as importKey stems. Two names saying different kinds are never one product. */
const TYPE_STEMS: Array<[type: string, pattern: string]> = [
  ['drink', 'napit|icimlik|limonad|gazirov|gazlan|gazsiz|negazir|energet|kompot|mors$|kvas'],
  ['juice', 'sok$|soki$|sarbat|juice|juis|nektar|sokosoder'],
  ['water', 'suv$|suvi$|voda$|vodi$|vater$|mineral'],
  ['icecream', 'morojen|marojen|morojna|maroj|moroj|muzkaym|eskimo'],
  ['cookie', 'pecen|picen|kuki$|kukis|biskvit|kreker|kraker|suska'],
  ['wafer', 'vafl|vafel|veyfer|ueyfer|vafer'],
  ['choco', 'sokolad|cokolat|sakalad|batonc'],
  ['candy', 'konfet|kanfet|kandol|draje|ledenc|iris$|iriska'],
  ['marmalade', 'marmel|jele'],
  ['zefir', 'zefir|marsmel|pastil'],
  ['gum', 'jevat|jvack|jvacka|zvack|sakic|rezink'],
  ['chips', 'cips'],
  ['suhari', 'suhar|kiries|grenk|ghrenk'],
  ['cereal', 'hlop|muslisi|musli$|zavtrak'],
  ['cake', 'pirojn|tort$|torti$|keks|rulet|kruasan|ekler'],
  ['tea', 'coy$|coyi$|cay$|caya$|tea$'],
  ['coffee', 'kofe$|kofesi|kahva|cofe'],
  ['cocoa', 'kakao'],
  ['milk', 'sut$|suti$|molok|malak|malok'],
  ['condensed', 'sgus|kuyultir'],
  ['kefir', 'kefir'],
  ['katik', 'katik|kattik'],
  ['ayran', 'ayron|ayran'],
  ['yogurt', 'ogurt|yogurt|yugurt'],
  ['smetana', 'smetan'],
  ['curd', 'tvorog|tvoroj|tvarog'],
  ['sirok', 'sirok|sirki'],
  ['cheese', 'sir$|sira$|sirom$|pislok|pislog|mocarel|brinz'],
  ['butter', 'sariog|slivocnoe'],
  ['margarine', 'margar|spred'],
  ['cream', 'kaymok|slivk'],
  ['mayo', 'maonez|mayonez|mayanez'],
  ['ketchup', 'ketcup|kecup'],
  ['tomato', 'tomatnaya|tomat pasta'],
  ['sauce', 'sous|sos$'],
  ['oil', 'maslo$|masla$|og$|ogi$|podsoln'],
  ['pasta', 'makaron|makoron|spaget|vermis|rojki'],
  ['noodle', 'laps|lagmon|ramen|ramun'],
  ['flour', 'un$|muka$'],
  ['sugar', 'sakar$|sahar$|rafinad'],
  ['salt', 'tuz$|sol$'],
  ['spice', 'priprav|speci|zirav|specy'],
  ['vinegar', 'sirka|uksus'],
  ['jam', 'jem$|djem|varen|povidl|murabo'],
  ['honey', 'asal$|med$'],
  ['canned', 'konserv'],
  ['stew', 'tuson|tusen'],
  ['sausage', 'kolbas|sosisk|sosiski|sardel|vetcin|salam|servelat'],
  ['dumpling', 'pelmen|cucvar|manti$|vareniki'],
  ['babyfood', 'smes|aralasm|kasa$|kasi$|kasasi|botka'],
  ['puree', 'pure$|puresi'],
  ['diaper', 'podguz|taglik|trusik|pampers'],
  ['pads', 'proklad'],
  ['wipes', 'salfet|salfet'],
  ['towel', 'poloten'],
  ['tpaper', 'hojathona kogozi|bumag|kogoz'],
  ['shampoo', 'sampun'],
  ['balm', 'balzam|kondicion|opolask|konditsion|conditioner|kondisioner'],
  ['mask', 'maska|maski|nikob'],
  ['soap', 'milo$|sovun'],
  ['gel', 'gel$|geli$'],
  ['cream2', 'krem$|kremi$|loson'],
  ['deo', 'dezodor|antipers|deo$'],
  ['perfume', 'atir$|atiri$|parf|duhi$|odekol'],
  ['toothbrush', 'cotk|cetk|setka$|scotk'],
  ['toothpaste', 'zubnaya|tis pasta'],
  ['powder', 'poros|paros|kukun|stiraln'],
  ['softener', 'smyagcit|yumsatgic'],
  ['bleach', 'otbeliv|belizna|okartir'],
  ['dish', 'posud'],
  ['cleaner', 'cistyas|tozala|moyus'],
  ['freshener', 'osvej|osvij|havo$'],
  ['dye', 'kraska|boyo'],
  ['razor', 'britv|stanok|ustara|lezvi'],
  ['sponge', 'gubka|gupka|mocalk'],
  ['bag', 'paket$|paketi$'],
  ['toy', 'igrus|oyincok|uyincok|kukla|masinka'],
  ['pet', 'korm$|mausuk|kosek|sobak|kucuk'],
  ['sock', 'noski|paypok'],
  ['pen', 'rucka|kalam|karandas|marker|flomast'],
  ['notebook', 'tetrad|daftar|bloknot|albom'],
  ['lamp', 'lamp|laboc'],
  ['battery', 'batare'],
];
const TYPES = TYPE_STEMS.map(([t, p]) => [t, new RegExp(`^(?:${p})`)] as const);
/** Kinds one product may be called by in different stores. */
const NEAR: string[][] = [
  ['drink', 'juice'],
  ['drink', 'water'],
  ['drink', 'tea'],
  ['drink', 'milk'],
  ['candy', 'choco'],
  ['candy', 'marmalade'],
  ['cookie', 'cake'],
  ['gel', 'powder'],
  ['balm', 'softener'],
  ['cleaner', 'gel'],
  ['cleaner', 'powder'],
  ['cleaner', 'dish'],
  ['dish', 'gel'],
  ['curd', 'cheese'],
  ['curd', 'sirok'],
  ['babyfood', 'milk'],
  ['pasta', 'noodle'],
  ['spice', 'vinegar'],
  ['spice', 'salt'],
  ['canned', 'stew'],
  ['condensed', 'milk'],
  ['gel', 'soap'],
].map((x) => x.sort());
const NEAR_SET = new Set(NEAR.map((x) => x.join('|')));

/** Words that add nothing: pack, origin, standard, "assorted", "for", "with". */
const NOISE = new Set([
  ...DESCRIPTION_WORDS,
  ...'asorti asortiment asort masla iz so po dlya for d m p n k u gost gosti st sht sth prizma tba tbs tetrapak pak vakum kontrol dekoe dekaya dekiy dekie pitanie pitaniya produkt produkti izdelie izdeliya makaronie tovar tovari kancelyarskie bitovaya texnika sredstvo sredstva mitya posudi stirki volos vozduha belya so vkus vkusom vkusi aromat aromatom nacinkoy nacinka kusokami gotoviy brik brike briket eriydigan rastvorimiy rastvorimaya sublimirovaniy sublimaciyalangan listovoy bargli yulduzca zelezo jb sb banis banka bankada katta kadok kadokda karobka karobkada kutida zip doypak plitka plitocniy vesovoy vesovie tarozi yangi noviy novaya rosiya rasiya uzbekistan turkiya turciya hitoy kitay kitayskaya eron iran koreya hojathona suhaya suhoy kuruk uyga uy ribnie ribniy konservi klasiceskiy klasiceskaya klasiceskoe klasiceskie original orginal orijinal clasic klasik premium ananaviy tradicioniy naturalniy naturalnaya natural tabiy tabiiy sterilizovanoe pasterizovanoe yogli yogliligi tetiklantiruvci tuyimli umumiy universal universalniy sampuni dona dana'.split(' ').map((w) => importKey(w)),
]);
const FLAVOUR = new Map<string, string>();
for (const [name, forms] of Object.entries(FLAVOR_SYNONYMS)) for (const f of [name, ...forms]) FLAVOUR.set(importKey(f), importKey(name));
/** Words that make a product for somebody else or for another job: never one card. */
const FOR_WHOM: Array<[string, RegExp]> = [
  ['men', /^(men|erkak|erkaklar|mujskoy|mujskiy|mujskaya|mujcin|muj|for men)$/],
  ['women', /^(vomen|ayol|ayollar|jenskiy|jenskaya|jenskoy|jensin|jen|aol)$/],
  ['kids', /^(kids|baby|bebi|detsk|detsk[a-z]+|detey|deti|bola|bolalar|junior|detisk[a-z]*)$/],
  ['girls', /^(devoc[a-z]*|kizlar)$/],
  ['boys', /^(malcik[a-z]*|ogil|ogilar)$/],
  ['car', /^avto[a-z]*$/],
  ['shoe', /^(obuv|obuvi|poyabzal)$/],
  ['color', /^(color|kolor|cvetnogo|cvetnoy|rangli)$/],
];
const SIZE_WORD = /^(mini|midi|maksi|kata|kicik|orta|smal|big|small|bolsoy|malenkiy|extra)$/;
/** Words that never name a brand on their own. */
const COMMON = new Set([
  ...VARIANT_WORDS,
  ...PURPOSE_WORDS,
  ...'plus magnolia magnoliya rayhon roza ideal best royal gold family super ekstra ultra aktiv aktive fres fresh dream lux luks prestij master profesional professional standart eko bio jidkiy jidkoe suyuk detsvo domasniy domasnaya mevali fruktoviy frukti luciy duo trio max maks mikro soft energi energy zasita svejest cistota cistiy cistaya nabor komplekt dizayn dekor olivkovoe olivkoviy zaytun podsolnecnoe rastitelnoe pahta amerikan amerikanskiy american tog zubnoy zubnaya musor musora musr toster tosterniy salat domik oltin zoloto kristal real derevenskiy derevenskoe original'.split(' ').map((w) => importKey(w)),
]);
const isBrandWord = (w: string) => w.length >= 3 && !COMMON.has(w) && !/\d/.test(w);

const typeOf = (w: string) => {
  for (const [t, rx] of TYPES) if (rx.test(w)) return t;
  return null;
};

/** A word that only says the kind of goods or the pack: no use as a flavour's name. */
export function isPlainWord(word: string): boolean {
  const w = importKey(word);
  return !w || (w.split(' ').length === 1 && !FLAVOUR.has(w) && (NOISE.has(w) || typeOf(w) !== null || PLAIN.has(w)));
}
const PLAIN = new Set('va bilan ucun soc sovuk isik kir yuvis tozalas vositasi vositalari idis havo nam tis suyuk ta'.split(' '));

export interface NameFeatures {
  /** Name words left when kind, flavour, pack and filler are taken out: brand and line. */
  words: string[];
  types: Set<string>;
  flavours: Set<string>;
  whom: string;
  sizeWord: string;
  pack: string | null;
  sizes: Array<{ v: string; c?: string }>;
  nums: string;
}

export function nameFeatures(name: string): NameFeatures {
  const key = importKey(name);
  const parts = matchParts(key);
  const words: string[] = [];
  const types = new Set<string>();
  const flavours = new Set<string>();
  const whom = new Set<string>();
  let sizeWord = '';
  let pack = parts.pack;
  if (/(^| )(c b|s b)( |$)/.test(key)) pack ??= 'glass';
  if (/(^| )(j b|banis)( |$)/.test(key)) pack ??= 'can';
  for (const raw of parts.words) {
    // a digit stuck to a name by the till ("Musaffo1", "Flint1")
    const w = /^[a-z]{4,}\d$/.test(raw) ? raw.slice(0, -1) : raw;
    const who = FOR_WHOM.find(([, rx]) => rx.test(w));
    if (who) {
      whom.add(who[0]);
      continue;
    }
    if (SIZE_WORD.test(w)) sizeWord = w === 'kata' ? '' : w;
    const f = FLAVOUR.get(w);
    if (f) {
      flavours.add(f);
      continue;
    }
    const t = typeOf(w);
    if (t) {
      types.add(t);
      continue;
    }
    if (NOISE.has(w) || w.length < 2) continue;
    words.push(w);
  }
  const sizes = nameSizes(key);
  return { words, types, flavours, whom: [...whom].sort().join(), sizeWord, pack, sizes, nums: sizes.map((x) => x.v).join('|') };
}

export interface AutoMatch {
  productId: string;
  kind: 'same' | 'flavour' | 'price';
  /** How many times dearer the dearer price is. */
  gap: number;
}

type Item = NameFeatures & { id: string; key: string; prices: number[] };

/** From here on two prices are "clearly different" (the owner's 70–80%). */
export const CLEARLY_DIFFERENT = 1.7;

const median = (list: number[]) => [...list].sort((a, b) => a - b)[Math.floor((list.length - 1) / 2)];
const ratio = (a: number, b: number) => Math.max(a / b, b / a);

function typesClash(a: Set<string>, b: Set<string>): boolean {
  if (!a.size || !b.size) return false;
  for (const x of a) for (const y of b) if (x === y || NEAR_SET.has(x < y ? `${x}|${y}` : `${y}|${x}`)) return false;
  return true;
}

/** Same pack: every number agrees and weight is not compared with volume above a litre/kilo. */
function sameSizes(a: NameFeatures, b: NameFeatures): boolean {
  if (a.nums !== b.nums) return false;
  return a.sizes.every((x, i) => {
    const y = b.sizes[i];
    if (!x.c || !y.c || x.c === y.c) return true;
    return x.c !== 'c' && y.c !== 'c' && Number(x.v) < 1000;
  });
}
const measured = (f: NameFeatures) => f.sizes.some((x) => x.c === 'm' || x.c === 'v' || x.c === 'c');

/** Removes the words both names share (misspellings and glued words included); returns how many were shared. */
function subtract(a: string[], b: string[], ownWord: (w: string) => boolean): { a: string[]; b: string[]; shared: string[] } {
  const left = new Set(a);
  const right = new Set(b);
  const shared: string[] = [];
  for (const w of a) if (right.has(w)) (left.delete(w), right.delete(w), shared.push(w));
  for (const w of [...left]) {
    const v = [...right].find((x) => w.length >= 4 && x.length >= 4 && !(ownWord(w) && ownWord(x)) && (alike(w, x, 80) || alike(soundKey(w), soundKey(x), 84)));
    if (v) (left.delete(w), right.delete(v), shared.push(w));
  }
  for (const [one, two] of [[left, right], [right, left]] as const) {
    for (const w of [...one]) {
      const list = [...two];
      const hit = list.flatMap((x) => list.filter((y) => y !== x).map((y) => [x, y])).find(([x, y]) => alike(x + y, w, 92));
      if (hit) (one.delete(w), two.delete(hit[0]), two.delete(hit[1]), shared.push(w));
    }
  }
  return { a: [...left], b: [...right], shared };
}

export class AutoMatcher {
  private items: Item[] = [];
  private byWord = new Map<string, number[]>();
  /** Brand (first name word) → the kinds of goods the catalogue sells under it. */
  private brandKinds = new Map<string, Map<string, number>>();

  /** How many products use a word: "ariel" and "aprel" are both common, so neither is a misspelling of the other. */
  private freq = new Map<string, number>();
  private ownWord = (w: string) => (this.freq.get(w) ?? 0) >= 4;

  constructor(catalogue: CatalogueItem[]) {
    for (const c of catalogue) this.add(c);
  }

  add(c: CatalogueItem): void {
    const seen = new Set<string>();
    const used = new Set<string>();
    for (const name of [c.name, ...(c.names ?? [])]) {
      if (!name) continue;
      const key = importKey(name);
      if (!key || seen.has(key)) continue;
      seen.add(key);
      const f = nameFeatures(name);
      for (const w of f.words) used.add(w);
      const i = this.items.push({ ...f, id: c.id, key, prices: c.prices }) - 1;
      for (const w of f.words.slice(0, 2)) {
        if (!isBrandWord(w) || !f.types.size) continue;
        const kinds = this.brandKinds.get(w) ?? new Map<string, number>();
        for (const t of f.types) kinds.set(t, (kinds.get(t) ?? 0) + 1);
        this.brandKinds.set(w, kinds);
      }
      // names made only of kind and flavour words ("Banan", "Qora choy") are found by those
      const keys = f.words.length ? f.words : [...f.flavours, ...f.types].map((x) => `=${x}`);
      for (const w of new Set(keys)) {
        for (const k of w[0] === '=' ? [w] : lookupKeys(w)) {
          const list = this.byWord.get(k);
          if (list) list.push(i);
          else this.byWord.set(k, [i]);
        }
      }
    }
    for (const w of used) this.freq.set(w, (this.freq.get(w) ?? 0) + 1);
  }

  /** `byWeight`: sold by the kilo, so the size is the kilo itself. */
  find(names: string[], price: number, byWeight = false, skip?: (productId: string) => boolean): AutoMatch | null {
    let best: { score: number; res: AutoMatch } | null = null;
    const done = new Set<string>();
    for (const name of names) {
      const key = importKey(name);
      if (!key || done.has(key)) continue;
      done.add(key);
      const f = nameFeatures(name);
      const keys = f.words.length ? f.words : [...f.flavours, ...f.types].map((x) => `=${x}`);
      const cand = new Set<number>();
      for (const w of new Set(keys)) for (const k of w[0] === '=' ? [w] : lookupKeys(w)) for (const i of this.byWord.get(k) ?? []) cand.add(i);
      for (const i of cand) {
        const it = this.items[i];
        if (!it.prices.length || skip?.(it.id)) continue;
        if (!sameSizes(f, it)) continue;
        if (f.whom !== it.whom || f.sizeWord !== it.sizeWord) continue;
        if (f.pack && it.pack && f.pack !== it.pack) continue;
        if (typesClash(f.types, it.types)) continue;
        const gap = Math.min(...it.prices.map((p) => ratio(price, p)), ratio(price, median(it.prices)));
        const d = subtract(f.words, it.words, this.ownWord);
        const fa = [...f.flavours].filter((x) => !it.flavours.has(x));
        const fb = [...it.flavours].filter((x) => !f.flavours.has(x));
        const sized = measured(f) && measured(it);
        const res = key === it.key && gap <= 1.2 && (sized || f.words.length > 1) ? 'same' : this.judge(f, it, d, fa, fb, gap, sized, byWeight);
        if (!res) continue;
        const score = (res === 'same' ? 1000 : res === 'flavour' ? 500 : 0) + d.shared.length * 20 - (d.a.length + d.b.length) * 15 - (fa.length + fb.length) * 6 - (gap - 1) * 30;
        if (!best || score > best.score) best = { score, res: { productId: it.id, kind: res, gap } };
      }
    }
    return best?.res ?? null;
  }

  private judge(
    f: NameFeatures,
    it: Item,
    d: { a: string[]; b: string[]; shared: string[] },
    fa: string[],
    fb: string[],
    gap: number,
    sized: boolean,
    byWeight: boolean,
  ): AutoMatch['kind'] | null {
    const names = d.shared.filter(isBrandWord).length;
    const equal = !d.a.length && !d.b.length && !fa.length && !fb.length;
    if (equal) {
      if (sized) return !names ? null : gap < CLEARLY_DIFFERENT ? 'same' : 'price';
      if (byWeight) return names + f.flavours.size > 0 && gap <= 1.3 ? 'same' : null;
      // no size in either name: brand and kind must both be said, and the price about the same
      const kinds = f.types.size > 0 && it.types.size > 0;
      return (names >= 2 || (names === 1 && kinds)) && gap <= 1.2 ? 'same' : null;
    }
    if (!sized || !names || gap > 1.25) return null;
    // one name only says more ("Olivia" / "Olivia magnoliya"), or each names its own flavour
    if ((d.a.length && d.b.length) || d.a.length + d.b.length > 2) return null;
    // the brand opens both names; a word in the middle ("Ice Gold magnum" / "Magnum") is only a likeness
    const opens = (x: NameFeatures) => x.words.slice(0, 1).some((w) => d.shared.some((y) => y === w || alike(y, w, 80)));
    if (names < 2 && !(opens(f) && opens(it))) return null;
    // both must be the same kind of thing: said by both, or the brand sells only that kind
    if (!f.types.size || !it.types.size) {
      if (names >= 2 && !f.types.size && !it.types.size) return 'flavour';
      if (!f.types.size && !it.types.size) return null;
      const kinds = this.brandKinds.get(it.words[0] ?? '') ?? this.brandKinds.get(f.words[0] ?? '');
      if (!kinds) return null;
      const said = f.types.size ? f.types : it.types;
      let all = 0;
      let near = 0;
      for (const [t, n] of kinds) {
        all += n;
        if (!typesClash(said, new Set([t]))) near += n;
      }
      if (all < 2 || near / all < 0.9) return null;
    }
    return 'flavour';
  }
}
