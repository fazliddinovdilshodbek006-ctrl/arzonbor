import { useEffect, useState } from 'react';
import { api } from '../api.js';

// Products the shopper follows for price drops, loaded once per app open and
// shared by every product sheet.
let ids: Set<string> | null = null;
let loading: Promise<Set<string>> | null = null;
const listeners = new Set<() => void>();

function load(): Promise<Set<string>> {
  if (ids) return Promise.resolve(ids);
  loading ??= api
    .getWatches()
    .then((list) => (ids = new Set(list)))
    .catch(() => (ids = new Set()));
  return loading;
}

/** Whether this product is followed, and a toggle that saves it on the server. */
export function useWatch(productId: string, enabled: boolean) {
  const [, setTick] = useState(0);
  useEffect(() => {
    const listener = () => setTick((n) => n + 1);
    listeners.add(listener);
    if (enabled) void load().then(listener);
    return () => {
      listeners.delete(listener);
    };
  }, [enabled]);

  const watching = ids?.has(productId) ?? false;
  const toggle = async (): Promise<boolean> => {
    const set = await load();
    const next = !set.has(productId);
    if (next) set.add(productId);
    else set.delete(productId);
    listeners.forEach((l) => l());
    try {
      if (next) await api.watchProduct(productId);
      else await api.unwatchProduct(productId);
      return true;
    } catch {
      // Put it back as it was: the server didn't take it.
      if (next) set.delete(productId);
      else set.add(productId);
      listeners.forEach((l) => l());
      return false;
    }
  };
  return { watching, ready: ids != null, toggle };
}
