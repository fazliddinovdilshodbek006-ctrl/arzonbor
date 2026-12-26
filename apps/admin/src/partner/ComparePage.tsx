import { useEffect, useMemo, useRef, useState } from 'react';
import { partnerApi, type CompareItem, type CompareItems, type CompareQuery, type CompareSort, type CompareStatus, type CompareSummary } from './partnerApi.js';
import './compare.css';

/**
 * "Narxlar": one store against its competitors, same product to same product.
 * Plain on purpose — a number, a table, a searchable list. Every figure is the
 * exact price from the store's file; the rule of the comparison is printed at
 * the bottom of the page.
 */

/** "Zelen 1-filiali (Neoclassic)" → "Zelen Neoclassic": fits a phone screen. */
const shortName = (name: string) => name.replace(/\s*\d+-filiali\s*\((.+)\)/i, ' $1');
const num = (n: number) => n.toLocaleString('ru-RU');
const sign = (n: number) => (n > 0 ? '+' : n < 0 ? '−' : '');
const pctText = (p: number) => `${sign(p)}${Math.abs(p).toFixed(1).replace('.', ',')}%`;
const share = (a: number, b: number) => (b ? `${Math.round((a / b) * 100)}%` : '0%');
const STATUS_LABEL: Record<CompareStatus, string> = { pricier: 'Qimmat', cheaper: 'Arzon', same: 'Teng' };

function daysAgo(iso: string | null) {
  if (!iso) return null;
  return Math.max(0, Math.floor((Date.now() - new Date(iso).getTime()) / 86_400_000));
}
function freshness(iso: string | null) {
  const d = daysAgo(iso);
  if (d == null) return { text: "narx sanasi yo'q", old: true };
  return { text: d === 0 ? 'narxlar bugun yangilangan' : `narxlar ${d} kun oldin`, old: d > 14 };
}

export function ComparePage({ stores }: { stores: { id: string; short: string }[] }) {
  const [storeId, setStoreId] = useState(stores[0]?.id ?? '');
  const [sum, setSum] = useState<CompareSummary | null>(null);
  const [error, setError] = useState('');
  const [vs, setVs] = useState('min');
  const [status, setStatus] = useState<CompareStatus | ''>('pricier');
  const [category, setCategory] = useState('');
  const [sort, setSort] = useState<CompareSort>('pct_desc');
  const [q, setQ] = useState('');
  const [debounced, setDebounced] = useState('');
  const [data, setData] = useState<CompareItems | null>(null);
  const [extra, setExtra] = useState<CompareItem[]>([]);
  const [busy, setBusy] = useState(false);
  const [tick, setTick] = useState(0);
  const listRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    const t = setTimeout(() => setDebounced(q.trim()), 300);
    return () => clearTimeout(t);
  }, [q]);

  useEffect(() => {
    setSum(null);
    setError('');
    setVs('min');
    setCategory('');
    partnerApi.compare(storeId).then(setSum).catch((e) => setError(e.message));
  }, [storeId, tick]);

  const query: CompareQuery = useMemo(
    () => ({ storeId, vs, status: status || undefined, category: category || undefined, q: debounced || undefined, sort }),
    [storeId, vs, status, category, debounced, sort],
  );

  useEffect(() => {
    let live = true;
    setBusy(true);
    setExtra([]);
    partnerApi
      .compareItems(query)
      .then((r) => live && (setData(r), setError('')))
      .catch((e) => live && setError(e.message))
      .finally(() => live && setBusy(false));
    return () => {
      live = false;
    };
  }, [query]);

  const names = useMemo(() => new Map(sum?.competitors.map((c) => [c.id, shortName(c.name)]) ?? []), [sum]);
  const items = data ? [...data.items, ...extra] : [];

  const more = async () => {
    setBusy(true);
    try {
      const r = await partnerApi.compareItems(query, items.length);
      setExtra((e) => [...e, ...r.items]);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Xato');
    } finally {
      setBusy(false);
    }
  };

  const pick = (s: CompareStatus | '', v = 'min') => {
    setStatus(s);
    setVs(v);
    setSort(s === 'cheaper' ? 'pct_asc' : s === '' ? 'name' : 'pct_desc');
    listRef.current?.scrollIntoView({ behavior: 'smooth', block: 'start' });
  };

  const exportCsv = async () => {
    setBusy(true);
    try {
      const r = await partnerApi.compareAll(query);
      const esc = (v: string | number) => `"${String(v).replace(/"/g, '""')}"`;
      const rows = [
        ['Mahsulot', 'Hajmi', 'Bo\'lim', 'Sizning narx', 'Eng arzon raqobatchi', 'Uning narxi', 'Farq (so\'m)', 'Farq (%)', 'Holat', 'Belgi'],
        ...r.items.map((i) => [i.name, i.size ?? '', i.category, i.mine, names.get(i.minStore) ?? i.minStore, i.min, i.diff, String(i.pct).replace('.', ','), STATUS_LABEL[i.status], i.suspect ? 'Tekshiring' : '']),
      ];
      const csv = '\ufeff' + rows.map((row) => row.map(esc).join(';')).join('\r\n');
      const a = document.createElement('a');
      a.href = URL.createObjectURL(new Blob([csv], { type: 'text/csv;charset=utf-8' }));
      a.download = `arzonbor-narxlar-${new Date().toISOString().slice(0, 10)}.csv`;
      a.click();
      URL.revokeObjectURL(a.href);
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Xato');
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="cp">
      {stores.length > 1 && (
        <div className="cp-stores" role="tablist">
          {stores.map((s) => (
            <button key={s.id} className={s.id === storeId ? 'on' : ''} onClick={() => { setStoreId(s.id); setStatus('pricier'); setSort('pct_desc'); }}>
              {s.short}
            </button>
          ))}
        </div>
      )}

      {error && (
        <div className="card cp-error">
          {error}
          <button className="btn btn-outline" onClick={() => setTick((t) => t + 1)}>Qayta urinish</button>
        </div>
      )}
      {!sum && !error && <div className="card cp-loading">Narxlar solishtirilmoqda…</div>}

      {sum && (
        <>
          <section className="card cp-hero">
            <div className="cp-hero-top">
              <h2>Raqobatchilarga nisbatan</h2>
              <span>{sum.storeName} · {num(sum.shared)} ta umumiy mahsulot</span>
            </div>
            {sum.shared === 0 ? (
              <p className="cp-empty">Raqobatchilar bilan umumiy mahsulot topilmadi.</p>
            ) : (
              <>
                <div className="cp-bar" aria-hidden>
                  <i className="g" style={{ flex: sum.counts.cheaper }} />
                  <i className="n" style={{ flex: sum.counts.same }} />
                  <i className="r" style={{ flex: sum.counts.pricier }} />
                </div>
                <div className="cp-three">
                  <button onClick={() => pick('cheaper')}><span className="g">Arzon</span><b>{num(sum.counts.cheaper)}</b><small>{share(sum.counts.cheaper, sum.shared)}</small></button>
                  <button onClick={() => pick('same')}><span>Teng</span><b>{num(sum.counts.same)}</b><small>{share(sum.counts.same, sum.shared)}</small></button>
                  <button onClick={() => pick('pricier')}><span className="r">Qimmat</span><b>{num(sum.counts.pricier)}</b><small>{share(sum.counts.pricier, sum.shared)}</small></button>
                </div>
                <p className="cp-line">
                  Arzon — narxingiz eng arzon raqobatchidan past. Qimmat — undan baland. Faqat sizda bor mahsulot: {num(sum.onlyHere)} ta.
                </p>
              </>
            )}
          </section>

          {sum.competitors.length > 0 && (
            <section className="card cp-comp">
              <h2>Kim bilan solishtirganda</h2>
              <div className="cp-table-wrap">
                <table className={`cp-table${stores.length < 2 ? ' one' : ''}`}>
                  <thead>
                    <tr><th>Raqobatchi</th><th>Umumiy</th><th>Arzon</th><th>Teng</th><th>Qimmat</th></tr>
                  </thead>
                  <tbody>
                    {sum.competitors.map((c) => {
                      const f = freshness(c.updatedAt);
                      return (
                        <tr key={c.id} onClick={() => pick('pricier', c.id)} className={vs === c.id ? 'on' : ''}>
                          <td><b>{shortName(c.name)}</b><small className={f.old ? 'old' : ''}>{f.text}</small></td>
                          <td>{num(c.shared)}</td>
                          <td className="g">{num(c.cheaper)}{c.cheaperPct != null && <small>odatda {pctText(c.cheaperPct)}</small>}</td>
                          <td>{num(c.same)}</td>
                          <td className="r">{num(c.pricier)}{c.pricierPct != null && <small>odatda {pctText(c.pricierPct)}</small>}</td>
                        </tr>
                      );
                    })}
                  </tbody>
                </table>
              </div>
              <p className="cp-line">Qatorni bossangiz, mahsulotlar faqat shu do'kon bilan solishtiriladi. "Odatda" — shu guruhdagi mahsulotlarning o'rtacha (median) farqi.</p>
            </section>
          )}

          <section className="card cp-list" ref={listRef}>
            <h2>Mahsulotlar</h2>
            <input className="input cp-search" type="search" placeholder="Mahsulot nomi bo'yicha qidirish" value={q} onChange={(e) => setQ(e.target.value)} />
            <div className="cp-selects">
              <label>Bo'lim
                <select className="input" value={category} onChange={(e) => setCategory(e.target.value)}>
                  <option value="">Hammasi</option>
                  {sum.categories.map((c) => <option key={c.id} value={c.id}>{c.label} ({num(c.count)})</option>)}
                </select>
              </label>
              <label>Kim bilan
                <select className="input" value={vs} onChange={(e) => setVs(e.target.value)}>
                  <option value="min">Hammasi (eng arzoni)</option>
                  {sum.competitors.map((c) => <option key={c.id} value={c.id}>{shortName(c.name)}</option>)}
                </select>
              </label>
              <label>Saralash
                <select className="input" value={sort} onChange={(e) => setSort(e.target.value as CompareSort)}>
                  <option value="pct_desc">Farq: qimmatdan arzonga</option>
                  <option value="pct_asc">Farq: arzondan qimmatga</option>
                  <option value="name">Nomi (A–Z)</option>
                  <option value="price_desc">Narxi: baland → past</option>
                </select>
              </label>
            </div>

            <div className="cp-tabs">
              {([['', 'Hammasi', data?.counts.all], ['pricier', 'Qimmat', data?.counts.pricier], ['cheaper', 'Arzon', data?.counts.cheaper], ['same', 'Teng', data?.counts.same]] as const).map(([k, label, n]) => (
                <button key={k} className={status === k ? 'on' : ''} onClick={() => { setStatus(k); setSort(k === 'cheaper' ? 'pct_asc' : k === '' ? 'name' : 'pct_desc'); }}>
                  {label}{n != null && <em>{num(n)}</em>}
                </button>
              ))}
            </div>

            <div className="cp-meta">
              <span>{data ? `${num(data.total)} ta mahsulot` : '…'}</span>
              <button className="btn-link" onClick={exportCsv} disabled={busy || !data?.total}>Excel uchun yuklab olish</button>
            </div>

            <div className={`cp-rows ${busy ? 'busy' : ''}`}>
              {items.map((i) => (
                <Row key={i.id} i={i} names={names} />
              ))}
              {data && items.length === 0 && <p className="cp-empty">Bu filtr bo'yicha mahsulot yo'q.</p>}
            </div>
            {data && items.length < data.total && (
              <button className="btn btn-outline cp-more" onClick={more} disabled={busy}>
                Yana {num(Math.min(30, data.total - items.length))} ta ko'rsatish
              </button>
            )}
          </section>

          <p className="cp-rule">
            Qanday solishtiriladi: bir xil mahsulot (nomi, brendi va hajmi bir xil), ikkala do'konda ham narxi bor va qoldig'i bor bo'lsa solishtiriladi.
            Farq = sizning narx − eng arzon raqobatchi narxi. Foiz = farq ÷ raqobatchi narxi. Narx 1,8 baravardan ko'p farq qilsa "Tekshiring" belgisi chiqadi: ehtimol hajmi yoki turi boshqa mahsulot. Narxlar do'konlar yuborgan oxirgi fayl yoki kassa bo'yicha; sanasi yuqoridagi jadvalda.
          </p>
        </>
      )}
    </div>
  );
}

function Row({ i, names }: { i: CompareItem; names: Map<string, string> }) {
  return (
    <div className="cp-row">
      <div className="cp-img">{i.imageUrl ? <img src={i.imageUrl} alt="" loading="lazy" /> : null}</div>
      <div className="cp-main">
        <div className="cp-name">{i.name}</div>
        <div className="cp-others">
          {i.others.map((o) => (
            <span key={o.storeId} className={o.storeId === i.minStore ? 'min' : ''}>
              {names.get(o.storeId) ?? o.storeId} <b>{num(o.amount)}</b>
            </span>
          ))}
        </div>
      </div>
      <div className="cp-nums">
        <div className="cp-mine">{num(i.mine)}</div>
        <div className={`cp-diff ${i.status}`}>
          {i.status === 'same' ? 'Teng' : `${sign(i.diff)}${num(Math.abs(i.diff))} · ${pctText(i.pct)}`}
        </div>
        {i.suspect && <div className="cp-suspect" title="Narx farqi juda katta: hajmi yoki turi boshqa mahsulot bo'lishi mumkin">Tekshiring</div>}
      </div>
    </div>
  );
}
