import { useEffect, useState } from 'react';
import { REVIEW_REASON_LABELS, toUzbekCyrillic, type ReviewReason } from '@arzonbor/shared';
import { api, type NameExceptionDto, type NameReviewItem } from '../api.js';

/**
 * Products whose Latin / Cyrillic names the automatic rules weren't sure
 * about. Fixing a name (or approving it as is) locks it: later store uploads
 * and rebuilds never overwrite it.
 */

const PAGE = 50;
const REASON_ORDER: ReviewReason[] = ['translation_missing', 'ambiguous_term', 'roundtrip', 'ts_ambiguous', 'unknown_letters', 'mixed_language', 'russian'];

function ReviewRow({ item, onDone }: { item: NameReviewItem; onDone: (id: string) => void }) {
  const [latin, setLatin] = useState(item.nameLatin ?? item.name);
  const [cyrillic, setCyrillic] = useState(item.nameCyrillic ?? '');
  const [ru, setRu] = useState(item.nameRu ?? '');
  const [saving, setSaving] = useState(false);
  const [error, setError] = useState('');

  const save = async () => {
    setSaving(true);
    setError('');
    try {
      const patch: { nameLatin?: string; nameCyrillic?: string; nameRu?: string | null; approve?: boolean } = { approve: true };
      if (ru.trim() !== (item.nameRu ?? '')) patch.nameRu = ru.trim() || null;
      if (latin !== item.nameLatin) patch.nameLatin = latin;
      if (cyrillic !== item.nameCyrillic) patch.nameCyrillic = cyrillic;
      await api.saveProductNames(item.id, patch);
      onDone(item.id);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Xatolik');
      setSaving(false);
    }
  };

  return (
    <tr>
      <td style={{ maxWidth: 260 }}>
        <div style={{ fontWeight: 700 }}>{item.nameOriginal ?? item.name}</div>
        <div style={{ fontSize: 11, color: 'var(--color-muted)', marginTop: 2 }}>
          {item.reviewReasons
            .split(',')
            .filter(Boolean)
            .map((r) => REVIEW_REASON_LABELS[r as ReviewReason] ?? r)
            .join(' · ')}
        </div>
        {item.translationIssues && (
          <div style={{ fontSize: 11, color: '#B87A0E', marginTop: 2 }}>
            Lug'atda yo'q:{' '}
            {item.translationIssues
              .split('|')
              .filter((x) => x.startsWith('missing_ru') || x.startsWith('ambiguous'))
              .map((x) => x.split(':').slice(1).join(':'))
              .join(', ')}{' '}
            — <a href="/dictionary">lug'atga qo'shing</a>, shu so'z bor hamma nom birdan to'g'rilanadi
          </div>
        )}
      </td>
      <td>
        <input className="input" style={{ padding: '4px 8px', fontSize: 12, width: 260 }} value={latin} onChange={(e) => setLatin(e.target.value)} />
        <button className="btn-link" style={{ fontSize: 11 }} onClick={() => setCyrillic(toUzbekCyrillic(latin))} type="button">
          ↓ lotindan kirillga o'girish
        </button>
      </td>
      <td>
        <input className="input" style={{ padding: '4px 8px', fontSize: 12, width: 260 }} value={cyrillic} onChange={(e) => setCyrillic(e.target.value)} />
      </td>
      <td>
        <input className="input" style={{ padding: '4px 8px', fontSize: 12, width: 220 }} placeholder="ruscha nomi" value={ru} onChange={(e) => setRu(e.target.value)} />
      </td>
      <td>
        <button className="btn btn-primary" style={{ padding: '6px 12px', fontSize: 12 }} onClick={save} disabled={saving || !latin.trim() || !cyrillic.trim()}>
          {saving ? '…' : 'Tasdiqlash'}
        </button>
        {error && <div style={{ fontSize: 11, color: 'var(--color-danger)' }}>{error}</div>}
      </td>
    </tr>
  );
}

function ExceptionsCard({ onChanged }: { onChanged: () => void }) {
  const [rows, setRows] = useState<NameExceptionDto[]>([]);
  const [latin, setLatin] = useState('');
  const [cyrillic, setCyrillic] = useState('');
  const [busy, setBusy] = useState(false);
  const [message, setMessage] = useState('');

  const load = () => api.getNameExceptions().then(setRows).catch(() => setRows([]));
  useEffect(() => {
    load();
  }, []);

  const add = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setMessage('');
    try {
      const r = await api.addNameException(latin, cyrillic);
      setLatin('');
      setCyrillic('');
      setMessage(`Saqlandi. ${r.updated} ta mahsulot nomi qayta hisoblandi.`);
      load();
      onChanged();
    } catch (err) {
      setMessage(err instanceof Error ? err.message : 'Xatolik');
    } finally {
      setBusy(false);
    }
  };

  const remove = async (id: string) => {
    setBusy(true);
    try {
      await api.deleteNameException(id);
      load();
      onChanged();
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="card" style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
      <div style={{ fontWeight: 900 }}>Istisno so'zlar lug'ati</div>
      <div style={{ fontSize: 12, color: 'var(--color-muted-dark)' }}>
        Qoida noto'g'ri o'giradigan so'zlar uchun, masalan <b>sement → цемент</b>, <b>pechenye → печенье</b>. Bu so'z bilan boshlanadigan
        uzunroq so'zlarga ham qo'llanadi (5+ harfli bo'lsa). Saqlangach hamma nomlar qayta hisoblanadi; siz tasdiqlagan nomlar o'zgarmaydi.
      </div>
      <form onSubmit={add} style={{ display: 'flex', gap: 8 }}>
        <input className="input" placeholder="lotincha (sement)" value={latin} onChange={(e) => setLatin(e.target.value)} required />
        <input className="input" placeholder="kirillcha (цемент)" value={cyrillic} onChange={(e) => setCyrillic(e.target.value)} required />
        <button className="btn btn-primary" disabled={busy}>
          Qo'shish
        </button>
      </form>
      {message && <div style={{ fontSize: 12, fontWeight: 700 }}>{message}</div>}
      {rows.length > 0 && (
        <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6 }}>
          {rows.map((r) => (
            <span key={r.id} style={{ fontSize: 12, border: '1px solid var(--color-border, #ddd)', borderRadius: 8, padding: '3px 8px' }}>
              {r.latin} → {r.cyrillic}{' '}
              <button className="btn-link" style={{ color: 'var(--color-danger)' }} onClick={() => remove(r.id)} disabled={busy} title="O'chirish">
                ×
              </button>
            </span>
          ))}
        </div>
      )}
    </div>
  );
}

export function NameReview() {
  const [reason, setReason] = useState('');
  const [query, setQuery] = useState('');
  const [items, setItems] = useState<NameReviewItem[]>([]);
  const [total, setTotal] = useState(0);
  const [counts, setCounts] = useState<Record<string, number>>({});
  const [loading, setLoading] = useState(false);
  const [rebuilding, setRebuilding] = useState(false);
  const [notice, setNotice] = useState('');

  const load = async (skip = 0) => {
    setLoading(true);
    try {
      const r = await api.getNameReview({ reason, q: query.trim(), skip, take: PAGE });
      setItems((prev) => (skip === 0 ? r.items : [...prev, ...r.items]));
      setTotal(r.total);
      setCounts(r.counts);
    } finally {
      setLoading(false);
    }
  };

  useEffect(() => {
    const id = setTimeout(() => load(0), 250);
    return () => clearTimeout(id);
  }, [reason, query]);

  const rebuild = async () => {
    setRebuilding(true);
    setNotice('');
    try {
      const r = await api.rebuildNames();
      setNotice(`${r.updated} ta mahsulot nomi qayta hisoblandi.`);
      await load(0);
    } finally {
      setRebuilding(false);
    }
  };

  const done = (id: string) => {
    setItems((prev) => prev.filter((i) => i.id !== id));
    setTotal((t) => t - 1);
  };

  return (
    <div className="main-content">
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>
          Nomlarni tekshirish <span style={{ color: 'var(--color-muted)', fontWeight: 700, fontSize: 14 }}>· {total} ta</span>
        </h1>
        <button className="btn btn-outline" onClick={rebuild} disabled={rebuilding}>
          {rebuilding ? 'Hisoblanmoqda…' : 'Nomlarni qayta hisoblash'}
        </button>
      </div>

      {notice && (
        <div className="card" style={{ padding: 14, fontSize: 13, fontWeight: 700 }}>
          {notice}
        </div>
      )}

      <div style={{ display: 'flex', flexWrap: 'wrap', gap: 8, alignItems: 'center' }}>
        <button className={reason === '' ? 'btn btn-primary' : 'btn btn-outline'} style={{ padding: '6px 12px', fontSize: 12 }} onClick={() => setReason('')}>
          Hammasi{reason === '' ? ` (${total})` : ''}
        </button>
        {REASON_ORDER.filter((r) => counts[r]).map((r) => (
          <button
            key={r}
            className={reason === r ? 'btn btn-primary' : 'btn btn-outline'}
            style={{ padding: '6px 12px', fontSize: 12 }}
            onClick={() => setReason(r)}
          >
            {REVIEW_REASON_LABELS[r]} ({counts[r]})
          </button>
        ))}
        <input className="input" style={{ marginLeft: 'auto', width: 220 }} placeholder="Nom bo'yicha qidirish" value={query} onChange={(e) => setQuery(e.target.value)} />
      </div>

      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
        <table>
          <thead>
            <tr>
              <th>Do'kondagi asl nom</th>
              <th>Lotin</th>
              <th>Kirill</th>
              <th>Ruscha</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {items.map((item) => (
              <ReviewRow key={item.id} item={item} onDone={done} />
            ))}
          </tbody>
        </table>
        {items.length === 0 && !loading && <div style={{ padding: 16, color: 'var(--color-muted)' }}>Tekshiriladigan nom yo'q.</div>}
        {items.length < total && (
          <button className="btn btn-outline" style={{ margin: '10px 0' }} onClick={() => load(items.length)} disabled={loading}>
            {loading ? 'Yuklanmoqda…' : "Yana ko'rsatish"}
          </button>
        )}
      </div>

      <ExceptionsCard onChanged={() => load(0)} />
    </div>
  );
}
