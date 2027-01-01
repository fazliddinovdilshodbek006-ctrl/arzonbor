/** Small helpers shared by the "Foydalanuvchilar" pages. */

export const fmt = (n: number) => n.toLocaleString('uz-UZ').replace(/,/g, ' ');

export function ago(iso: string | null): string {
  if (!iso) return '—';
  const min = Math.round((Date.now() - new Date(iso).getTime()) / 60000);
  if (min < 1) return 'hozir';
  if (min < 60) return `${min} daq oldin`;
  const h = Math.round(min / 60);
  if (h < 24) return `${h} soat oldin`;
  const d = Math.round(h / 24);
  return d < 30 ? `${d} kun oldin` : dateLabel(iso);
}

/** Tashkent time, e.g. "14:05". */
export const clock = (iso: string) =>
  new Date(iso).toLocaleTimeString('uz-UZ', { hour: '2-digit', minute: '2-digit', timeZone: 'Asia/Tashkent' });

const MONTHS = ['yanvar', 'fevral', 'mart', 'aprel', 'may', 'iyun', 'iyul', 'avgust', 'sentabr', 'oktabr', 'noyabr', 'dekabr'];
/** The date in Tashkent (UTC+5 all year), e.g. "1-yanvar". The browser's uz-UZ dates read "M01 1". */
function tashkent(iso: string) {
  const d = new Date(new Date(iso).getTime() + 5 * 3600_000);
  return { y: d.getUTCFullYear(), m: d.getUTCMonth(), d: d.getUTCDate() };
}
export const dayLabel = (iso: string) => {
  const t = tashkent(iso);
  return `${t.d}-${MONTHS[t.m]}`;
};
export const dateLabel = (iso: string) => {
  const t = tashkent(iso);
  return `${t.d}-${MONTHS[t.m]} ${t.y}`;
};

export const PLATFORM: Record<string, string> = {
  android: 'Android',
  android_x: 'Android',
  ios: 'iPhone',
  tdesktop: 'Kompyuter',
  macos: 'Mac',
  weba: 'Telegram Web',
  webk: 'Telegram Web',
  web: 'Telegram Web',
  unigram: 'Windows',
};
export const platformName = (p: string | null) => (p ? PLATFORM[p] ?? p : "Noma'lum");

export const LANGUAGE: Record<string, string> = { uz: "O'zbek", ru: 'Rus', en: 'Ingliz', tr: 'Turk', kk: 'Qozoq', tg: 'Tojik' };

/** What each recorded action means, in the words the page shows. */
export const EVENT_LABEL: Record<string, string> = {
  session_start: 'Ilovani ochdi',
  screen: "Bo'limga o'tdi",
  search: 'Qidirdi',
  category: "Bo'lim ochdi",
  product_open: "Mahsulotni ko'rdi",
  cart_add: "Savatga qo'shdi",
  cart_remove: 'Savatdan olib tashladi',
  store_select: "Do'konni tanladi",
  store_open: "Do'kon kartasini ochdi",
  stores_view: "Do'konlar ro'yxatini ochdi",
  share: 'Ulashdi',
  watch_add: 'Arzonlashsa xabar berishni yoqdi',
  watch_remove: "Arzonlashsa xabar berishni o'chirdi",
  location: 'Joylashuvini ulashdi',
  location_denied: 'Joylashuv berilmadi',
};

export const TAB_LABEL: Record<string, string> = { home: 'Asosiy', search: 'Qidiruv', cart: 'Savat', orders: 'Buyurtmalar', profile: 'Profil' };

export const MESSAGE_KIND: Record<string, string> = {
  start: '/start javobi',
  direct: 'Siz yozgan xabar',
  broadcast: 'Hammaga xabar',
  price_drop: 'Narx tushdi xabari',
  user_text: 'Foydalanuvchi yozdi',
};

export const mapsLink = (lat: number, lng: number) => `https://www.google.com/maps?q=${lat},${lng}`;
