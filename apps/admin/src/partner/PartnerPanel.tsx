import { useEffect, useMemo, useState } from 'react';
import { partnerApi, partnerToken, Unauthorized, type Overview, type PanelProduct, type Problem, type ProblemKind } from './partnerApi.js';
import './partner.css';

/**
 * Store-owner panel: one screen for all of a partner's stores. Plain words,
 * few buttons — the owner is a businessman, not an analyst.
 */

// Fixed store colours, by the partner's store order (validated palette, slots 1–4).
const STORE_COLORS = ['#2a78d6', '#eb6834', '#1baf7a', '#eda100'];
const som = (n: number) => `${n.toLocaleString('ru-RU')} so'm`;
const num = (n: number) => n.toLocaleString('ru-RU');

type Stores = { id: string; name: string }[];

export function PartnerPanel() {
  const [authed, setAuthed] = useState(() => !!partnerToken.get());
  if (!authed) return <PartnerLogin onDone={() => setAuthed(true)} />;
  return <PartnerShell onLogout={() => { partnerToken.clear(); setAuthed(false); }} />;
}

function PartnerLogin({ onDone }: { onDone: () => void }) {
  const [login, setLogin] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState('');
  const [busy, setBusy] = useState(false);
  const submit = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setError('');
    try {
      const r = await partnerApi.login(login, password);
      partnerToken.set(r.token);
      onDone();
    } catch (err) {
      setError(err instanceof Error ? err.message : "Kirib bo'lmadi");
    } finally {
      setBusy(false);
    }
  };
  return (
    <div className="login-page">
      <form className="login-card" onSubmit={submit}>
        <div style={{ fontSize: 22, fontWeight: 900, color: 'var(--color-primary)' }}>ArzonBor</div>
        <div style={{ fontSize: 14, color: 'var(--color-muted)', marginBottom: 8 }}>Do'konlaringiz paneli</div>
        <input className="input" placeholder="Login" autoComplete="username" value={login} onChange={(e) => setLogin(e.target.value)} required />
        <input className="input" placeholder="Parol" type="password" autoComplete="current-password" value={password} onChange={(e) => setPassword(e.target.value)} required />
        {error && <div style={{ color: 'var(--color-danger)', fontSize: 13, fontWeight: 700 }}>{error}</div>}
        <button className="btn btn-primary" style={{ width: '100%', height: 48 }} type="submit" disabled={busy}>
          {busy ? 'Kirilmoqda…' : 'Kirish'}
        </button>
        <div style={{ fontSize: 12, color: 'var(--color-muted)', textAlign: 'center' }}>
          🔒 Faqat sizning do'konlaringiz ma'lumoti. Boshqa hech kim ko'rmaydi.
        </div>
      </form>
    </div>
  );
}

function PartnerShell({ onLogout }: { onLogout: () => void }) {
  const [me, setMe] = useState<{ name: string; stores: Stores } | null>(null);
  const [overview, setOverview] = useState<Overview | null>(null);
  const [tab, setTab] = useState<'overview' | 'problems'>('overview');
  const [error, setError] = useState('');

  const load = () => {
    setError('');
    Promise.all([partnerApi.me(), partnerApi.overview()])
      .then(([m, o]) => {
        setMe(m);
        setOverview(o);
      })
      .catch((e) => (e instanceof Unauthorized ? onLogout() : setError(e.message)));
  };
  useEffect(load, []);

  const openProblems = overview ? Object.values(overview.problemCounts).reduce((a, c) => a + c.open, 0) : 0;

  return (
    <div className="hk">
      <header className="hk-head">
        <div>
          <div className="hk-brand">ArzonBor · Do'konlaringiz paneli</div>
          <div className="hk-hello">{me ? `Assalomu alaykum, ${me.name}` : 'Yuklanmoqda…'}</div>
        </div>
        <button className="btn btn-outline" onClick={onLogout}>Chiqish</button>
      </header>

      <nav className="hk-tabs">
        <button className={tab === 'overview' ? 'on' : ''} onClick={() => setTab('overview')}>Umumiy ko'rinish</button>
        <button className={tab === 'problems' ? 'on' : ''} onClick={() => setTab('problems')}>
          Tekshirish kerak {openProblems > 0 && <span className="hk-badge">{num(openProblems)}</span>}
        </button>
      </nav>

      {error && <div className="card hk-error">Ma'lumotni yuklab bo'lmadi: {error} <button className="btn btn-outline" onClick={load}>Qayta urinish</button></div>}
      {!overview && !error && <div className="card hk-loading">Do'konlaringiz ma'lumoti tayyorlanmoqda… (bir necha soniya)</div>}

      {overview && me && tab === 'overview' && <OverviewTab o={overview} stores={me.stores} onOpenProblems={() => setTab('problems')} />}
      {overview && me && tab === 'problems' && <ProblemsTab o={overview} stores={me.stores} onChanged={() => partnerApi.overview().then(setOverview).catch(() => {})} />}
    </div>
  );
}

// ───────────────────────── Overview ─────────────────────────

function OverviewTab({ o, stores, onOpenProblems }: { o: Overview; stores: Stores; onOpenProblems: () => void }) {
  const color = (id: string) => STORE_COLORS[stores.findIndex((s) => s.id === id)] ?? '#8A8F94';
  const name = (id: string) => stores.find((s) => s.id === id)?.name ?? id;
  const totalShared = o.gapBuckets.reduce((a, b) => a + b.count, 0);

  return (
    <div className="hk-body">
      <section className="hk-tiles">
        {o.stores.map((s) => (
          <div className="card hk-tile" key={s.id}>
            <div className="hk-tile-name"><i style={{ background: color(s.id) }} />{s.name}</div>
            <div className="hk-tile-num">{num(s.products)}</div>
            <div className="hk-tile-sub">mahsulot narxi bor</div>
            <div className="hk-tile-row"><span>Boshqa filialda ham bor</span><b>{num(s.shared)}</b></div>
            <div className="hk-tile-row"><span>Faqat shu filialda</span><b>{num(s.onlyHere)}</b></div>
            <div className="hk-tile-row">
              <span>Narx darajasi</span>
              <b>{s.priceIndex == null ? '—' : indexWords(s.priceIndex)}</b>
            </div>
          </div>
        ))}
      </section>

      <section className="card">
        <h2>Qaysi filial arzonroq?</h2>
        <p className="hk-note">
          Bir nechta filialda sotiladigan bir xil mahsulotlar olindi. Har filial shu mahsulotlarning necha foizida eng arzon va necha foizida eng qimmat ekanini ko'rsatadi.
        </p>
        <Legend items={[{ label: 'Eng arzon', color: '#2a78d6' }, { label: 'Eng qimmat', color: '#eb6834' }]} />
        <div className="hk-bars">
          {o.stores.map((s) => (
            <div className="hk-bar-group" key={s.id}>
              <div className="hk-bar-label">{s.name}</div>
              <Bar value={s.cheapestShare ?? 0} max={60} color="#2a78d6" text={`${s.cheapestShare ?? 0}%`} tip={`${s.name}: umumiy mahsulotlarning ${s.cheapestShare}%ida eng arzon`} />
              <Bar value={s.priciestShare ?? 0} max={60} color="#eb6834" text={`${s.priciestShare ?? 0}%`} tip={`${s.name}: umumiy mahsulotlarning ${s.priciestShare}%ida eng qimmat`} />
            </div>
          ))}
        </div>
      </section>

      <section className="card">
        <h2>Bir xil mahsulot filiallarda qanchalik farqli narxda?</h2>
        <p className="hk-note">{num(totalShared)} ta mahsulot kamida ikki filialda bor. Ular narx farqiga qarab guruhlandi.</p>
        <div className="hk-bars">
          {o.gapBuckets.map((b) => (
            <div className="hk-bar-row" key={b.label}>
              <div className="hk-bar-label">{b.label}</div>
              <Bar value={b.count} max={Math.max(...o.gapBuckets.map((x) => x.count))} color={b.label.startsWith('50') ? '#e34948' : '#2a78d6'} text={`${num(b.count)} ta`} tip={`${b.label}: ${num(b.count)} ta mahsulot (${pct(b.count, totalShared)})`} />
            </div>
          ))}
        </div>
        {o.problemCounts.price.open > 0 && (
          <button className="btn-link hk-link" onClick={onOpenProblems}>50%+ farq qilganlarni tekshirish →</button>
        )}
      </section>

      <section className="card">
        <h2>Bo'limlar bo'yicha narx darajasi</h2>
        <p className="hk-note">100 — filiallar o'rtachasi. 100 dan kam bo'lsa, shu bo'limda bu filial arzonroq; ko'p bo'lsa, qimmatroq.</p>
        <div className="hk-table-wrap">
          <table className="hk-heat">
            <thead>
              <tr>
                <th>Bo'lim</th>
                {stores.map((s) => <th key={s.id}>{s.name}</th>)}
              </tr>
            </thead>
            <tbody>
              {o.categories.map((c) => (
                <tr key={c.id}>
                  <td>{c.label}</td>
                  {stores.map((s) => {
                    const v = c.perStore[s.id];
                    return (
                      <td key={s.id} style={{ background: heat(v?.index ?? null) }} title={v ? `${s.name} · ${c.label}: ${num(v.products)} ta mahsulot` : ''}>
                        <b>{v?.index ?? '—'}</b>
                        <span>{v ? `${num(v.products)} ta` : ''}</span>
                      </td>
                    );
                  })}
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      </section>

      <section className="card">
        <h2>Filiallar orasida umumiy mahsulotlar</h2>
        <p className="hk-note">Ikki filialda bir vaqtda sotiladigan mahsulotlar soni.</p>
        <div className="hk-bars">
          {[...o.overlap].sort((a, b) => b.count - a.count).map((p) => (
            <div className="hk-bar-row" key={`${p.a}${p.b}`}>
              <div className="hk-bar-label">{name(p.a)} + {name(p.b)}</div>
              <Bar value={p.count} max={Math.max(...o.overlap.map((x) => x.count))} color="#1baf7a" text={`${num(p.count)} ta`} tip={`${name(p.a)} va ${name(p.b)}: ${num(p.count)} ta umumiy mahsulot`} />
            </div>
          ))}
        </div>
      </section>

      <section className="card hk-stock">
        <h2>Qoldiqlar</h2>
        <p className="hk-note">
          Hozirgi fayllardagi qoldiq raqamlari to'g'ri chiqmayapti (ko'pchiligi minusda). Yangi fayllar kelgach, har filialdagi qoldiq va tugayotgan mahsulotlar shu yerda ko'rinadi.
        </p>
      </section>

      <section>
        <h2 className="hk-h2-out">Tavsiyalar</h2>
        {o.recommendations.map((r) => (
          <Recommendation key={r.title} r={r} stores={stores} color={color(r.storeId)} />
        ))}
      </section>

      <div className="hk-foot">Raqamlar {new Date(o.generatedAt).toLocaleString('ru-RU')} holatiga. Yangi narx fayli yuklanganda o'zi yangilanadi.</div>
    </div>
  );
}

function indexWords(index: number) {
  const d = Math.round((index - 100) * 10) / 10;
  if (Math.abs(d) < 0.5) return "o'rtacha";
  return d > 0 ? `o'rtachadan ${d}% qimmat` : `o'rtachadan ${-d}% arzon`;
}
const pct = (a: number, b: number) => (b ? `${Math.round((a / b) * 100)}%` : '0%');

/** Diverging tint around 100: blue = cheaper, orange = pricier, grey near the middle. */
function heat(index: number | null) {
  if (index == null) return 'transparent';
  const d = Math.max(-15, Math.min(15, index - 100));
  if (Math.abs(d) < 1) return '#f1f1ef';
  const a = 0.12 + (Math.abs(d) / 15) * 0.38;
  return d < 0 ? `rgba(42,120,214,${a})` : `rgba(235,104,52,${a})`;
}

function Bar({ value, max, color, text, tip }: { value: number; max: number; color: string; text: string; tip: string }) {
  const w = max > 0 ? Math.max(1, (value / max) * 100) : 0;
  return (
    <div className="hk-bar" title={tip}>
      <div className="hk-bar-track">
        <div className="hk-bar-fill" style={{ width: `${Math.min(100, w)}%`, background: color }} />
      </div>
      <span className="hk-bar-value">{text}</span>
    </div>
  );
}

function Legend({ items }: { items: { label: string; color: string }[] }) {
  return (
    <div className="hk-legend">
      {items.map((i) => (
        <span key={i.label}><i style={{ background: i.color }} />{i.label}</span>
      ))}
    </div>
  );
}

function Recommendation({ r, stores, color }: { r: Overview['recommendations'][number]; stores: Stores; color: string }) {
  const [open, setOpen] = useState(false);
  return (
    <div className="card hk-rec">
      <button className="hk-rec-head" onClick={() => setOpen((v) => !v)}>
        <i style={{ background: color }} />
        <span>
          <b>{r.title}</b>
          <small>{r.detail}</small>
        </span>
        <span className="hk-rec-toggle">{open ? 'Yopish' : "Ko'rish"}</span>
      </button>
      {open && <PriceTable items={r.items} stores={stores} />}
    </div>
  );
}

function PriceTable({ items, stores }: { items: PanelProduct[]; stores: Stores }) {
  return (
    <div className="hk-table-wrap">
      <table className="hk-prices">
        <thead>
          <tr>
            <th>Mahsulot</th>
            {stores.map((s) => <th key={s.id}>{s.name}</th>)}
          </tr>
        </thead>
        <tbody>
          {items.map((p) => {
            const min = Math.min(...p.prices.map((x) => x.amount));
            return (
              <tr key={p.id}>
                <td>{p.name}</td>
                {stores.map((s) => {
                  const pr = p.prices.find((x) => x.storeId === s.id);
                  return (
                    <td key={s.id} className={pr && pr.amount === min && p.prices.length > 1 ? 'min' : ''}>
                      {pr ? som(pr.amount) : <span className="hk-none">yo'q</span>}
                    </td>
                  );
                })}
              </tr>
            );
          })}
        </tbody>
      </table>
    </div>
  );
}

// ───────────────────────── Problems ─────────────────────────

const KIND_INFO: Record<ProblemKind, { title: string; hint: string }> = {
  pair: {
    title: 'Bir xil mahsulotmi?',
    hint: "Bu mahsulotlar har xil filialda boshqacha yozilgan. Bir xil bo'lsa \"Ha\" ni bosing: ular birlashadi va xaridor narxlarni solishtira oladi.",
  },
  price: {
    title: 'Narxi juda farq qiladi',
    hint: "Bir mahsulot filiallarda 1,5 barobardan ko'p farqli narxda. Narx to'g'rimi yoki xato bormi, belgilang.",
  },
  unclear: {
    title: 'Nomidan tushunarsiz',
    hint: "Nomidan nimaligi va hajmi bilinmaydi. Izohga nima ekanini yozing yoki boshqa filialdagi xuddi shu mahsulotga bog'lang.",
  },
};

function ProblemsTab({ o, stores, onChanged }: { o: Overview; stores: Stores; onChanged: () => void }) {
  const [kind, setKind] = useState<ProblemKind>('pair');
  const [show, setShow] = useState<'open' | 'done'>('open');
  const [storeId, setStoreId] = useState('');
  const [q, setQ] = useState('');
  const [skip, setSkip] = useState(0);
  const [data, setData] = useState<{ total: number; items: Problem[] } | null>(null);
  const [error, setError] = useState('');
  const TAKE = 20;

  useEffect(() => {
    let off = false;
    const t = setTimeout(() => {
      setError('');
      partnerApi
        .problems({ kind, show, storeId, q: q.trim(), skip, take: TAKE })
        .then((d) => !off && setData(d))
        .catch((e) => !off && setError(e.message));
    }, 200);
    return () => {
      off = true;
      clearTimeout(t);
    };
  }, [kind, show, storeId, q, skip]);

  useEffect(() => setSkip(0), [kind, show, storeId, q]);

  const done = (productId: string) => {
    setData((d) => (d ? { total: d.total - 1, items: d.items.filter((i) => i.product.id !== productId) } : d));
    onChanged();
  };

  return (
    <div className="hk-body">
      <div className="hk-kinds">
        {(Object.keys(KIND_INFO) as ProblemKind[]).map((k) => (
          <button key={k} className={`card hk-kind ${kind === k ? 'on' : ''}`} onClick={() => setKind(k)}>
            <b>{KIND_INFO[k].title}</b>
            <span>{num(o.problemCounts[k].open)} ta kutilmoqda</span>
          </button>
        ))}
      </div>

      <div className="card hk-hint">{KIND_INFO[kind].hint}</div>

      <div className="hk-filters">
        <input className="input" placeholder="Mahsulot nomi bo'yicha qidirish" value={q} onChange={(e) => setQ(e.target.value)} />
        <select className="input" value={storeId} onChange={(e) => setStoreId(e.target.value)}>
          <option value="">Barcha filiallar</option>
          {stores.map((s) => <option key={s.id} value={s.id}>{s.name}</option>)}
        </select>
        <div className="hk-seg">
          <button className={show === 'open' ? 'on' : ''} onClick={() => setShow('open')}>Kutilmoqda</button>
          <button className={show === 'done' ? 'on' : ''} onClick={() => setShow('done')}>Javob berilgan</button>
        </div>
      </div>

      {error && <div className="card hk-error">{error}</div>}
      {!data && !error && <div className="card hk-loading">Yuklanmoqda…</div>}
      {data && data.items.length === 0 && (
        <div className="card hk-loading">{show === 'open' ? "Bu bo'limda hammasi ko'rib chiqilgan 👍" : "Hali javob berilmagan."}</div>
      )}
      {data?.items.map((p) => <ProblemCard key={`${p.kind}${p.product.id}`} p={p} stores={stores} onDone={() => done(p.product.id)} />)}

      {data && data.total > TAKE && (
        <div className="hk-pager">
          <button className="btn btn-outline" disabled={skip === 0} onClick={() => setSkip(Math.max(0, skip - TAKE))}>← Oldingi</button>
          <span>{skip + 1}–{Math.min(skip + TAKE, data.total)} / {num(data.total)}</span>
          <button className="btn btn-outline" disabled={skip + TAKE >= data.total} onClick={() => setSkip(skip + TAKE)}>Keyingi →</button>
        </div>
      )}
    </div>
  );
}

function StoreChips({ p, stores }: { p: PanelProduct; stores: Stores }) {
  return (
    <div className="hk-chips">
      {p.prices.map((x) => {
        const i = stores.findIndex((s) => s.id === x.storeId);
        return (
          <span key={x.storeId} className="hk-chip">
            <i style={{ background: STORE_COLORS[i] ?? '#8A8F94' }} />
            {stores[i]?.name ?? x.storeId}: <b>{som(x.amount)}</b>
          </span>
        );
      })}
    </div>
  );
}

const ANSWER_TEXT: Record<string, string> = {
  same: 'Bir xil — birlashtirildi',
  different: 'Boshqa-boshqa mahsulot',
  ok: "Narxlar to'g'ri",
  wrong: 'Xato bor',
  comment: 'Izoh yozildi',
};

function ProblemCard({ p, stores, onDone }: { p: Problem; stores: Stores; onDone: () => void }) {
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  const [comment, setComment] = useState('');
  const [showComment, setShowComment] = useState(false);
  const [linking, setLinking] = useState(false);

  const send = async (answer: 'same' | 'different' | 'ok' | 'wrong' | 'comment', otherId?: string) => {
    setBusy(true);
    setError('');
    try {
      await partnerApi.answer({ problem: p.kind, productId: p.product.id, answer, otherId, text: comment || undefined });
      onDone();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Xato');
    } finally {
      setBusy(false);
    }
  };

  const undo = async () => {
    if (!p.note) return;
    setBusy(true);
    try {
      await partnerApi.undo(p.note.id);
      onDone();
    } catch (e) {
      setError(e instanceof Error ? e.message : 'Xato');
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="card hk-problem">
      {p.kind === 'pair' && p.candidate ? (
        <div className="hk-pair">
          <div>
            <div className="hk-pname">{p.product.name}</div>
            <StoreChips p={p.product} stores={stores} />
          </div>
          <div className="hk-vs">=?</div>
          <div>
            <div className="hk-pname">{p.candidate.name}</div>
            <StoreChips p={p.candidate} stores={stores} />
          </div>
        </div>
      ) : (
        <div>
          <div className="hk-pname">{p.product.name}</div>
          <StoreChips p={p.product} stores={stores} />
        </div>
      )}

      {p.note ? (
        <div className="hk-answered">
          ✓ {ANSWER_TEXT[p.note.answer]}{p.note.text ? `: "${p.note.text}"` : ''}
          {!p.note.mergeId && <button className="btn-link" onClick={undo} disabled={busy}>Bekor qilish</button>}
        </div>
      ) : (
        <>
          <div className="hk-actions">
            {p.kind === 'pair' && p.candidate && (
              <>
                <button className="btn btn-primary" disabled={busy} onClick={() => send('same', p.candidate!.id)}>Ha, bir xil</button>
                <button className="btn btn-outline" disabled={busy} onClick={() => send('different')}>Yo'q, boshqa</button>
              </>
            )}
            {p.kind === 'price' && (
              <>
                <button className="btn btn-primary" disabled={busy} onClick={() => send('ok')}>Narxlar to'g'ri</button>
                <button className="btn btn-outline" disabled={busy} onClick={() => { setShowComment(true); }}>Xato bor</button>
              </>
            )}
            {p.kind === 'unclear' && p.product.prices.length === 1 && (
              <button className="btn btn-outline" disabled={busy} onClick={() => setLinking((v) => !v)}>Boshqa filialdagiga bog'lash</button>
            )}
            {!showComment && <button className="btn-link" onClick={() => setShowComment(true)}>Izoh yozish</button>}
          </div>
          {showComment && (
            <div className="hk-comment">
              <textarea
                className="input"
                rows={2}
                placeholder={p.kind === 'price' ? "Qaysi narx to'g'ri? (masalan: Anora'da 15 000 bo'lishi kerak)" : 'Masalan: bu Nestle qatig\'i, 450 g'}
                value={comment}
                onChange={(e) => setComment(e.target.value)}
              />
              <button className="btn btn-primary" disabled={busy || !comment.trim()} onClick={() => send(p.kind === 'price' ? 'wrong' : 'comment')}>Yuborish</button>
            </div>
          )}
          {linking && <LinkPicker p={p.product} stores={stores} busy={busy} onPick={(id) => send('same', id)} />}
        </>
      )}
      {error && <div className="hk-err-line">{error}</div>}
    </div>
  );
}

function LinkPicker({ p, stores, busy, onPick }: { p: PanelProduct; stores: Stores; busy: boolean; onPick: (id: string) => void }) {
  const firstWord = useMemo(() => p.name.split(/[\s,]+/).find((w) => w.length >= 3) ?? '', [p.name]);
  const [q, setQ] = useState(firstWord);
  const [list, setList] = useState<PanelProduct[] | null>(null);
  useEffect(() => {
    if (q.trim().length < 2) return setList([]);
    const t = setTimeout(() => partnerApi.search(q, p.prices[0]?.storeId).then(setList).catch(() => setList([])), 250);
    return () => clearTimeout(t);
  }, [q]);
  return (
    <div className="hk-link-box">
      <input className="input" placeholder="Boshqa filialdagi mahsulot nomi" value={q} onChange={(e) => setQ(e.target.value)} autoFocus />
      {list?.length === 0 && <div className="hk-note">Topilmadi. Boshqa so'z bilan qidirib ko'ring.</div>}
      {list?.map((x) => (
        <div key={x.id} className="hk-link-row">
          <div>
            <div className="hk-pname">{x.name}</div>
            <StoreChips p={x} stores={stores} />
          </div>
          <button className="btn btn-primary" disabled={busy} onClick={() => onPick(x.id)}>Shu bilan bir xil</button>
        </div>
      ))}
    </div>
  );
}
