import { useEffect, useMemo, useRef, useState } from 'react';
import { partnerApi, partnerToken, Unauthorized, type Overview, type PanelProduct, type PartnerNote, type Problem, type ProblemKind } from './partnerApi.js';
import './partner.css';

/**
 * Store-owner panel: one screen for all of a partner's stores. Built for a
 * phone first. Plain words, few buttons — the owner is a businessman, not an
 * analyst. Every store keeps one colour everywhere (cards, charts, prices).
 */

// Fixed store colours, by the partner's store order (validated palette, slots 1–4).
const STORE_COLORS = ['#2a78d6', '#eb6834', '#1baf7a', '#eda100'];
const som = (n: number) => `${n.toLocaleString('ru-RU')} so'm`;
const num = (n: number) => n.toLocaleString('ru-RU');
/** "Zelen 1-filiali (Neoclassic)" → "Zelen Neoclassic": fits a phone screen. */
const shortName = (name: string) => name.replace(/\s*\d+-filiali\s*\((.+)\)/i, ' $1');

type Store = { id: string; name: string; short: string; color: string };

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
    <div className="login-page hk-login">
      <form className="login-card" onSubmit={submit}>
        <div style={{ fontSize: 22, fontWeight: 900, color: 'var(--color-primary)' }}>ArzonBor</div>
        <div style={{ fontSize: 14, color: 'var(--color-muted)', marginBottom: 8 }}>Do'konlaringiz paneli</div>
        <input className="input" placeholder="Login" autoComplete="username" autoCapitalize="none" value={login} onChange={(e) => setLogin(e.target.value)} required />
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
  const [me, setMe] = useState<{ name: string; stores: Store[] } | null>(null);
  const [overview, setOverview] = useState<Overview | null>(null);
  const [tab, setTab] = useState<'overview' | 'problems'>('overview');
  const [error, setError] = useState('');

  const load = () => {
    setError('');
    Promise.all([partnerApi.me(), partnerApi.overview()])
      .then(([m, o]) => {
        setMe({ name: m.name, stores: m.stores.map((s, i) => ({ id: s.id, name: s.name, short: shortName(s.name), color: STORE_COLORS[i] ?? '#8A8F94' })) });
        setOverview(o);
      })
      .catch((e) => (e instanceof Unauthorized ? onLogout() : setError(e.message)));
  };
  useEffect(load, []);

  // Counts change on the spot when the owner answers (no reload of everything).
  const countDelta = (kind: ProblemKind, d: number) =>
    setOverview((o) => (o ? { ...o, problemCounts: { ...o.problemCounts, [kind]: { ...o.problemCounts[kind], open: Math.max(0, o.problemCounts[kind].open + d) } } } : o));

  const openProblems = overview ? Object.values(overview.problemCounts).reduce((a, c) => a + c.open, 0) : 0;
  const go = (t: 'overview' | 'problems') => {
    setTab(t);
    window.scrollTo({ top: 0 });
  };

  return (
    <div className="hk">
      <header className="hk-head">
        <div>
          <div className="hk-brand">ArzonBor · Do'konlaringiz paneli</div>
          <div className="hk-hello">{me ? `Assalomu alaykum, ${me.name}` : 'Yuklanmoqda…'}</div>
        </div>
        <button className="btn-link hk-logout" onClick={onLogout}>Chiqish</button>
      </header>

      <nav className="hk-tabs">
        <button className={tab === 'overview' ? 'on' : ''} onClick={() => go('overview')}>Umumiy ko'rinish</button>
        <button className={tab === 'problems' ? 'on' : ''} onClick={() => go('problems')}>
          Tekshirish {openProblems > 0 && <span className="hk-badge">{num(openProblems)}</span>}
        </button>
      </nav>

      {me && <StoreLegend stores={me.stores} />}

      {error && <div className="card hk-error">Ma'lumotni yuklab bo'lmadi: {error} <button className="btn btn-outline" onClick={load}>Qayta urinish</button></div>}
      {!overview && !error && <div className="card hk-loading">Do'konlaringiz ma'lumoti tayyorlanmoqda… (bir necha soniya)</div>}

      {overview && me && tab === 'overview' && <OverviewTab o={overview} stores={me.stores} onOpenProblems={() => go('problems')} />}
      {overview && me && tab === 'problems' && <ProblemsTab o={overview} stores={me.stores} onCount={countDelta} />}
    </div>
  );
}

function StoreLegend({ stores }: { stores: Store[] }) {
  return (
    <div className="hk-store-legend">
      {stores.map((s) => (
        <span key={s.id}><i style={{ background: s.color }} />{s.short}</span>
      ))}
    </div>
  );
}

// ───────────────────────── Overview ─────────────────────────

function OverviewTab({ o, stores, onOpenProblems }: { o: Overview; stores: Store[]; onOpenProblems: () => void }) {
  const store = (id: string) => stores.find((s) => s.id === id);
  const totalShared = o.gapBuckets.reduce((a, b) => a + b.count, 0);

  return (
    <div className="hk-body">
      <section className="hk-tiles">
        {o.stores.map((s) => (
          <div className="card hk-tile" key={s.id} style={{ borderTopColor: store(s.id)?.color }}>
            <div className="hk-tile-name">{store(s.id)?.short ?? s.name}</div>
            <div className="hk-tile-num">{num(s.products)}</div>
            <div className="hk-tile-sub">mahsulot</div>
            <div className="hk-tile-row"><span>Boshqa filialda ham bor</span><b>{num(s.shared)}</b></div>
            <div className="hk-tile-row"><span>Faqat shu yerda</span><b>{num(s.onlyHere)}</b></div>
            <div className="hk-tile-row"><span>Narxi</span><b>{s.priceIndex == null ? '—' : indexWords(s.priceIndex)}</b></div>
          </div>
        ))}
      </section>

      <section className="card">
        <h2>Qaysi filial arzonroq?</h2>
        <p className="hk-note">Bir nechta filialda sotiladigan bir xil mahsulotlarda: har filial necha foizida eng arzon va necha foizida eng qimmat.</p>
        <Legend items={[{ label: 'Eng arzon', color: '#2a78d6' }, { label: 'Eng qimmat', color: '#eb6834' }]} />
        <div className="hk-bars">
          {o.stores.map((s) => (
            <div className="hk-bar-group" key={s.id}>
              <div className="hk-bar-label"><i style={{ background: store(s.id)?.color }} />{store(s.id)?.short ?? s.name}</div>
              <Bar value={s.cheapestShare ?? 0} max={60} color="#2a78d6" text={`${s.cheapestShare ?? 0}%`} tip={`Umumiy mahsulotlarning ${s.cheapestShare}%ida eng arzon`} />
              <Bar value={s.priciestShare ?? 0} max={60} color="#eb6834" text={`${s.priciestShare ?? 0}%`} tip={`Umumiy mahsulotlarning ${s.priciestShare}%ida eng qimmat`} />
            </div>
          ))}
        </div>
      </section>

      <section className="card">
        <h2>Bir xil mahsulot filiallarda qanchalik farqli narxda?</h2>
        <p className="hk-note">{num(totalShared)} ta mahsulot kamida ikki filialda bor.</p>
        <div className="hk-bars">
          {o.gapBuckets.map((b) => (
            <div className="hk-bar-row" key={b.label}>
              <div className="hk-bar-label">{b.label}</div>
              <Bar value={b.count} max={Math.max(...o.gapBuckets.map((x) => x.count))} color={b.label.startsWith('50') ? '#e34948' : '#2a78d6'} text={`${num(b.count)} ta`} tip={`${num(b.count)} ta mahsulot (${pct(b.count, totalShared)})`} />
            </div>
          ))}
        </div>
        {o.problemCounts.price.open > 0 && (
          <button className="btn btn-outline hk-wide" onClick={onOpenProblems}>50%+ farq qilganlarni tekshirish →</button>
        )}
      </section>

      <section className="card">
        <h2>Bo'limlar bo'yicha narx</h2>
        <p className="hk-note">
          100 — filiallar o'rtachasi. <span className="hk-swatch" style={{ background: heat(94) }} /> kamroq = shu bo'limda arzonroq, <span className="hk-swatch" style={{ background: heat(106) }} /> ko'proq = qimmatroq.
        </p>
        <div className="hk-heat">
          <div className="hk-heat-row hk-heat-head">
            <span />
            {stores.map((s) => <span key={s.id} style={{ borderBottomColor: s.color }}>{s.short}</span>)}
          </div>
          {o.categories.map((c) => (
            <div className="hk-heat-row" key={c.id}>
              <span className="hk-heat-cat">{c.label}</span>
              {stores.map((s) => {
                const v = c.perStore[s.id];
                return (
                  <span key={s.id} className="hk-heat-cell" style={{ background: heat(v?.index != null ? Math.round(v.index) : null) }} title={v ? `${s.name} · ${c.label}: ${num(v.products)} ta mahsulot` : ''}>
                    <b>{v?.index != null ? Math.round(v.index) : '—'}</b>
                  </span>
                );
              })}
            </div>
          ))}
        </div>
      </section>

      <section className="card">
        <h2>Filiallarda umumiy mahsulotlar</h2>
        <p className="hk-note">Ikki filialda bir vaqtda sotiladigan mahsulotlar soni.</p>
        <div className="hk-bars">
          {[...o.overlap].sort((a, b) => b.count - a.count).map((p) => (
            <div className="hk-bar-row" key={`${p.a}${p.b}`}>
              <div className="hk-bar-label">
                <i style={{ background: store(p.a)?.color }} />{store(p.a)?.short} + <i style={{ background: store(p.b)?.color }} />{store(p.b)?.short}
              </div>
              <Bar value={p.count} max={Math.max(...o.overlap.map((x) => x.count))} color="#1baf7a" text={`${num(p.count)} ta`} tip={`${num(p.count)} ta umumiy mahsulot`} />
            </div>
          ))}
        </div>
      </section>

      <section className="card hk-stock">
        <h2>Qoldiqlar</h2>
        <p className="hk-note" style={{ margin: 0 }}>
          Hozirgi fayllardagi qoldiq raqamlari to'g'ri chiqmayapti. Yangi fayllar kelgach, har filialdagi qoldiq va tugayotgan mahsulotlar shu yerda ko'rinadi.
        </p>
      </section>

      <section>
        <h2 className="hk-h2-out">Tavsiyalar</h2>
        {o.recommendations.map((r) => (
          <Recommendation key={r.title} r={r} stores={stores} />
        ))}
      </section>

      <div className="hk-foot">Raqamlar {new Date(o.generatedAt).toLocaleString('ru-RU')} holatiga. Yangi narx fayli yuklanganda o'zi yangilanadi.</div>
    </div>
  );
}

function indexWords(index: number) {
  const d = Math.round((index - 100) * 10) / 10;
  if (Math.abs(d) < 0.5) return "o'rtacha";
  const t = String(Math.abs(d)).replace('.', ',');
  return d > 0 ? `${t}% qimmat` : `${t}% arzon`;
}
const pct = (a: number, b: number) => (b ? `${Math.round((a / b) * 100)}%` : '0%');

/** Diverging tint around 100: blue = cheaper, orange = pricier, grey near the middle. */
function heat(index: number | null) {
  if (index == null) return '#f6f6f4';
  const d = Math.max(-8, Math.min(8, index - 100));
  if (Math.abs(d) < 1) return '#efefec';
  const a = 0.15 + (Math.abs(d) / 8) * 0.4;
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

function Recommendation({ r, stores }: { r: Overview['recommendations'][number]; stores: Store[] }) {
  const [open, setOpen] = useState(false);
  const s = stores.find((x) => x.id === r.storeId);
  return (
    <div className="card hk-rec" style={{ borderLeftColor: s?.color }}>
      <button className="hk-rec-head" onClick={() => setOpen((v) => !v)}>
        <span>
          <b>{s ? r.title.replace(s.name, s.short) : r.title}</b>
          <small>{r.detail}</small>
        </span>
        <span className="hk-rec-toggle">{open ? '▲' : '▼'}</span>
      </button>
      {open && (
        <div className="hk-rec-body">
          <div className="hk-note">{r.kind === 'pricier' ? 'Eng katta farqli 20 tasi:' : 'Birinchi 20 tasi:'}</div>
          {r.items.map((p) => (
            <PriceCard key={p.id} p={p} stores={stores} focus={r.storeId} />
          ))}
        </div>
      )}
    </div>
  );
}

/** One product with its price in each store: store colour on every cell, cheapest marked. */
function PriceCard({ p, stores, focus }: { p: PanelProduct; stores: Store[]; focus?: string }) {
  const min = Math.min(...p.prices.map((x) => x.amount));
  return (
    <div className="hk-pcard">
      <div className="hk-pname">{p.name}</div>
      <div className="hk-pgrid">
        {stores.map((s) => {
          const pr = p.prices.find((x) => x.storeId === s.id);
          const cheapest = pr && p.prices.length > 1 && pr.amount === min;
          return (
            <div key={s.id} className={`hk-pcell ${pr ? '' : 'none'} ${focus === s.id ? 'focus' : ''}`} style={{ borderLeftColor: s.color, background: pr ? `${s.color}14` : undefined }}>
              <span>{s.short}</span>
              <b className={cheapest ? 'min' : ''}>{pr ? som(pr.amount) : "yo'q"}{cheapest ? ' ✓' : ''}</b>
              {pr && focus === s.id && !cheapest && p.prices.length > 1 && <em className="hk-up">+{Math.round((pr.amount / min - 1) * 100)}% qimmat</em>}
            </div>
          );
        })}
      </div>
    </div>
  );
}

// ───────────────────────── Problems ─────────────────────────

const KIND_INFO: Record<ProblemKind, { title: string; short: string; hint: string }> = {
  pair: {
    title: 'Bir xil mahsulotmi?',
    short: 'Bir xilmi?',
    hint: "Bu mahsulotlar har xil filialda boshqacha yozilgan. Bir xil bo'lsa \"Ha\" ni bosing: ular birlashadi va xaridor narxlarni solishtira oladi.",
  },
  price: {
    title: 'Narxi juda farq qiladi',
    short: 'Narx farqi',
    hint: "Bir mahsulot filiallarda 1,5 barobardan ko'p farqli narxda. Narx to'g'rimi yoki xato bormi, belgilang.",
  },
  unclear: {
    title: 'Nomidan tushunarsiz',
    short: 'Tushunarsiz',
    hint: "Nomidan nimaligi va hajmi bilinmaydi. Nima ekanini yozing yoki boshqa filialdagi xuddi shu mahsulotga bog'lang.",
  },
};

type Answer = { answer: PartnerNote['answer']; otherId?: string; text?: string };

function ProblemsTab({ o, stores, onCount }: { o: Overview; stores: Store[]; onCount: (k: ProblemKind, d: number) => void }) {
  const [kind, setKind] = useState<ProblemKind>('pair');
  const [show, setShow] = useState<'open' | 'done'>('open');
  const [storeId, setStoreId] = useState('');
  const [q, setQ] = useState('');
  const [skip, setSkip] = useState(0);
  const [items, setItems] = useState<Problem[] | null>(null);
  const [total, setTotal] = useState(0);
  const [error, setError] = useState('');
  const [toast, setToast] = useState('');
  const [reload, setReload] = useState(0);
  const pending = useRef(0);
  const TAKE = 20;

  useEffect(() => {
    let off = false;
    const t = setTimeout(() => {
      setError('');
      partnerApi
        .problems({ kind, show, storeId, q: q.trim(), skip, take: TAKE })
        .then((d) => {
          if (off) return;
          setItems(d.items);
          setTotal(d.total);
        })
        .catch((e) => !off && setError(e.message));
    }, 200);
    return () => {
      off = true;
      clearTimeout(t);
    };
  }, [kind, show, storeId, q, skip, reload]);

  useEffect(() => {
    setSkip(0);
    setItems(null);
  }, [kind, show, storeId, q]);

  // The card leaves at once; the answer is saved in the background. If saving
  // fails, the card comes back with the reason.
  const answer = (p: Problem, a: Answer) => {
    const index = items?.findIndex((x) => x.product.id === p.product.id) ?? -1;
    setItems((list) => list?.filter((x) => x.product.id !== p.product.id) ?? list);
    setTotal((t) => t - 1);
    onCount(p.kind, -1);
    pending.current += 1;
    partnerApi
      .answer({ problem: p.kind, productId: p.product.id, ...a })
      .then(() => {
        pending.current -= 1;
        // Nearly through this page: fetch the next answers-waiting ones.
        setItems((list) => {
          if (list && list.length < 4 && pending.current === 0) setReload((r) => r + 1);
          return list;
        });
      })
      .catch((e) => {
        pending.current -= 1;
        // Already merged from another card: nothing left to answer here.
        if (e instanceof Error && e.message === 'Mahsulot topilmadi') return;
        setItems((list) => {
          if (!list) return list;
          const next = [...list];
          next.splice(Math.max(0, Math.min(index, next.length)), 0, p);
          return next;
        });
        setTotal((t) => t + 1);
        onCount(p.kind, 1);
        setToast(`"${p.product.name}" saqlanmadi: ${e instanceof Error ? e.message : 'xato'}`);
      });
  };

  const undo = (p: Problem) => {
    if (!p.note) return;
    setItems((list) => list?.filter((x) => x.product.id !== p.product.id) ?? list);
    setTotal((t) => t - 1);
    onCount(p.kind, 1);
    partnerApi.undo(p.note.id).catch((e) => setToast(e instanceof Error ? e.message : 'Xato'));
  };

  useEffect(() => {
    if (!toast) return;
    const t = setTimeout(() => setToast(''), 6000);
    return () => clearTimeout(t);
  }, [toast]);

  return (
    <div className="hk-body">
      <div className="hk-kinds">
        {(Object.keys(KIND_INFO) as ProblemKind[]).map((k) => (
          <button key={k} className={`hk-kind ${kind === k ? 'on' : ''}`} onClick={() => setKind(k)}>
            <b>{KIND_INFO[k].short}</b>
            <span>{num(o.problemCounts[k].open)}</span>
          </button>
        ))}
      </div>

      <div className="hk-hint">{KIND_INFO[kind].hint}</div>

      <div className="hk-filters">
        <input className="input" type="search" placeholder="Nomi bo'yicha qidirish" value={q} onChange={(e) => setQ(e.target.value)} />
        <div className="hk-filter-row">
          <select className="input" value={storeId} onChange={(e) => setStoreId(e.target.value)}>
            <option value="">Barcha filiallar</option>
            {stores.map((s) => <option key={s.id} value={s.id}>{s.short}</option>)}
          </select>
          <div className="hk-seg">
            <button className={show === 'open' ? 'on' : ''} onClick={() => setShow('open')}>Kutilmoqda</button>
            <button className={show === 'done' ? 'on' : ''} onClick={() => setShow('done')}>Javob berilgan</button>
          </div>
        </div>
      </div>

      {error && <div className="card hk-error">{error}</div>}
      {!items && !error && <div className="card hk-loading">Yuklanmoqda…</div>}
      {items && items.length === 0 && (
        <div className="card hk-loading">{show === 'open' ? "Bu bo'limda hammasi ko'rib chiqilgan 👍" : 'Hali javob berilmagan.'}</div>
      )}
      {items?.map((p) => (
        <ProblemCard key={`${p.kind}${p.product.id}`} p={p} stores={stores} onAnswer={(a) => answer(p, a)} onUndo={() => undo(p)} />
      ))}

      {items && total > TAKE && (
        <div className="hk-pager">
          <button className="btn btn-outline" disabled={skip === 0} onClick={() => { setSkip(Math.max(0, skip - TAKE)); window.scrollTo({ top: 0 }); }}>←</button>
          <span>{num(skip + 1)}–{num(Math.min(skip + TAKE, total))} / {num(total)}</span>
          <button className="btn btn-outline" disabled={skip + TAKE >= total} onClick={() => { setSkip(skip + TAKE); window.scrollTo({ top: 0 }); }}>→</button>
        </div>
      )}

      {toast && <div className="hk-toast" onClick={() => setToast('')}>{toast}</div>}
    </div>
  );
}

function StoreChips({ p, stores }: { p: PanelProduct; stores: Store[] }) {
  return (
    <div className="hk-chips">
      {p.prices.map((x) => {
        const s = stores.find((st) => st.id === x.storeId);
        return (
          <span key={x.storeId} className="hk-chip" style={{ borderLeftColor: s?.color, background: s ? `${s.color}14` : undefined }}>
            {s?.short ?? x.storeId}: <b>{som(x.amount)}</b>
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

function ProblemCard({ p, stores, onAnswer, onUndo }: { p: Problem; stores: Store[]; onAnswer: (a: Answer) => void; onUndo: () => void }) {
  const [comment, setComment] = useState('');
  const [mode, setMode] = useState<'' | 'comment' | 'link'>('');

  return (
    <div className="card hk-problem">
      {p.kind === 'pair' && p.candidate ? (
        <div className="hk-pair">
          <div>
            <div className="hk-pname">{p.product.name}</div>
            <StoreChips p={p.product} stores={stores} />
          </div>
          <div className="hk-vs">bir xilmi?</div>
          <div>
            <div className="hk-pname">{p.candidate.name}</div>
            <StoreChips p={p.candidate} stores={stores} />
          </div>
        </div>
      ) : (
        <div>
          <div className="hk-pname">
            {p.product.name}
            {p.kind === 'price' && p.ratio ? <span className="hk-ratio">{String(p.ratio).replace('.', ',')} barobar farq</span> : null}
          </div>
          <StoreChips p={p.product} stores={stores} />
        </div>
      )}

      {p.note ? (
        <div className="hk-answered">
          ✓ {ANSWER_TEXT[p.note.answer]}{p.note.text ? `: "${p.note.text}"` : ''}
          {!p.note.mergeId && <button className="btn-link" onClick={onUndo}>Bekor qilish</button>}
        </div>
      ) : (
        <>
          <div className="hk-actions">
            {p.kind === 'pair' && p.candidate && (
              <>
                <button className="btn btn-primary" onClick={() => onAnswer({ answer: 'same', otherId: p.candidate!.id })}>Ha, bir xil</button>
                <button className="btn btn-outline" onClick={() => onAnswer({ answer: 'different' })}>Yo'q, boshqa</button>
              </>
            )}
            {p.kind === 'price' && (
              <>
                <button className="btn btn-primary" onClick={() => onAnswer({ answer: 'ok' })}>Narxlar to'g'ri</button>
                <button className="btn btn-outline" onClick={() => setMode('comment')}>Xato bor</button>
              </>
            )}
            {p.kind === 'unclear' && (
              <>
                <button className="btn btn-primary" onClick={() => setMode(mode === 'comment' ? '' : 'comment')}>Nima ekanini yozish</button>
                {p.product.prices.length === 1 && (
                  <button className="btn btn-outline" onClick={() => setMode(mode === 'link' ? '' : 'link')}>Boshqa filialdagiga bog'lash</button>
                )}
              </>
            )}
            {p.kind !== 'unclear' && mode !== 'comment' && <button className="btn-link" onClick={() => setMode('comment')}>Izoh yozish</button>}
          </div>
          {mode === 'comment' && (
            <div className="hk-comment">
              <textarea
                className="input"
                rows={2}
                autoFocus
                placeholder={p.kind === 'price' ? "Qaysi narx to'g'ri? (masalan: Anora'da 15 000 bo'lishi kerak)" : "Masalan: bu Nestle qatig'i, 450 g"}
                value={comment}
                onChange={(e) => setComment(e.target.value)}
              />
              <button
                className="btn btn-primary"
                disabled={!comment.trim()}
                onClick={() => onAnswer({ answer: p.kind === 'price' ? 'wrong' : 'comment', text: comment.trim() })}
              >
                Yuborish
              </button>
            </div>
          )}
          {mode === 'link' && <LinkPicker p={p.product} stores={stores} onPick={(id) => onAnswer({ answer: 'same', otherId: id })} />}
        </>
      )}
    </div>
  );
}

function LinkPicker({ p, stores, onPick }: { p: PanelProduct; stores: Store[]; onPick: (id: string) => void }) {
  const firstWord = useMemo(() => p.name.split(/[\s,]+/).find((w) => w.length >= 3) ?? '', [p.name]);
  const [q, setQ] = useState(firstWord);
  const [list, setList] = useState<PanelProduct[] | null>(null);
  useEffect(() => {
    if (q.trim().length < 2) return setList([]);
    setList(null);
    const t = setTimeout(() => partnerApi.search(q, p.prices[0]?.storeId).then(setList).catch(() => setList([])), 250);
    return () => clearTimeout(t);
  }, [q]);
  return (
    <div className="hk-link-box">
      <input className="input" type="search" placeholder="Boshqa filialdagi mahsulot nomi" value={q} onChange={(e) => setQ(e.target.value)} />
      {list === null && <div className="hk-note">Qidirilmoqda…</div>}
      {list?.length === 0 && <div className="hk-note">Topilmadi. Boshqa so'z bilan qidirib ko'ring.</div>}
      {list?.map((x) => (
        <div key={x.id} className="hk-link-row">
          <div>
            <div className="hk-pname">{x.name}</div>
            <StoreChips p={x} stores={stores} />
          </div>
          <button className="btn btn-primary" onClick={() => onPick(x.id)}>Shu bilan bir xil</button>
        </div>
      ))}
    </div>
  );
}
