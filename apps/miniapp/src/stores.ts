import type { StoreDto } from '@arzonbor/shared';

/**
 * Minutes since midnight in Tashkent, where every store is — not the phone's
 * own clock zone, which can be anything (a phone set to Moscow time would
 * show a store as closed for two hours after it opens).
 */
function tashkentMinutesNow(): number {
  try {
    const parts = new Intl.DateTimeFormat('en-GB', { timeZone: 'Asia/Tashkent', hour: '2-digit', minute: '2-digit', hourCycle: 'h23' }).formatToParts(new Date());
    const h = Number(parts.find((p) => p.type === 'hour')?.value);
    const m = Number(parts.find((p) => p.type === 'minute')?.value);
    if (Number.isFinite(h) && Number.isFinite(m)) return (h % 24) * 60 + m;
  } catch {
    // very old webview without time zone data: fall through
  }
  // Tashkent is UTC+5 all year (no summer time).
  const now = new Date();
  return ((now.getUTCHours() + 5) % 24) * 60 + now.getUTCMinutes();
}

export function isOpenNow(store: StoreDto): boolean {
  const minutesNow = tashkentMinutesNow();
  const [startH, startM] = store.workingHoursStart.split(':').map(Number);
  const [endH, endM] = store.workingHoursEnd.split(':').map(Number);
  const start = startH * 60 + startM;
  const end = endH * 60 + endM;
  if (end <= start) return minutesNow >= start || minutesNow < end; // overnight hours
  return minutesNow >= start && minutesNow < end;
}

export function formatKm(km: number): string {
  return km < 10 ? km.toFixed(1) : Math.round(km).toString();
}

export interface DirectionsLink {
  id: 'yandex' | 'google' | '2gis';
  label: string;
  url: string;
}

/** Route links into the map apps people in Uzbekistan actually use. */
export function directionsLinks(store: StoreDto, from: { lat: number; lng: number } | null): DirectionsLink[] {
  if (store.lat == null || store.lng == null) return [];
  const { lat, lng } = store;
  const fromPart = from ? `${from.lat},${from.lng}` : '';
  return [
    { id: 'yandex', label: 'Yandex Maps', url: `https://yandex.uz/maps/?rtext=${fromPart}~${lat},${lng}&rtt=auto` },
    { id: 'google', label: 'Google Maps', url: `https://www.google.com/maps/dir/?api=1&destination=${lat},${lng}` },
    { id: '2gis', label: '2GIS', url: `https://2gis.uz/geo/${lng},${lat}` },
  ];
}
