import { useState } from 'react';
import type { PreparedFileDto, PreparedResultDto } from '@arzonbor/shared';
import { api } from '../api.js';

/** Rows per request; the server takes at most this many (PREPARED_PART in the API). */
const PART = 1000;
const fmt = (n: number) => n.toLocaleString('ru-RU').replace(/,/g, ' ');

/**
 * Loads a new store from a prepared file (.json): names, sections and matches
 * were settled before, so nothing is guessed here. Sent in parts; if the
 * connection drops, pressing the button again carries on without duplicates.
 */
export function PreparedUpload() {
  const [data, setData] = useState<PreparedFileDto | null>(null);
  const [done, setDone] = useState(0);
  const [total, setTotal] = useState<PreparedResultDto | null>(null);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  const pick = async (file: File | undefined) => {
    setData(null);
    setTotal(null);
    setDone(0);
    setError('');
    if (!file) return;
    try {
      const d = JSON.parse(await file.text()) as PreparedFileDto;
      if (d.kind !== 'arzonbor-prepared-store' || d.version !== 1 || !d.store?.id || !Array.isArray(d.rows) || !d.rows.length) throw new Error('format');
      setData(d);
    } catch {
      setError("Bu tayyorlangan do'kon fayli emas (.json).");
    }
  };

  const upload = async () => {
    if (!data) return;
    setBusy(true);
    setError('');
    const sum: PreparedResultDto = { already: 0, linked: 0, flavours: 0, created: 0, junk: 0 };
    let at = 0;
    try {
      for (; at < data.rows.length; at += PART) {
        setDone(at);
        const r = await api.uploadPrepared(data.store, data.rows.slice(at, at + PART));
        for (const k of Object.keys(sum) as Array<keyof PreparedResultDto>) sum[k] += r[k] ?? 0;
      }
      setDone(data.rows.length);
      setTotal(sum);
    } catch (e) {
      setError(`${(e as Error).message} (${fmt(at)} ta qator yozilgan). Tugmani yana bosing: qolgan joyidan davom etadi, takror qo'shilmaydi.`);
    } finally {
      setBusy(false);
    }
  };

  const same = data?.rows.filter((r) => r.sameAs).length ?? 0;
  const flavours = data?.rows.filter((r) => r.flavourOf).length ?? 0;
  return (
    <div className="card" style={{ display: 'grid', gap: 10 }}>
      <label style={{ display: 'grid', gap: 6, fontWeight: 800, fontSize: 13 }}>
        Tayyorlangan yangi do'kon fayli (.json)
        <input className="input" type="file" accept=".json" disabled={busy} onChange={(e) => pick(e.target.files?.[0])} />
        <span style={{ fontWeight: 600, color: 'var(--color-muted)' }}>
          Nomlari, bo'limlari va boshqa do'konlar bilan bog'lanishi oldindan tekshirilgan fayl. Do'konning o'zi ham shu fayldan ochiladi.
        </span>
      </label>
      {data && (
        <div style={{ fontSize: 14 }}>
          <b>{data.store.name}</b>, {data.store.address}. {fmt(data.rows.length)} ta mahsulot: {fmt(same)} tasi mavjud kartochkaga narx bo'lib,{' '}
          {fmt(flavours)} tasi ta'm bo'lib tushadi, {fmt(data.rows.length - same - flavours)} tasi yangi.
        </div>
      )}
      {data && !total && (
        <button className="btn btn-primary" style={{ width: 'auto', justifySelf: 'start' }} disabled={busy} onClick={upload}>
          {busy ? `Yozilmoqda… ${fmt(done)} / ${fmt(data.rows.length)} (sahifani yopmang)` : "Ilovaga qo'shish"}
        </button>
      )}
      {error && <div style={{ color: 'var(--color-danger)', fontSize: 13 }}>{error}</div>}
      {total && (
        <div style={{ fontSize: 15 }}>
          <b>Tayyor.</b> {fmt(total.linked)} ta narx mavjud kartochkalarga, {fmt(total.flavours)} ta ta'm qo'shildi, {fmt(total.created)} ta yangi mahsulot
          ochildi{total.already ? `, ${fmt(total.already)} tasi oldin yozilgan edi` : ''}.
          {total.junk ? ` ${fmt(total.junk)} ta qator soxta narxi (999 999 kabi to'qqizlar yoki 100 so'mdan past) uchun qo'shilmadi.` : ''}
        </div>
      )}
    </div>
  );
}
