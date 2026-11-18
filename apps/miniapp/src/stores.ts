import type { StoreDto } from '@arzonbor/shared';

export function isOpenNow(store: StoreDto): boolean {
  const now = new Date();
  const minutesNow = now.getHours() * 60 + now.getMinutes();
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
