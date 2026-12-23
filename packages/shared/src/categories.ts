import { classifyProduct } from './importRules.js';
export type ProductCategoryId =
  | 'MEVA_SABZAVOT'
  | 'SUT_TUXUM'
  | 'NON'
  | 'YORMA_DON'
  | 'ICHIMLIK'
  | 'MAISHIY_KIMYO'
  | 'GOSHT_KOLBASA'
  | 'SHIRINLIK_GAZAK'
  | 'GIGIYENA'
  | 'BOLALAR'
  | 'UY_BUYUMLARI'
  | 'HAYVONLAR'
  | 'OYINCHOQLAR'
  | 'KANSTOVARLAR'
  | 'ELEKTRONIKA'
  | 'ANIQLANMAGAN';

export interface ProductCategory {
  id: ProductCategoryId;
  label: { uz: string; ru: string; en: string };
  /** Admin-only: never offered to shoppers as a section (its products still show in search). */
  hidden?: boolean;
}

export const PRODUCT_CATEGORIES: ProductCategory[] = [
  { id: 'MEVA_SABZAVOT', label: { uz: 'Meva-sabzavot', ru: 'Овощи и фрукты', en: 'Fruit & vegetables' } },
  { id: 'SUT_TUXUM', label: { uz: 'Sut va tuxum mahsulotlari', ru: 'Молочные продукты и яйца', en: 'Dairy & eggs' } },
  { id: 'NON', label: { uz: 'Non mahsulotlari', ru: 'Хлебобулочные изделия', en: 'Bakery' } },
  { id: 'YORMA_DON', label: { uz: 'Yormalar va don', ru: 'Крупы и бакалея', en: 'Grains & staples' } },
  { id: 'ICHIMLIK', label: { uz: 'Ichimliklar', ru: 'Напитки', en: 'Beverages' } },
  { id: 'MAISHIY_KIMYO', label: { uz: 'Maishiy kimyo va tozalash', ru: 'Бытовая химия и уборка', en: 'Cleaning & laundry' } },
  { id: 'GOSHT_KOLBASA', label: { uz: "Go'sht va kolbasa mahsulotlari", ru: 'Мясо и колбасы', en: 'Meat & deli' } },
  { id: 'SHIRINLIK_GAZAK', label: { uz: 'Shirinlik va gazaklar', ru: 'Сладости и снеки', en: 'Sweets & snacks' } },
  { id: 'GIGIYENA', label: { uz: "Gigiyena va go'zallik", ru: 'Гигиена и красота', en: 'Hygiene & beauty' } },
  { id: 'BOLALAR', label: { uz: 'Bolalar mahsulotlari', ru: 'Детские товары', en: 'Baby & kids' } },
  { id: 'UY_BUYUMLARI', label: { uz: "Uy-ro'zg'or buyumlari", ru: 'Товары для дома', en: 'Home goods' } },
  { id: 'HAYVONLAR', label: { uz: 'Hayvonlar uchun', ru: 'Для животных', en: 'Pet supplies' } },
  { id: 'OYINCHOQLAR', label: { uz: "O'yinchoqlar", ru: 'Игрушки', en: 'Toys' } },
  { id: 'KANSTOVARLAR', label: { uz: 'Kanstovarlar', ru: 'Канцтовары', en: 'Stationery' } },
  { id: 'ELEKTRONIKA', label: { uz: 'Elektronika', ru: 'Электроника', en: 'Electronics' } },
  { id: 'ANIQLANMAGAN', label: { uz: 'Aniqlanmagan', ru: 'Не определено', en: 'Unidentified' }, hidden: true },
];

/** The sections shoppers see in the Mini App (the admin-only ones left out). */
export const SHOPPER_CATEGORIES: ProductCategory[] = PRODUCT_CATEGORIES.filter((c) => !c.hidden);

export function productCategoryLabel(id: ProductCategoryId, lang: 'uz' | 'ru' | 'en' = 'uz'): string {
  return PRODUCT_CATEGORIES.find((c) => c.id === id)?.label[lang] ?? id;
}

/**
 * Keyword rules, checked in order — first match wins. Order encodes
 * specificity: e.g. "sariyog'" (butter) must be caught by SUT_TUXUM before
 * the generic "yog'" keyword in YORMA_DON would otherwise claim it.
 */
const RULES: { category: ProductCategoryId; keywords: string[] }[] = [
  {
    category: 'GOSHT_KOLBASA',
    keywords: ['gosht', 'kolbasa', 'sosiska', 'qiyma', 'tovuq', 'qazi', 'jigar', 'kalla-pocha', 'mol go'],
  },
  {
    category: 'SUT_TUXUM',
    keywords: ['sariyog', 'sut', 'qatiq', 'tvorog', 'smetana', 'pishloq', 'tuxum', 'yogurt', 'ayron', 'kefir'],
  },
  { category: 'NON', keywords: ['non', 'bulka', 'lavash', 'somsa'] },
  { category: 'ICHIMLIK', keywords: ['suv', 'ichimlik', 'choy', 'kofe', 'sok', 'sharbat', 'limonad', 'kvas'] },
  {
    category: 'GIGIYENA',
    keywords: ['sovun', 'shampun', 'salfetka', 'gigiena', 'tish pasta', 'dezodorant'],
  },
  {
    category: 'MAISHIY_KIMYO',
    keywords: ['kir yuvish', 'idish yuvish', 'tozalagich', 'kimyo'],
  },
  {
    category: 'SHIRINLIK_GAZAK',
    keywords: ['shokolad', 'konfet', "pechenye", "pecheniye", 'chips', 'vafli', 'shirinlik', 'gazak'],
  },
  {
    category: 'MEVA_SABZAVOT',
    keywords: [
      'kartoshka', 'piyoz', 'sabzi', 'pomidor', 'bodring', 'olma', 'banan', 'uzum', 'limon',
      'karam', 'qalampir', 'baqlajon', 'shaftoli', 'nok', 'anor', 'meva', 'sabzavot',
    ],
  },
  {
    category: 'YORMA_DON',
    keywords: [
      'guruch', 'makaron', 'un', 'shakar', 'tuz', 'yog', 'yorma', 'don', "noxat", 'loviya',
      'quruq meva', 'mayiz', 'yong',
    ],
  },
];

/** Strip Uzbek apostrophe variants + lowercase, so keyword matching doesn't care which apostrophe glyph a name uses. */
function normalize(text: string): string {
  return text.toLowerCase().replace(/['’ʻʼ`]/g, '');
}

/**
 * Best-effort auto-classification from a product name — powers "add a
 * product and it sorts itself" with no manual tagging. Admins can still
 * override the result; this is only the default.
 */
/** The section a name's words point to, or null when nothing in the name says what it is. */
export function guessKnownCategory(name: string): ProductCategoryId | null {
  const c = classifyProduct(name);
  if (c?.section) return c.section;
  const n = normalize(name);
  for (const rule of RULES) {
    if (rule.keywords.some((k) => n.includes(normalize(k)))) return rule.category;
  }
  return null;
}

export function guessProductCategory(name: string): ProductCategoryId {
  return guessKnownCategory(name) ?? 'YORMA_DON';
}
