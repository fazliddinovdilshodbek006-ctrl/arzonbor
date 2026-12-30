import type { PreparedFileDto, PreparedResultDto } from '@arzonbor/shared';
import { api } from './api.js';

/**
 * Sends a prepared store file in parts. It lives outside the page, so moving to
 * another admin page does not stop it. The file and how far it got are kept in
 * this browser: after closing the page or losing the connection it carries on
 * from the same place.
 */

/** Rows per request; the server takes at most this many (PREPARED_PART in the API). */
const PART = 1000;
const RETRIES = 3;

export interface UploadState {
  data: PreparedFileDto | null;
  done: number;
  sum: PreparedResultDto;
  status: 'idle' | 'running' | 'stopped' | 'finished';
  error: string;
}
interface Saved {
  data: PreparedFileDto;
  done: number;
  sum: PreparedResultDto;
}

const emptySum = (): PreparedResultDto => ({ already: 0, linked: 0, flavours: 0, created: 0, junk: 0 });
let state: UploadState = { data: null, done: 0, sum: emptySum(), status: 'idle', error: '' };
const listeners = new Set<() => void>();
const set = (patch: Partial<UploadState>) => {
  state = { ...state, ...patch };
  listeners.forEach((l) => l());
};
export const getUpload = () => state;
export const subscribeUpload = (l: () => void) => {
  listeners.add(l);
  return () => void listeners.delete(l);
};

// A file is 5 MB, too big for localStorage. If the browser refuses to keep it,
// the upload still works, it just cannot carry on by itself.
const store = <T>(mode: IDBTransactionMode, run: (s: IDBObjectStore) => IDBRequest<T>): Promise<T | undefined> =>
  new Promise((resolve) => {
    try {
      const open = indexedDB.open('arzonbor-upload', 1);
      open.onupgradeneeded = () => open.result.createObjectStore('file');
      open.onerror = () => resolve(undefined);
      open.onsuccess = () => {
        const db = open.result;
        try {
          const tx = db.transaction('file', mode);
          const req = run(tx.objectStore('file'));
          const end = (v: T | undefined) => {
            db.close();
            resolve(v);
          };
          tx.oncomplete = () => end(req.result);
          tx.onerror = tx.onabort = () => end(undefined);
        } catch {
          db.close();
          resolve(undefined);
        }
      };
    } catch {
      resolve(undefined);
    }
  });
const saveFile = (data: PreparedFileDto) => store('readwrite', (s) => s.put(data, 'data'));
const saveProgress = (done: number, sum: PreparedResultDto) => store('readwrite', (s) => s.put({ done, sum }, 'progress'));
const clearSaved = () => store('readwrite', (s) => s.clear());
async function loadSaved(): Promise<Saved | null> {
  const data = (await store('readonly', (s) => s.get('data'))) as PreparedFileDto | undefined;
  if (!data?.rows?.length) return null;
  const p = (await store('readonly', (s) => s.get('progress'))) as Omit<Saved, 'data'> | undefined;
  return { data, done: p?.done ?? 0, sum: p?.sum ?? emptySum() };
}

const wait = (ms: number) => new Promise((r) => setTimeout(r, ms));
const askBeforeLeaving = (e: BeforeUnloadEvent) => e.preventDefault();

export function chooseFile(data: PreparedFileDto | null, error = '') {
  if (state.status === 'running') return;
  set({ data, done: 0, sum: emptySum(), status: 'idle', error });
}

export async function forgetUpload() {
  if (state.status === 'running') return;
  await clearSaved();
  chooseFile(null);
}

export async function startUpload() {
  const { data } = state;
  if (!data || state.status === 'running') return;
  set({ status: 'running', error: '' });
  window.addEventListener('beforeunload', askBeforeLeaving);
  // keeps the phone screen from switching off while the file is being sent
  const lock = await navigator.wakeLock?.request('screen').catch(() => null);
  try {
    if (state.done === 0) {
      await clearSaved();
      await saveFile(data);
    }
    while (state.done < data.rows.length) {
      const rows = data.rows.slice(state.done, state.done + PART);
      let r: PreparedResultDto | undefined;
      for (let attempt = 1; !r; attempt++) {
        try {
          r = await api.uploadPrepared(data.store, rows);
        } catch (e) {
          // a part is written whole or not at all, so sending it again is safe
          if (attempt >= RETRIES) throw e;
          await wait(attempt * 2000);
        }
      }
      const sum = { ...state.sum };
      for (const k of Object.keys(sum) as Array<keyof PreparedResultDto>) sum[k] += r[k];
      const done = state.done + rows.length;
      set({ done, sum });
      await saveProgress(done, sum);
    }
    await clearSaved();
    set({ status: 'finished' });
  } catch (e) {
    set({ status: 'stopped', error: (e as Error).message });
  } finally {
    window.removeEventListener('beforeunload', askBeforeLeaving);
    await lock?.release().catch(() => undefined);
  }
}

let resumed = false;
/** On opening the page: an upload that was cut off goes on by itself. */
export async function resumeUpload() {
  if (resumed || state.status !== 'idle' || state.data) return;
  resumed = true;
  const saved = await loadSaved();
  if (!saved || state.data) return;
  set({ ...saved, status: 'stopped' });
  await startUpload();
}
