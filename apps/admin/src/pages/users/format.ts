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
  return d < 30 ? `${d} kun oldin` : new Date(iso).toLocaleDateString('uz-UZ');
}

/** Tashkent time, e.g. "14:05". */
export const clock = (iso: string) =>
  new Date(iso).toLocaleTimeString('uz-UZ', { hour: '2-digit', minute: '2-digit', timeZone: 'Asia/Tashkent' });

export const dayLabel = (iso: string) =>
  new Date(iso).toLocaleDateString('uz-UZ', { day: 'numeric', month: 'short', timeZone: 'Asia/Tashkent' });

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
