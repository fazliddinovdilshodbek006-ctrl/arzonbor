import { prisma } from '../db.js';

/**
 * What the Mini App reports (admin "Foydalanuvchilar" page). Kept to a fixed
 * list so a wrong or hostile client can't fill the table with anything else.
 */
export const EVENT_TYPES = [
  'session_start', // the app was opened
  'screen', // a tab/screen was shown (text = its name)
  'search', // text = the words, num = how many results
  'category', // a section was opened (text = section)
  'product_open', // productId, text = where from (search, home, cart...)
  'cart_add', // productId
  'cart_remove', // productId
  'store_select', // storeId: picked as the shop to buy the cart at
  'store_open', // storeId: store card opened
  'stores_view', // the stores list/map was opened
  'share', // productId or text = cart
  'watch_add', // productId ("arzonlashsa xabar ber")
  'watch_remove', // productId
  'location', // the user shared location (num = metres to nearest store, storeId = nearest)
  'location_denied', // asked, but no location came
] as const;
export type EventType = (typeof EVENT_TYPES)[number];
const TYPE_SET = new Set<string>(EVENT_TYPES);
export const isEventType = (t: unknown): t is EventType => typeof t === 'string' && TYPE_SET.has(t);

export interface EventInput {
  type: EventType;
  productId?: string | null;
  storeId?: string | null;
  text?: string | null;
  num?: number | null;
  at?: Date;
}

const clip = (s: unknown, n: number) => (typeof s === 'string' && s.trim() ? s.trim().slice(0, n) : null);
const int = (v: unknown) => (typeof v === 'number' && Number.isFinite(v) ? Math.max(-2e9, Math.min(2e9, Math.round(v))) : null);

export function cleanEvent(raw: Record<string, unknown>, now: Date): EventInput | null {
  if (!isEventType(raw.type)) return null;
  // The client stamps events when they happen (a batch can be sent later); trust it within 1 day.
  const ts = typeof raw.at === 'number' ? new Date(raw.at) : null;
  const at = ts && Math.abs(now.getTime() - ts.getTime()) < 86_400_000 ? ts : now;
  return {
    type: raw.type,
    productId: clip(raw.productId, 64),
    storeId: clip(raw.storeId, 64),
    text: clip(raw.text, 120),
    num: int(raw.num),
    at,
  };
}

export async function recordEvents(userId: string, events: EventInput[]): Promise<void> {
  if (events.length === 0) return;
  await prisma.userEvent.createMany({
    data: events.map((e) => ({
      userId,
      type: e.type,
      productId: e.productId ?? null,
      storeId: e.storeId ?? null,
      text: e.text ?? null,
      num: e.num ?? null,
      createdAt: e.at ?? new Date(),
    })),
  });
}

/** Records one event and never throws: monitoring must not break the real request. */
export async function recordEvent(userId: string, e: EventInput, log?: { warn: (o: object, m: string) => void }): Promise<void> {
  try {
    await recordEvents(userId, [e]);
  } catch (err) {
    log?.warn({ err: (err as Error).message }, 'recordEvent failed');
  }
}

/** Great-circle distance in metres. */
export function distanceM(a: { lat: number; lng: number }, b: { lat: number; lng: number }): number {
  const R = 6_371_000;
  const rad = Math.PI / 180;
  const dLat = (b.lat - a.lat) * rad;
  const dLng = (b.lng - a.lng) * rad;
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(a.lat * rad) * Math.cos(b.lat * rad) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}

/** The 3 nearest stores to a point, nearest first — the same ones the app lists first. */
export async function nearestStores(point: { lat: number; lng: number }, take = 3) {
  const stores = await prisma.store.findMany({
    where: { lat: { not: null }, lng: { not: null } },
    select: { id: true, name: true, lat: true, lng: true },
  });
  return stores
    .map((s) => ({ id: s.id, name: s.name, m: Math.round(distanceM(point, { lat: s.lat as number, lng: s.lng as number })) }))
    .sort((a, b) => a.m - b.m)
    .slice(0, take);
}
