import { getToken } from './api.js';
import { getTelegramWebApp } from './telegram.js';

/**
 * Tells the server what the shopper does in the app, for the admin
 * "Foydalanuvchilar" page (test week). Events wait in a small queue and go in
 * one request every few seconds, or when the app is hidden. Nothing here may
 * ever break or slow the app: every error is swallowed.
 */
export type TrackType =
  | 'session_start'
  | 'screen'
  | 'search'
  | 'category'
  | 'product_open'
  | 'cart_add'
  | 'cart_remove'
  | 'store_select'
  | 'store_open'
  | 'stores_view'
  | 'share'
  | 'location'
  | 'location_denied';

interface TrackEvent {
  type: TrackType;
  productId?: string;
  storeId?: string;
  text?: string;
  num?: number;
  at: number;
}

const BASE_URL = import.meta.env.VITE_API_URL ?? 'http://localhost:4000';
const MAX_QUEUE = 100;
let queue: TrackEvent[] = [];
let extra: { platform?: string; startParam?: string; lat?: number; lng?: number } = {};
let timer: ReturnType<typeof setTimeout> | null = null;
let lastSearch = '';

function schedule(ms = 4000) {
  if (timer) return;
  timer = setTimeout(() => {
    timer = null;
    void flush();
  }, ms);
}

export function track(type: TrackType, data: Omit<TrackEvent, 'type' | 'at'> = {}): void {
  try {
    // The same words typed again (or a page of more results) count once.
    if (type === 'search') {
      const key = (data.text ?? '').trim().toLowerCase();
      if (!key || key === lastSearch) return;
      lastSearch = key;
    }
    queue.push({ type, ...data, at: Date.now() });
    if (queue.length > MAX_QUEUE) queue = queue.slice(-MAX_QUEUE);
    schedule();
  } catch {
    /* never break the app */
  }
}

/** The user shared their location: the server works out which stores are nearest. */
export function trackLocation(lat: number, lng: number): void {
  extra.lat = lat;
  extra.lng = lng;
  track('location');
}

let started = false;
/** Once per app open. */
export function trackSessionStart(): void {
  if (started) return;
  started = true;
  const webApp = getTelegramWebApp();
  extra.platform = webApp?.platform;
  extra.startParam = webApp?.initDataUnsafe.start_param;
  track('session_start');
}

export async function flush(keepalive = false): Promise<void> {
  const token = getToken();
  if (queue.length === 0) return;
  // Signed in through Telegram a moment after start: wait for the token.
  if (!token) {
    schedule(3000);
    return;
  }
  const events = queue.splice(0, 50);
  const body = JSON.stringify({ events, ...extra });
  const hadLocation = events.some((e) => e.type === 'location');
  try {
    const res = await fetch(`${BASE_URL}/events`, {
      method: 'POST',
      keepalive,
      headers: { 'Content-Type': 'application/json', Authorization: `Bearer ${token}` },
      body,
    });
    if (res.status >= 500) queue.unshift(...events); // try again with the next batch
    else if (hadLocation) {
      delete extra.lat;
      delete extra.lng;
    }
  } catch {
    queue.unshift(...events);
  }
  if (queue.length) schedule();
}

if (typeof document !== 'undefined') {
  document.addEventListener('visibilitychange', () => {
    if (document.visibilityState === 'hidden') void flush(true);
  });
}
