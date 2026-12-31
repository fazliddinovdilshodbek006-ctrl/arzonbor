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
import { DESCRIPTION_WORDS, FLAVOR_SYNONYMS, IMPORT_BRANDS, MATCH_SPELLINGS, PURPOSE_WORDS, VARIANT_WORDS } from './importData.js';
import { PRODUCE, alike, drinkSizes, importKey, lookupKeys, matchParts, nameSizes, packLabel, packsCompare, soundKey, type CatalogueItem } from './importRules.js';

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
/**
 * A word saying the row is sold by the piece, bunch or pack (not by the kilo).
 * Written as on the till and folded with importKey, as the names are: "pachka"
 * folds to "paka", "vakuum" to "vakum", so a list of hand-folded keys misses them.
 */
export const PIECE_WORDS = new Set(
  "st sht шт штук dona дона upk upak упак upakovka упаковка pachka пачка pack paket пакет bog' бог vog boglam bog'lam bog'lamda bog'li vogli bog'lamli vakum vakuum вакуум qadoqli qadoqlangan"
    .split(' ')
    .map((w) => importKey(w)),
);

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
  /** All the name says about its package (matchParts().packs): one-sided is no difference. */
  packs: string | null;
  sizes: Array<{ v: string; c?: string }>;
  nums: string;
  /** A drink's size written with no unit ("Coca-Cola 0,5"), read as litres: see drinkSizes. */
  bare: boolean;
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

/** `section`: the product's section when known (only used to tell a drink's bare "0,5" litres). */
export function nameFeatures(name: string, section?: string | null): NameFeatures {
  const key = importKey(name);
  const parts = matchParts(key);
  const words: string[] = [];
  const types = new Set<string>();
  const flavours = new Set<string>();
  const whom = new Set<string>();
  let sizeWord = '';
  const { pack, packs } = parts;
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
  const { sizes, bare } = drinkSizes(key, nameSizes(key), section);
  const quals = [...new Set(parts.words.filter((w) => QUAL.has(w)))].sort().join();
  // "MEVA OLMA QIZIL", "мева нок лимонка": the till's section word in front of the fruit
  if (produceCore(words, flavours)) for (let i = words.length - 1; i >= 0; i--) if (SECTION_WORDS.has(words[i])) words.splice(i, 1);
  const produce = produceOf(words, types, flavours);
  return { words, types, flavours, whom: [...whom].sort().join(), sizeWord, pack, packs, sizes, nums: sizes.map((x) => x.v).join('|'), bare, quals, unit: unitHint(key), produce };
}

const produceCore = (words: string[], flavours: Set<string>) => words.some((w) => PRODUCE.has(w)) || [...flavours].some((w) => FRUIT.has(w));
function produceOf(words: string[], types: Set<string>, flavours: Set<string>): NameFeatures['produce'] {
  if (!produceCore(words, flavours) || types.size) return null;
  return words.every((w) => PRODUCE.has(w) || QUAL.has(w)) ? 'strict' : 'loose';
}

// ── one word written two ways ──────────────────────────────────────────────

/** importKey of a till misspelling → the word it means (MATCH_SPELLINGS). */
const SPELLING_OF = new Map<string, string>();
for (const [word, forms] of Object.entries(MATCH_SPELLINGS)) {
  const k = importKey(word);
  SPELLING_OF.set(k, k);
  for (const f of forms) SPELLING_OF.set(importKey(f), k);
}
/** Every spelling of a built-in brand: a brand written another way is not a "slip" (see nearWord). */
const BRAND_WORDS = new Set<string>();
for (const [latin, forms] of IMPORT_BRANDS) for (const f of [latin, ...forms]) for (const w of importKey(f).split(' ')) if (w.length >= 3) BRAND_WORDS.add(w);
/**
 * A word with the sounds a till mixes up folded together: o/u, e/i/y, z/s,
 * g/k, b/p, d/t, v/f ("Ayzberk" and "Aysberg" both give "aispirk").
 */
const looseWord = (w: string) =>
  w.replace(/u/g, 'o').replace(/[eiy]/g, 'i').replace(/z/g, 's').replace(/g/g, 'k').replace(/b/g, 'p').replace(/d/g, 't').replace(/v/g, 'f').replace(/(.)\1+/g, '$1');
/** Candidate key for a word written with such a slip (consonants of the loose form). */
const slipKey = (w: string) => {
  const l = looseWord(w);
  return `%${l[0]}${l.slice(1).replace(/[aoi]/g, '')}`;
};
/** Edits (insert, delete, change, swap two letters) between two words, or max+1 once it is more. */
function edits(a: string, b: string, max: number): number {
  if (Math.abs(a.length - b.length) > max) return max + 1;
  const d: number[][] = [];
  for (let i = 0; i <= a.length; i++) d.push([i, ...new Array<number>(b.length).fill(0)]);
  for (let j = 0; j <= b.length; j++) d[0][j] = j;
  for (let i = 1; i <= a.length; i++) {
    let low = Infinity;
    for (let j = 1; j <= b.length; j++) {
      const c = a[i - 1] === b[j - 1] ? 0 : 1;
      d[i][j] = Math.min(d[i - 1][j] + 1, d[i][j - 1] + 1, d[i - 1][j - 1] + c);
      if (i > 1 && j > 1 && a[i - 1] === b[j - 2] && a[i - 2] === b[j - 1]) d[i][j] = Math.min(d[i][j], d[i - 2][j - 2] + 1);
      low = Math.min(low, d[i][j]);
    }
    if (low > max) return max + 1;
  }
  return d[a.length][b.length];
}

/**
 * One word written two ways by two tills: listed in MATCH_SPELLINGS, or (5+
 * letters each) one slip apart once mixed-up sounds are folded, and at most two
 * letters apart as written. Never two different brands, produce, colours,
 * grades or origins, and never two words the catalogue uses often (both real
 * words). 'list' / 'slip': how it was found.
 */
function nearWord(a: string, b: string, ownWord: (w: string) => boolean): 'list' | 'slip' | null {
  if (a === b) return null;
  const sa = SPELLING_OF.get(a);
  if (sa && sa === SPELLING_OF.get(b)) return 'list';
  if (a.length < 5 || b.length < 5 || /\d/.test(a + b)) return null;
  if (BRAND_WORDS.has(a) || BRAND_WORDS.has(b)) return null;
  if ((PRODUCE.has(a) && PRODUCE.has(b)) || [a, b].some((w) => COLOUR.has(w) || QUAL.has(w) || SIZE_WORD.test(w))) return null;
  if (ownWord(a) && ownWord(b)) return null;
  return edits(looseWord(a), looseWord(b), 1) <= 1 && edits(a, b, 2) <= 2 ? 'slip' : null;
}

/**
 * What kind of goods each section sells, by the kind words of TYPE_STEMS: a
 * name that only adds such a word to a card's name ("Pamidor roziviy" against
 * the card "Roziviy") names the card's own kind when it fits the card's section.
 */
const TYPE_SECTIONS: Record<string, string[]> = {
  SUT_TUXUM: ['milk', 'kefir', 'katik', 'ayran', 'yogurt', 'smetana', 'curd', 'sirok', 'cheese', 'butter', 'cream', 'condensed', 'margarine'],
  ICHIMLIK: ['drink', 'juice', 'water', 'tea', 'coffee', 'cocoa'],
  SHIRINLIK_GAZAK: ['icecream', 'cookie', 'wafer', 'choco', 'candy', 'marmalade', 'zefir', 'gum', 'chips', 'suhari', 'cake'],
  NON: ['cake'],
  YORMA_DON: ['cereal', 'tea', 'coffee', 'cocoa', 'mayo', 'ketchup', 'tomato', 'sauce', 'oil', 'pasta', 'noodle', 'flour', 'sugar', 'salt', 'spice', 'vinegar', 'jam', 'honey', 'canned', 'stew'],
  GOSHT_KOLBASA: ['sausage', 'dumpling'],
  BOLALAR: ['diaper', 'babyfood', 'puree'],
  GIGIYENA: ['shampoo', 'balm', 'mask', 'soap', 'gel', 'cream2', 'deo', 'perfume', 'toothbrush', 'toothpaste', 'pads', 'wipes', 'razor', 'tpaper'],
  MAISHIY_KIMYO: ['powder', 'softener', 'bleach', 'dish', 'cleaner', 'freshener', 'gel', 'sponge'],
};
/** Produce words that say a variety or colour, not which vegetable ("pushti" = pink). */
const NOT_KIND = new Set(['pusti']);
const typeFitsSection = (t: string, section: string | null | undefined) => !!section && (TYPE_SECTIONS[section] ?? []).includes(t);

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

type Item = NameFeatures & { id: string; key: string; prices: number[]; category: string | null };
type Diff = { a: string[]; b: string[]; shared: string[] };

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

/**
 * Same pack: every number agrees, sizes read in base units ("0,9 L" = "900 ml",
 * "0,06 kg" = "60 g"). Weight against volume below a litre / kilo counts as
 * the same pack ("Sting 449 g" = "0,449 L"); a litre against a kilo and above
 * ("Kefir 1 L" / "Kefir 1 kg") is 'unit': likely one pack, a person checks.
 */
function sameSizes(a: NameFeatures, b: NameFeatures): 'same' | 'unit' | null {
  if (a.nums !== b.nums) return null;
  let unit = false;
  for (let i = 0; i < a.sizes.length; i++) {
    const x = a.sizes[i];
    const y = b.sizes[i];
    if (!x.c || !y.c || x.c === y.c) continue;
    if (x.c === 'c' || y.c === 'c') return null;
    if (Number(x.v) >= 1000) unit = true;
  }
  return unit ? 'unit' : 'same';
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

/** More candidate keys for a word: the word its misspelling means, and its slip key (see nearWord). */
function extraKeys(w: string): string[] {
  const out: string[] = [];
  const meant = SPELLING_OF.get(w);
  if (meant && meant !== w) out.push(...lookupKeys(meant));
  if (w.length >= 5 && !/\d/.test(w)) out.push(slipKey(w));
  return out;
}

/** On the review list: one name gives the drink's size with no unit. */
export const BARE_NOTE = 'litr yozilmagan';
const sameList = (a: Iterable<string>, b: Iterable<string>) => [...new Set(a)].sort().join(' ') === [...new Set(b)].sort().join(' ');
/** Every word, flavour, kind and grade the same, as written (no misspelling paired). */
const sameWords = (a: NameFeatures, b: NameFeatures) =>
  sameList(a.words, b.words) && sameList(a.flavours, b.flavours) && sameList(a.types, b.types) && a.quals === b.quals && a.whom === b.whom && a.sizeWord === b.sizeWord;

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
      const f = nameFeatures(name, c.category);
      for (const w of f.words) used.add(w);
      const i = this.items.push({ ...f, unit, id: c.id, key, prices: c.prices, category: c.category ?? null }) - 1;
      for (const w of f.words.slice(0, 2)) {
        if (!isBrandWord(w) || !f.types.size) continue;
        const kinds = this.brandKinds.get(w) ?? new Map<string, number>();
        for (const t of f.types) kinds.set(t, (kinds.get(t) ?? 0) + 1);
        this.brandKinds.set(w, kinds);
      }
      // names made only of kind and flavour words ("Banan", "Qora choy") are found by those
      const keys = f.words.length ? f.words : [...f.flavours, ...f.types].map((x) => `=${x}`);
      for (const w of new Set(keys)) {
        for (const k of w[0] === '=' ? [w] : [...lookupKeys(w), ...extraKeys(w)]) {
          const list = this.byWord.get(k);
          if (list) list.push(i);
          else this.byWord.set(k, [i]);
        }
      }
    }
    for (const w of used) this.freq.set(w, (this.freq.get(w) ?? 0) + 1);
  }

  /**
   * `byWeight`: sold by the kilo, so the size is the kilo itself. `section`: the
   * row's section when known (a drink's bare "0,5" is litres, see drinkSizes).
   */
  find(names: string[], price: number, byWeight = false, skip?: (productId: string) => boolean, section?: string | null): AutoMatch | null {
    let best: { score: number; res: AutoMatch } | null = null;
    const done = new Set<string>();
    const unit = byWeight ? 'kg' : oneUnit(names);
    for (const name of names) {
      const key = importKey(name);
      if (!key || done.has(key)) continue;
      done.add(key);
      const f = { ...nameFeatures(name, section), unit };
      const keys = f.words.length ? f.words : [...f.flavours, ...f.types].map((x) => `=${x}`);
      const cand = new Set<number>();
      // found only through a misspelling's key: at most "to look at"
      const slipOnly = new Set<number>();
      for (const w of new Set(keys)) {
        if (w[0] === '=') {
          for (const i of this.byWord.get(w) ?? []) cand.add(i);
          continue;
        }
        for (const k of lookupKeys(w)) for (const i of this.byWord.get(k) ?? []) cand.add(i);
        for (const k of extraKeys(w)) for (const i of this.byWord.get(k) ?? []) if (!cand.has(i)) (cand.add(i), slipOnly.add(i));
      }
      for (const i of cand) {
        const it = this.items[i];
        if (!it.prices.length || skip?.(it.id)) continue;
        const r = this.decide(f, it, key, price, byWeight);
        if (!r) continue;
        let { res } = r;
        const { d, fa, fb, gap } = r;
        let diff: string[] | undefined;
        const notes: string[] = [];
        // a drink's size written with no unit on one name only ("Pepsi 1,5" / "Pepsi 1,5 L"): joined
        // straight away only when brand and every other word agree exactly and the price is within 30%
        if (f.bare !== it.bare && (res === 'same' || res === 'flavour')) {
          const exact = res === 'same' && !slipOnly.has(i) && !r.slips.length && sameWords(f, it) && f.words.some(isBrandWord) && gap <= REVIEW_GAP;
          if (!exact) {
            if (gap >= CLEARLY_DIFFERENT && res !== 'same') continue;
            res = gap < CLEARLY_DIFFERENT ? 'review' : 'price';
            notes.push(BARE_NOTE);
          }
        }
        if (slipOnly.has(i) && res !== 'review') {
          if (res !== 'same') continue;
          res = 'review';
          // the words as each till wrote them
          diff = [...f.words.filter((w) => !it.words.includes(w)), ...it.words.filter((w) => !f.words.includes(w))];
        }
        if (r.slips.length) diff = [...new Set(r.slips.flat())];
        const score = (res === 'same' ? 1000 : res === 'flavour' ? 500 : res === 'review' ? 100 : 0) + d.shared.length * 20 - (d.a.length + d.b.length) * 15 - (fa.length + fb.length) * 6 - (gap - 1) * 30 +
          // a plain name goes to the plain card, a PET one to the PET card, when both are there
          (f.packs === it.packs ? 10 : 0);
        if (res === 'review' || res === 'price') diff = [...new Set([...(diff ?? []), ...d.a, ...d.b, ...fa, ...fb, ...symDiff(f.quals, it.quals), ...symDiff(f.sizeWord, it.sizeWord), ...r.extra, ...notes])];
        if (!best || score > best.score) best = { score, res: { productId: it.id, kind: res, gap, ...(diff ? { diff } : {}) } };
      }
    }
    return best?.res ?? null;
  }

  /**
   * One candidate: the verdict and how the names differ. When the plain
   * rules say "not the same", two more doubts are handed to a person:
   *  - a word written two ways (MATCH_SPELLINGS, or a one-letter slip) on a
   *    name that otherwise agrees — brand, size and price;
   *  - the card's name without its kind word ("Roziviy" / "Pamidor roziviy"),
   *    when that one word is the kind the card's section sells.
   */
  private decide(
    f: NameFeatures,
    it: Item,
    key: string,
    price: number,
    byWeight: boolean,
  ): { res: AutoMatch['kind']; d: Diff; fa: string[]; fb: string[]; gap: number; slips: string[][]; extra: string[] } | null {
    const sizes = sameSizes(f, it);
    if (!sizes) return null;
    // by the kilo against by the piece / bunch: never one product
    if (f.unit && it.unit && f.unit !== it.unit) return null;
    const produce = !!f.produce && !!it.produce;
    // "kichik" / "katta": another product, except produce, where a person decides
    if (f.whom !== it.whom || (f.sizeWord !== it.sizeWord && !produce)) return null;
    // a package said on one name only is no difference; both saying different ones (glass / can,
    // "butilka" / "PET") is at most a doubt for a person, never one product straight away
    const packs = packsCompare(f.packs, it.packs);
    if (typesClash(f.types, it.types)) return null;
    const gap = Math.min(...it.prices.map((p) => ratio(price, p)), ratio(price, median(it.prices)));
    const d = subtract(f.words, it.words, this.ownWord);
    const fa = [...f.flavours].filter((x) => !it.flavours.has(x));
    const fb = [...it.flavours].filter((x) => !f.flavours.has(x));
    let res = this.verdict(f, it, key, d, fa, fb, gap, byWeight);
    if (packs === 'differ') {
      if ((res === 'same' || res === 'review') && sizes === 'same' && gap <= REVIEW_GAP) return { res: 'review', d, fa, fb, gap, slips: [], extra: [packLabel(f.packs!), packLabel(it.packs!)] };
      return null;
    }
    // "1 L" against "1 kg": the same pack in most shops, but a person says so
    if (sizes === 'unit' && res === 'same') res = gap <= REVIEW_GAP ? 'review' : null;
    else if (sizes === 'unit' && res !== 'review') res = null;
    if (res) return { res, d, fa, fb, gap, slips: [], extra: [] };
    if (gap > REVIEW_GAP) return null;

    // a word written two ways: read the name with the card's spelling and judge again
    if (d.a.length && d.b.length) {
      const slips: string[][] = [];
      const swap = new Map<string, string>();
      const left = [...d.b];
      let listed = false;
      for (const w of d.a) {
        const j = left.findIndex((x) => nearWord(w, x, this.ownWord));
        if (j < 0) continue;
        listed ||= nearWord(w, left[j], this.ownWord) === 'list';
        swap.set(w, left[j]);
        slips.push([w, left[j]]);
        left.splice(j, 1);
      }
      // a slip (not a listed spelling) only beside a brand both write alike, or in produce
      const anchored = listed || d.shared.some(isBrandWord) || !!f.produce || !!it.produce;
      if (slips.length && anchored) {
        const words = f.words.map((w) => swap.get(w) ?? w);
        const g: NameFeatures = { ...f, words, produce: produceOf(words, f.types, f.flavours) };
        const d2 = subtract(g.words, it.words, this.ownWord);
        let again = this.verdict(g, it, '', d2, fa, fb, gap, byWeight);
        if (again === 'same' && sizes === 'unit') again = 'review';
        if (again === 'same' || again === 'review') return { res: 'review', d: d2, fa, fb, gap, slips, extra: [] };
      }
    }

    // the card's name without its kind word: the one word more must be the kind its section sells
    if (!d.b.length && !fb.length && (d.shared.length || f.flavours.size > fa.length)) {
      const more = [...d.a, ...fa];
      const typesMore = [...f.types].filter((t) => !it.types.has(t));
      // the card names no vegetable or fruit itself ("Roziviy", "Shoda"), the row adds exactly one
      const cardKind = it.words.some((w) => PRODUCE.has(w) && !NOT_KIND.has(w)) || [...it.flavours].some((w) => FRUIT.has(w));
      const produceWord = !cardKind && more.length === 1 && !typesMore.length && ((PRODUCE.has(more[0]) && !NOT_KIND.has(more[0])) || FRUIT.has(more[0]));
      const kindWord = !more.length && typesMore.length === 1 && !it.types.size && typeFitsSection(typesMore[0], it.category);
      const fits = (produceWord && (it.category === 'MEVA_SABZAVOT' || !!it.produce)) || kindWord;
      if (fits && sizes === 'same' && f.quals === it.quals) return { res: 'review', d, fa, fb, gap, slips: [], extra: typesMore };
    }
    return null;
  }

  /** The plain rules: same / flavour / price / review, or null. */
  private verdict(f: NameFeatures, it: Item, key: string, d: Diff, fa: string[], fb: string[], gap: number, byWeight: boolean): AutoMatch['kind'] | null {
    const produce = !!f.produce && !!it.produce;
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
    return res;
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
