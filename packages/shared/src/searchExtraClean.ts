/**
 * Extra search words of a product (Product.searchExtra) must describe that
 * product, not its neighbours on the shelf.
 *
 * The first store imports (Zelen, Zelen Neoclassic, Bisyor, Anora) added the
 * same keyword list to every product of one kind. Some lists named other
 * products as examples: every greens card got "укроп кинза", so searching
 * "ukrop" also listed basil, lettuce and coriander; every fruit got
 * "клубника гранат персик", every canned fish "шпроты килька сардина тунец",
 * shampoos got "мыло", razors got "пена", "Dream Cola" got "Coca-Cola".
 *
 * `cleanSearchExtra` drops such words. Each set below is one shelf: the
 * kinds of product that a list on that shelf may name, each with the words
 * that list used (`words`) and the ways a product's own name says it is that
 * kind (`own`). A set applies only to a product whose extra words are from
 * that shelf: a `shelf` word is there (on the canned-fish shelf words of two
 * kinds are enough: they only ever came as a list).
 *  - strict sets hold examples only: a kind's words stay only when the
 *    product's own name is that kind ("Kashnich" keeps "кинза", "Rayhon"
 *    keeps neither "укроп" nor "кинза");
 *  - other sets hold rival kinds that a list put together (shampoo and soap):
 *    when the name says which one the product is, the others' words go;
 *    when it says none, every word stays, because nothing is guessed.
 * A word that is in the product's own name always stays.
 *
 * All words are compared after normalizeSearchText, so spelling and script
 * don't matter here.
 */
import { normalizeSearchText as norm } from './search.js';

interface Kind {
  /** Words a keyword list used for this kind. */
  words: string[];
  /** Word starts that show the product's own name is this kind. */
  own: string[];
}

interface KindSet {
  shelf: string[];
  strict: boolean;
  /** Words of two kinds also mean a list, without a shelf word (only where no kind word is also a shelf name). */
  listAlone?: boolean;
  kinds: Kind[];
}

const k = (words: string, own: string): Kind => ({ words: words.split(' '), own: own.split(' ') });

const SETS: KindSet[] = [
  // ko'katlar: "укроп кинза" was on every greens card
  {
    shelf: ["ko'katlar", "ko'kat", 'зелень', 'greens'],
    strict: true,
    kinds: [
      k('укроп ukrop ikrop икроп шивит shivit', 'ukrop ikrop ukrob shivit укроп шивит'),
      k('кинза kinza кашнич kashnich', 'kinza kinsa kashnich kashinch oshko кинза кашнич ошкўк кориандр'),
      k('rayhon райхон базилик bazilik', 'rayhon rayxon райхон базилик bazilik basil'),
    ],
  },
  // mevalar: "клубника гранат персик"
  {
    shelf: ['mevalar', 'фрукты', 'fruits', 'fruis'],
    strict: true,
    kinds: [
      k('клубника klubnika', 'klubnik клубник qulupnay қулупнай strawberr'),
      k('гранат granat', 'granat гранат anor анор pomegranat'),
      k('персик persik', 'persik персик shaftoli шафтоли peach'),
    ],
  },
  // quruq mevalar: "изюм курага"
  {
    shelf: ['сухофрукты', 'suhofrukti', 'dried', 'quruq'],
    strict: true,
    kinds: [
      k('изюм izyum', 'izyum izum изюм mayiz майиз kishmish кишмиш raisin'),
      k('курага kuraga', "kurag курага turshak туршак o'rik ўрик apricot"),
    ],
  },
  // baliq konservasi: "шпроты килька сардина тунец сельдь"
  {
    shelf: ['консервы', 'konservasi', 'консерваси', 'canned'],
    strict: true,
    listAlone: true,
    kinds: [
      k('шпроты shproti', 'shprot шпрот'),
      k('килька kilka', 'kilk кильк'),
      k('сардина sardina', 'sardin сардин'),
      k('тунец tunes', 'tunes tunets тунец тунца tuna'),
      k('сельдь seld', 'seld сельд seled селед селёд herring'),
    ],
  },
  // yong'oqlar: "арахис миндаль фисташки кешью"
  {
    shelf: ['орехи', 'nuts', "yong'oq", 'ёнғоқ'],
    strict: true,
    kinds: [
      k('арахис arahis', "arahis арахис yeryong'oq ерёнғоқ peanut"),
      k('миндаль mindal', 'mindal миндал bodom бодом almond'),
      k('фисташки fistashki', 'fistashk фисташк pista писта'),
      k('кешью keshyu', 'keshyu кешью cashew'),
    ],
  },
  // yorma: "гречка овсянка"
  {
    shelf: ['yorma', 'ёрма', 'крупа', 'grains'],
    strict: true,
    kinds: [
      k('гречка grechka', 'grech греч grek buckwheat'),
      k('овсянка ovsyanka', 'ovsyan овсян ovsan gerkules геркулес suli сули сўли oat'),
    ],
  },
  // dukkaklilar: "нут фасоль горох мош"
  {
    shelf: ['dukkaklilar', 'бобовые', 'legumes'],
    strict: true,
    kinds: [
      // no'xat is chickpeas and also peas (ko'k no'xat)
      k("нут noxat no'xat", "nut нут noxat noxot нохот no'xat нўхат nuhat горох горош goroh peas"),
      k('фасоль loviya', 'fasol фасол loviy ловия lobiy'),
      k('горох goroh', 'goroh горох gorox'),
      k('мош mosh', 'mosh мош mash маш'),
    ],
  },
  // pishiriq uchun: "дрожжи разрыхлитель желатин крахмал сода"
  {
    shelf: ['выпечки', 'baking', 'pishiriq'],
    strict: true,
    kinds: [
      k('drojji дрожжи', 'droj дрож xamirturush хамиртуруш yeast'),
      k('разрыхлитель', 'разрых разлых razrix razlix'),
      k('желатин jelatin', 'jelatin желатин'),
      k('крахмал kraxmal', 'kraxmal крахмал'),
      k('сода', 'soda сода'),
    ],
  },
  // sous: "аджика горчица"
  {
    shelf: ['sous', 'соус', 'sauce'],
    strict: true,
    kinds: [
      k('аджика adjika', 'adjik аджик ajik'),
      k('горчица gorchitsa', 'gorchi горчи xantal хантал mustard'),
    ],
  },
  // choy: "кўк qora" was on every tea, green or black
  {
    shelf: ['choy', 'чой', 'чай', 'tea'],
    strict: true,
    kinds: [
      k("кўк ko'k kok", "ko'k кўк зелен зелён green yashil яшил"),
      k('qora kora қора', 'qora қора черн чёрн black'),
    ],
  },
  // kreker: "сушки хлебцы"
  {
    shelf: ['kreker', 'крекер', 'crackers'],
    strict: true,
    kinds: [k('сушки sushki', 'sushk сушк'), k('хлебцы', 'xlebts хлебц hlebts')],
  },
  // bolalar aksessuari: "соска бутылочка детское мыло присыпка"
  {
    shelf: ['aksessuar', 'аксессуар', 'аксессуары', 'accessories'],
    strict: true,
    kinds: [
      k('soska соска', 'soska соска пустыш pustish'),
      k('бутылочка', 'butiloch бутылоч бутилк butilk шиша shisha идиш idish'),
      k('детское мыло', 'milo мыло sovun совун soap'),
      k('присыпка', 'prisip присып pudra пудра'),
    ],
  },
  // soqol olish: "ustara бритва станок пена"
  {
    shelf: ['бритья', 'shaving'],
    strict: true,
    kinds: [
      k('ustara устара бритва станок', 'ustara устара бритв britv станок stanok'),
      k('пена', "пена pena köpik ko'pik кўпик foam"),
    ],
  },
  // gazli ichimlik: "coca-cola кока-кола кока" on other colas
  {
    shelf: ['kola', 'кола', 'cola'],
    strict: true,
    kinds: [k('coca-cola кока-кола кока coca', 'coca кока koka')],
  },
  // margarin: "sariyog' сариёғ сливочное масло butter" on margarine and spreads
  {
    shelf: ['margarin', 'маргарин', 'margarine'],
    strict: true,
    kinds: [k("sariyog' сариёғ сливочное масло butter", "sariyog' сариёғ butter сливочное масло масло сливочное")],
  },
  // hasharotlarga qarshi: "дихлофос" is one product, not every insect killer
  {
    shelf: ['насекомых', 'hasharot', 'insect'],
    strict: true,
    kinds: [k('дихлофос', 'dixlofos дихлофос')],
  },
  // qalampir: "balgar" (bell pepper) on every pepper
  {
    shelf: ['qalampir', 'қалампир', 'перец', 'pepper'],
    strict: true,
    kinds: [k('balgar', 'bolgar болгар balgar')],
  },
  // kotlet: "тефтели" (meatballs) on every cutlet
  {
    shelf: ['котлеты', 'kotlet', 'cutlets'],
    strict: true,
    kinds: [k('тефтели', 'teftel тефтел tiftel frikadel фрикадел')],
  },

  // rival kinds: words of the kind the name doesn't say go
  {
    shelf: ['shampun', 'шампунь', 'shampoo'],
    strict: false,
    kinds: [
      k('shampun шампунь shampoo шампун шампунть бальзам balzam', 'shampun шампун shampoo sampun бальзам balzam кондиционер konditsioner сочлар sochlar волос'),
      k('sovun совун мыло soap жидкое', 'sovun совун мыло milo soap'),
    ],
  },
  {
    shelf: ['kakao', 'какао', 'cocoa'],
    strict: false,
    kinds: [
      k('kakao какао cocoa', 'kakao какао cocoa шоколад shokolad chocolate'),
      k('qahva қаҳва кофе coffee kofe', 'qahva қаҳва кофе coffee kofe kapuchino капучино espresso эспрессо latte латте'),
    ],
  },
  {
    shelf: ['сосиски', 'sasiska', 'kolbasa', 'колбаса'],
    strict: false,
    kinds: [
      k('сосиски sasiska hot dog', 'sosisk сосиск sasisk сасиск сардел sardel'),
      k('kolbasa колбаса kalbasa salami', 'kolbas колбас kalbas салями salami сервелат servelat доктор doktor ветчин vetchin қази qazi'),
    ],
  },
  {
    shelf: ['kreker', 'крекер', 'crackers'],
    strict: false,
    kinds: [
      k('kreker крекер crackers', 'kreker крекер kraker cracker'),
      k('pechenye печенье cookies biscuit печеньки', 'pechen печен cookie biscuit бисквит'),
    ],
  },
  {
    shelf: ['губки', 'тряпки', 'latta', 'латта'],
    strict: false,
    kinds: [
      k('губки губка gubka sponges sponge', 'gubk губк gupk sponge'),
      k('latta латта тряпки тряпка cloths', 'latta латта тряпк tryapk микрофибр mikrofibr'),
    ],
  },
  {
    shelf: ['веники', 'brooms', 'щётки'],
    strict: false,
    kinds: [
      k('веники веник brooms broom shupurgi', 'веник venik supurgi shupurgi супурги шупурги broom'),
      k("щётки щётка brushes cho'tka чўтка", "щётк щетк shyotk cho'tka чўтка brush"),
    ],
  },
  {
    shelf: ['folga', 'фольга', 'foil'],
    strict: false,
    kinds: [
      k('folga фольга foil', 'folg фольг фолг falg foil'),
      k('plyonka плёнка wrap', 'plyonk плёнк пленк plenk стретч'),
      k('пергамент', 'pergament пергамент'),
    ],
  },
  {
    shelf: ['пятновыводитель', 'отбеливатель', 'stain', 'bleach'],
    strict: false,
    kinds: [
      k("dog' доғ ketkazuvchi кетказувчи пятновыводитель stain remover", 'пятновывод pyatnovivod ketkazuv кетказув stain vanish ваниш'),
      k('oqartiruvchi оқартирувчи отбеливатель bleach', 'oqartir оқартир отбелив otbeliv белизн belizn bleach'),
    ],
  },
  {
    shelf: ['quloq', 'қулоқ', 'cotton'],
    strict: false,
    kinds: [
      k('quloq қулоқ tayoqcha палочки buds', 'quloq қулоқ tayoqch таёқч палочк ушн buds'),
      k('диски pads', 'disk диск pads ватн vatn'),
    ],
  },
  {
    shelf: ['животных', 'hayvonlari', 'korm', 'корм'],
    strict: false,
    kinds: [
      k('кошек', 'кошк кошек koshk mushuk мушук cat kitekat китекат whiskas вискас felix феликс'),
      k('собак', 'собак sobak dog pedigree педигри chappi чаппи kuchuk кучук'),
    ],
  },
  {
    shelf: ['насекомых', 'hasharot', 'insect'],
    strict: false,
    kinds: [
      k('комаров', 'комар komar chivin чивин москит moskit'),
      k('тараканов', 'таракан tarakan suvarak суварак прусак'),
    ],
  },
];

/** Normalised forms of a word list; a word with a hyphen ("coca-cola") is one entry with a space. */
const normAll = (ws: string[]) => ws.map(norm).filter(Boolean);

interface CompiledKind {
  words: Set<string>;
  own: string[];
}
interface CompiledSet {
  shelf: Set<string>;
  strict: boolean;
  listAlone: boolean;
  kinds: CompiledKind[];
}

const COMPILED: CompiledSet[] = SETS.map((s) => ({
  shelf: new Set(normAll(s.shelf)),
  strict: s.strict,
  listAlone: !!s.listAlone,
  kinds: s.kinds.map((kind) => ({ words: new Set(normAll(kind.words)), own: normAll(kind.own) })),
}));

/**
 * `extra` without the words that name other kinds of product (see above).
 * `ownNames` are the product's own names (any script): name, store text,
 * Latin, Cyrillic, Russian.
 */
export function cleanSearchExtra(extra: string | null | undefined, ownNames: Array<string | null | undefined>): string {
  if (!extra) return extra ?? '';
  const tokens = extra.split(/\s+/).filter(Boolean);
  const normTokens = tokens.map(norm);
  const present = new Set(normTokens.flatMap((t) => [t, ...t.split(' ')]));
  // word by word: normalizeSearchText glues a number to the next word ("8810 qora" → "8810kora")
  const ownText = ` ${ownNames
    .filter((n): n is string => !!n)
    .flatMap((n) => n.split(/\s+/))
    .map(norm)
    .filter(Boolean)
    .join(' ')} `;
  const ownWords = new Set(ownText.split(' ').filter(Boolean));
  const isOwn = (kind: CompiledKind) => kind.own.some((stem) => ownText.includes(` ${stem}`));

  const drop = new Set<string>();
  const keep = new Set<string>();
  for (const set of COMPILED) {
    const listed = set.kinds.filter((kind) => normTokens.some((t) => kind.words.has(t)));
    if (listed.length === 0) continue;
    const onShelf = [...set.shelf].some((w) => present.has(w)) || (set.listAlone && listed.length >= 2);
    if (!onShelf) continue;
    const own = set.kinds.map(isOwn);
    if (!set.strict && !own.some(Boolean)) continue;
    set.kinds.forEach((kind, i) => {
      for (const w of kind.words) (own[i] ? keep : drop).add(w);
    });
  }
  if (drop.size === 0) return extra;
  const out = tokens.filter((_, i) => {
    const t = normTokens[i];
    return !drop.has(t) || keep.has(t) || ownWords.has(t);
  });
  return out.length === tokens.length ? extra : out.join(' ');
}
