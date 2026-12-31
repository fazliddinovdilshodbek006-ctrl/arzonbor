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
import { PRODUCE, alike, importKey, lookupKeys, matchParts, nameSizes, soundKey, type CatalogueItem } from './importRules.js';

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
  ...'asorti asortiment asort masla iz so po dlya for d m p n k u gost gosti st sht sth prizma tba tbs tetrapak pak vakum kontrol dekoe dekaya dekiy dekie pitanie pitaniya produkt produkti izdelie izdeliya makaronie tovar tovari kancelyarskie bitovaya texnika sredstvo sredstva mitya posudi stirki volos vozduha belya so vkus vkusom vkusi aromat aromatom nacinkoy nacinka kusokami gotoviy brik brike briket eriydigan rastvorimiy rastvorimaya sublimirovaniy sublimaciyalangan listovoy bargli yulduzca zelezo jb sb banis banka bankada katta kadok kadokda karobka karobkada kutida zip doypak plitka plitocniy vesovoy vesovie tarozi yangi noviy novaya rosiya rasiya uzbekistan turkiya turciya hitoy kitay kitayskaya eron iran koreya hojathona suhaya suhoy kuruk uyga uy ribnie ribniy konservi klasiceskiy klasiceskaya klasiceskoe klasiceskie original orginal orijinal clasic klasik premium ananaviy tradicioniy naturalniy naturalnaya natural tabiy tabiiy sterilizovanoe pasterizovanoe yogli yogliligi tetiklantiruvci tuyimli umumiy universal universalniy sampuni dona dana kans kanc'.split(' ').map((w) => importKey(w)),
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

/** Fruit, as FLAVOR_SYNONYMS folds them: on a name with no kind of goods it is the fruit itself. */
const FRUIT = new Set('apelsin limon uzum anor saftoli kulupnay olma nok olcha gilos malina mango ananas banan kokos kivi tarvuz qovun laym orik'.split(' ').map((w) => importKey(w)));
/**
 * Produce's grade, size and origin: "katta", "mayda", "arzon", "Turkiya". Two
 * shops' "Apelsin" and "Apelsin Turkiya" may be one thing or two, so such a
 * pair goes to a person, never straight to one card.
 */
const ORIGIN = new Set(
  'mahalliy import rosiya rasiya uzbekistan ozbekiston turkiya turciya hitoy kitay eron iran koreya argentina polsa ukraina moldova tojikiston ozarbayjon azerbayjan afrika ispaniya egipet misr pakistan hindiston toskent'
    .split(' ')
    .map((w) => importKey(w)),
);
const QUAL = new Set([...'katta kata kicik kichik mayda yirik orta ortacha arzon arzoni kimmat kimmati aksiya aksia sort navi'.split(' ').map((w) => importKey(w)), ...ORIGIN]);
/** Colours of produce: white and red onions are two products. */
const COLOUR = new Map<string, string>();
for (const [c, forms] of Object.entries({ ok: 'oq beliy belaya beloe', kizil: 'qizil krasniy krasnaya krasnoe kras', kora: 'qora cerniy cernaya', kok: "ko'k yashil zelyoniy zeleniy goluboe", sarik: 'sariq jeltiy jeltaya jelt', pusti: 'pushti' }))
  for (const w of [c, ...forms.split(' ')]) COLOUR.set(importKey(w), c);
const pick = (f: NameFeatures, set: Set<string> | Map<string, string>) => {
  const all = [...f.words, ...f.flavours, ...f.quals.split(',')].filter((w) => set.has(w));
  return [...new Set(set instanceof Map ? all.map((w) => set.get(w)!) : all)].sort().join();
};
/** Both say one and they say different ones. */
const saysOther = (a: string, b: string) => !!a && !!b && a !== b;
/** "Fruit", "vegetables": on a name that already says which fruit, only the till's section. */
const SECTION_WORDS = new Set('meva mevasi mevalar sabzavot sabzavotlar ovos ovosi frukt frukti'.split(' ').map((w) => importKey(w)));
/** A word saying the row is sold by the piece, bunch or pack (not by the kilo). */
const PIECE_WORDS = new Set('st sht dona upk upak packa pack paket bog vog boglam boglamda bogli vogli boglamli vakum vakuum kadokli kadoklangan'.split(' '));

/**
 * How the name says it is sold, when it says it without a number: "KG" alone =
 * by the kilo, "SHT", "dona", "bog'" (bunch), "pachka" = by the piece.
 * "1 kg" or "10 dona" is a size, not this.
 */
export function unitHint(key: string): 'kg' | 'pc' | null {
  const toks = key.split(/[\s,]+/).map((t) => t.replace(/^\.+|\.+$/g, '')).filter(Boolean);
  let kg = false;
  let pc = false;
  toks.forEach((t, i) => {
    // "1 шт", "1dona": one piece is a way of selling too
    if (/^1(st|sht|dona)$/.test(t) || (t === '1' && /^(st|sht|dona)$/.test(toks[i + 1] ?? ''))) pc = true;
    const afterNumber = i > 0 && /\d$/.test(toks[i - 1]);
    if (afterNumber || /\d/.test(t)) return;
    if (t === 'kg' || t === 'kilo' || t === 'kgli') kg = true;
    else if (PIECE_WORDS.has(t)) pc = true;
  });
  return kg === pc ? null : kg ? 'kg' : 'pc';
}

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
  /** Grade / origin words, sorted ("katta,turkiya"): see QUAL. */
  quals: string;
  /** "kg" or "pc" when the name says how it is sold (see unitHint). */
  unit: 'kg' | 'pc' | null;
  /**
   * Fruit, vegetables, greens: no kind of goods, and a produce word or a fruit
   * as the core. 'strict' = nothing else but grade words; 'loose' = other words
   * too (a variety, a brand, "bog'li").
   */
  produce: 'strict' | 'loose' | null;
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
  const quals = [...new Set(parts.words.filter((w) => QUAL.has(w)))].sort().join();
  const core = words.some((w) => PRODUCE.has(w)) || [...flavours].some((w) => FRUIT.has(w));
  // "MEVA OLMA QIZIL", "мева нок лимонка": the till's section word in front of the fruit
  if (core) for (let i = words.length - 1; i >= 0; i--) if (SECTION_WORDS.has(words[i])) words.splice(i, 1);
  const produce = !core || types.size ? null : words.every((w) => PRODUCE.has(w) || QUAL.has(w)) ? 'strict' : 'loose';
  return { words, types, flavours, whom: [...whom].sort().join(), sizeWord, pack, sizes, nums: sizes.map((x) => x.v).join('|'), quals, unit: unitHint(key), produce };
}

export interface AutoMatch {
  productId: string;
  /**
   * same → one product; flavour → its own product on the same card;
   * price → one name, clearly different price; review → likely the same, but
   * a word differs (grade, origin, "bog'li"): both wait for a person.
   */
  kind: 'same' | 'flavour' | 'price' | 'review';
  /** How many times dearer the dearer price is. */
  gap: number;
  /** review / price: the words only one of the two names has. */
  diff?: string[];
}

type Item = NameFeatures & { id: string; key: string; prices: number[] };

/** From here on a likely pair is not even shown to a person. */
const REVIEW_GAP = 1.3;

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

/** The one way of selling all these names say, or null (none, or they disagree). */
function oneUnit(names: string[]): 'kg' | 'pc' | null {
  const said = new Set(names.map((n) => unitHint(importKey(n))).filter((u): u is 'kg' | 'pc' => !!u));
  return said.size === 1 ? [...said][0] : null;
}
const symDiff = (a: string, b: string) => {
  const x = new Set(a ? a.split(',') : []);
  const y = new Set(b ? b.split(',') : []);
  return [...[...x].filter((w) => !y.has(w)), ...[...y].filter((w) => !x.has(w))];
};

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
    const all = [c.name, ...(c.names ?? [])].filter((n): n is string => !!n);
    const unit = c.byWeight ? 'kg' : oneUnit(all);
    for (const name of all) {
      const key = importKey(name);
      if (!key || seen.has(key)) continue;
      seen.add(key);
      const f = nameFeatures(name);
      for (const w of f.words) used.add(w);
      const i = this.items.push({ ...f, unit, id: c.id, key, prices: c.prices }) - 1;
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
    const unit = byWeight ? 'kg' : oneUnit(names);
    for (const name of names) {
      const key = importKey(name);
      if (!key || done.has(key)) continue;
      done.add(key);
      const f = { ...nameFeatures(name), unit };
      const keys = f.words.length ? f.words : [...f.flavours, ...f.types].map((x) => `=${x}`);
      const cand = new Set<number>();
      for (const w of new Set(keys)) for (const k of w[0] === '=' ? [w] : lookupKeys(w)) for (const i of this.byWord.get(k) ?? []) cand.add(i);
      for (const i of cand) {
        const it = this.items[i];
        if (!it.prices.length || skip?.(it.id)) continue;
        if (!sameSizes(f, it)) continue;
        // by the kilo against by the piece / bunch: never one product
        if (f.unit && it.unit && f.unit !== it.unit) continue;
        const produce = !!f.produce && !!it.produce;
        // "kichik" / "katta": another product, except produce, where a person decides
        if (f.whom !== it.whom || (f.sizeWord !== it.sizeWord && !produce)) continue;
        if (f.pack && it.pack && f.pack !== it.pack) continue;
        if (typesClash(f.types, it.types)) continue;
        const gap = Math.min(...it.prices.map((p) => ratio(price, p)), ratio(price, median(it.prices)));
        const d = subtract(f.words, it.words, this.ownWord);
        const fa = [...f.flavours].filter((x) => !it.flavours.has(x));
        const fb = [...it.flavours].filter((x) => !f.flavours.has(x));
        const sized = measured(f) && measured(it);
        const qualDiff = produce && (f.quals !== it.quals || f.sizeWord !== it.sizeWord);
        let res: AutoMatch['kind'] | null;
        if (key === it.key && gap <= 1.2 && (sized || f.words.length > 1 || produce)) res = 'same';
        else if (produce && !sized) res = this.judgeProduce(f, it, d, fa, fb, gap, qualDiff, byWeight);
        else {
          res = this.judge(f, it, d, fa, fb, gap, sized, byWeight);
          if (res === 'same' && qualDiff) res = gap <= REVIEW_GAP ? 'review' : null;
        }
        // one says "by the piece / bunch", the other doesn't say: a person checks it is the same way of selling
        if (res === 'same' && produce && !f.unit !== !it.unit && (f.unit ?? it.unit) === 'pc') res = 'review';
        if (!res) continue;
        const score = (res === 'same' ? 1000 : res === 'flavour' ? 500 : res === 'review' ? 100 : 0) + d.shared.length * 20 - (d.a.length + d.b.length) * 15 - (fa.length + fb.length) * 6 - (gap - 1) * 30;
        const diff = res === 'review' || res === 'price' ? [...new Set([...d.a, ...d.b, ...fa, ...fb, ...symDiff(f.quals, it.quals), ...symDiff(f.sizeWord, it.sizeWord)])] : undefined;
        if (!best || score > best.score) best = { score, res: { productId: it.id, kind: res, gap, ...(diff ? { diff } : {}) } };
      }
    }
    return best?.res ?? null;
  }

  /**
   * Produce with no size in either name ("Shivit" / "Ukrop", "Pamidor roziviy"
   * / "pomidor rozoviy"). The same words (any language) and grade, and the same
   * way of selling → one product when the price is close; anything less sure
   * (a grade, origin or extra word, or a price 30%–3x apart) → a person.
   */
  private judgeProduce(
    f: NameFeatures,
    it: Item,
    d: { a: string[]; b: string[]; shared: string[] },
    fa: string[],
    fb: string[],
    gap: number,
    qualDiff: boolean,
    byWeight: boolean,
  ): AutoMatch['kind'] | null {
    const equal = !d.a.length && !d.b.length && !fa.length && !fb.length;
    if (equal && !qualDiff) {
      const plain = f.produce === 'strict' && it.produce === 'strict';
      // a variety's name ("Boyka", "Shoda") on both: as sure as plain produce when sold by the kilo
      const sure = plain || (byWeight && d.shared.filter(isBrandWord).length + f.flavours.size > 0);
      if (sure && gap <= REVIEW_GAP) return 'same';
      if (gap < CLEARLY_DIFFERENT) return 'review';
      // a bunch of greens in one shop can be twice the price of another's: still worth a look
      return plain && gap < 3 ? 'price' : null;
    }
    if (gap > REVIEW_GAP) return null;
    // white against red onion, Turkish against Iranian oranges: other things
    if (saysOther(pick(f, COLOUR), pick(it, COLOUR)) || saysOther(pick(f, ORIGIN), pick(it, ORIGIN))) return null;
    // tomato against cucumber, apple against pear: other things
    if (d.a.some((w) => PRODUCE.has(w)) && d.b.some((w) => PRODUCE.has(w))) return null;
    if ([...fa, ...fb].some((w) => FRUIT.has(w))) return null;
    // they must share the thing itself, not only a grade word
    const core = d.shared.some((w) => PRODUCE.has(w)) || [...f.flavours].some((w) => FRUIT.has(w) && it.flavours.has(w));
    if (!core) return null;
    return d.a.length + d.b.length + fa.length + fb.length <= 2 ? 'review' : null;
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
      if (sized && names) return gap < CLEARLY_DIFFERENT ? 'same' : 'price';
      // no brand in either ("Detskoe milo 160 g" / "мыло детское 160г"): the same kind and size, price close —
      // likely one product, but "Motsarella 250 g" and "Cream cheese 250 g" look alike here too: a person decides
      if (sized) return f.types.size && [...f.types].sort().join() === [...it.types].sort().join() && gap <= REVIEW_GAP ? 'review' : null;
      // a drink is never sold by the kilo: "Persik nektar(in) kg" is fruit, not juice
      const drink = [...f.types, ...it.types].some((t) => t === 'juice' || t === 'drink' || t === 'water');
      if (byWeight) return names + f.flavours.size > 0 && gap <= 1.3 && !drink ? 'same' : null;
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
