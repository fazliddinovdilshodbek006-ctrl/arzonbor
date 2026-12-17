import { useEffect, useState } from 'react';
import { api, type MergeDto } from '../api.js';

const REASON: Record<MergeDto['reason'], string> = {
  equal: 'Nomi bir xil',
  description: "Faqat qadoq/ta'rif so'zi farqli",
  detail: "Bittasida qo'shimcha so'z bor",
  partner: "Do'kon egasi tasdiqlagan (hamkor paneli)",
  instore: "Bitta do'kon bir mahsulotni ikki marta yozgan",
};

/**
 * Products two stores list under different spellings are merged into one card
 * (automatically on file import, or with the button here). A wrong merge can be
 * split back: the removed product returns with its prices.
 */
export function Merges() {
  const [merges, setMerges] = useState<MergeDto[] | null>(null);
  const [filter, setFilter] = useState<'' | MergeDto['reason']>('detail');
  const [q, setQ] = useState('');
  const [found, setFound] = useState<number | null>(null);
  const [busy, setBusy] = useState(false);
  const [msg, setMsg] = useState('');

  const load = () => api.getMerges().then(setMerges).catch(() => setMerges([]));
  useEffect(() => {
    load();
  }, []);

  const search = async () => {
    setBusy(true);
    setMsg('');
    try {
      setFound((await api.findDuplicates()).pairs.length);
    } finally {
      setBusy(false);
    }
  };
  const merge = async () => {
    setBusy(true);
    try {
      const r = await api.mergeDuplicates();
      setMsg(`${r.merged} ta mahsulot birlashtirildi.`);
      setFound(null);
      load();
    } finally {
      setBusy(false);
    }
  };
  const undo = async (id: string) => {
    await api.undoMerge(id);
    setMerges((list) => list?.filter((m) => m.id !== id) ?? null);
  };

  const shown = (merges ?? []).filter(
    (m) => (!filter || m.reason === filter) && (!q || `${m.fromName} ${m.intoName}`.toLowerCase().includes(q.toLowerCase())),
  );

  return (
    <div className="main-content">
      <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>
        Birlashtirilgan mahsulotlar <span style={{ color: 'var(--color-muted)', fontWeight: 700, fontSize: 14 }}>· {merges?.length ?? '…'} ta</span>
      </h1>
      <div style={{ color: 'var(--color-muted)', fontSize: 14, maxWidth: 760 }}>
        Ikki do'kon bir mahsulotni turlicha yozsa ("Pepsi 1,5 л" va "PEPSI 1.5L"), ular bitta kartochkaga birlashtiriladi. Noto'g'ri birlashganini
        "Ajratish" bilan qaytaring. Eng ko'p tekshirishga arziydigani — "qo'shimcha so'z bor" turi.
      </div>

      <div className="card" style={{ display: 'flex', gap: 12, alignItems: 'center', flexWrap: 'wrap' }}>
        <button className="btn btn-outline" style={{ width: 'auto' }} disabled={busy} onClick={search}>
          Katalogdan takrorlarni qidirish
        </button>
        {found != null && (
          <>
            <span>{found} ta juft topildi.</span>
            {found > 0 && (
              <button className="btn btn-primary" style={{ width: 'auto' }} disabled={busy} onClick={merge}>
                Birlashtirish
              </button>
            )}
          </>
        )}
        {msg && <span>{msg}</span>}
      </div>

      <div className="card" style={{ display: 'flex', gap: 10, flexWrap: 'wrap' }}>
        <select className="input" style={{ width: 260 }} value={filter} onChange={(e) => setFilter(e.target.value as typeof filter)}>
          <option value="">Hammasi</option>
          {Object.entries(REASON).map(([k, v]) => (
            <option key={k} value={k}>
              {v}
            </option>
          ))}
        </select>
        <input className="input" style={{ width: 260 }} placeholder="Qidirish" value={q} onChange={(e) => setQ(e.target.value)} />
      </div>

      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
        <table>
          <thead>
            <tr>
              <th>Olib tashlangan nom</th>
              <th>Qaysi mahsulotga qo'shildi</th>
              <th>Sabab</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {shown.slice(0, 500).map((m) => (
              <tr key={m.id}>
                <td>{m.fromName}</td>
                <td>{m.intoName}</td>
                <td style={{ color: 'var(--color-muted)' }}>{REASON[m.reason] ?? m.reason}</td>
                <td>
                  <button className="btn-link" onClick={() => undo(m.id)}>
                    Ajratish
                  </button>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
        {shown.length > 500 && <div style={{ padding: 10, color: 'var(--color-muted)' }}>Birinchi 500 tasi ko'rsatildi — qidiruvdan foydalaning.</div>}
      </div>
    </div>
  );
}
