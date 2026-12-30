import { useEffect, useSyncExternalStore } from 'react';
import type { PreparedFileDto } from '@arzonbor/shared';
import { chooseFile, forgetUpload, getUpload, resumeUpload, startUpload, subscribeUpload } from '../preparedUploader.js';

const fmt = (n: number) => n.toLocaleString('ru-RU').replace(/,/g, ' ');

/**
 * Loads a new store from a prepared file (.json): names, sections and matches
 * were settled before, so nothing is guessed here. The sending itself is in
 * preparedUploader.ts and survives leaving the page.
 */
export function PreparedUpload() {
  const { data, done, sum, status, error } = useSyncExternalStore(subscribeUpload, getUpload);
  const busy = status === 'running';
  const total = status === 'finished' ? sum : null;
  useEffect(() => void resumeUpload(), []);

  const pick = async (file: File | undefined) => {
    chooseFile(null);
    if (!file) return;
    try {
      const d = JSON.parse(await file.text()) as PreparedFileDto;
      if (d.kind !== 'arzonbor-prepared-store' || d.version !== 1 || !d.store?.id || !Array.isArray(d.rows) || !d.rows.length) throw new Error('format');
      chooseFile(d);
    } catch {
      chooseFile(null, "Bu tayyorlangan do'kon fayli emas (.json).");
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
      {busy && data && (
        <div style={{ display: 'grid', gap: 6, fontSize: 14 }}>
          <progress value={done} max={data.rows.length} style={{ width: '100%' }} />
          <b>
            Yozilmoqda… {fmt(done)} / {fmt(data.rows.length)}
          </b>
          <span style={{ color: 'var(--color-muted)', fontSize: 13 }}>
            Boshqa bo'limga o'tsangiz ham davom etadi. Sahifa yopilib qolsa, shu yerga qaytib kiring: qolgan joyidan o'zi davom etadi.
          </span>
        </div>
      )}
      {data && !busy && !total && (
        <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
          <button className="btn btn-primary" style={{ width: 'auto' }} onClick={startUpload}>
            {status === 'stopped' ? 'Davom ettirish' : "Ilovaga qo'shish"}
          </button>
          {status === 'stopped' && (
            <button className="btn" style={{ width: 'auto' }} onClick={forgetUpload}>
              Bu faylni bekor qilish
            </button>
          )}
        </div>
      )}
      {error && (
        <div style={{ color: 'var(--color-danger)', fontSize: 13 }}>
          {error}
          {status === 'stopped' && ` (${fmt(done)} ta qator yozilgan, takror qo'shilmaydi)`}
        </div>
      )}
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
