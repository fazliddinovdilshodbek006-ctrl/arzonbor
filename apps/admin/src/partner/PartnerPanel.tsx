import { useEffect, useMemo, useRef, useState } from 'react';
import { partnerApi, partnerToken, Unauthorized, type Overview, type PanelProduct, type PartnerNote, type Problem, type ProblemKind } from './partnerApi.js';
import { ComparePage } from './ComparePage.js';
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
        <img src="/brand/logo-kunduzgi.svg" alt="ArzonBor" style={{ height: 72, width: 'auto', alignSelf: 'flex-start' }} />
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
  const [tab, setTab] = useState<'compare' | 'problems'>('compare');
  const [error, setError] = useState('');

  const fail = (e: unknown) => (e instanceof Unauthorized ? onLogout() : setError(e instanceof Error ? e.message : 'Xato'));
  const load = () => {
    setError('');
    partnerApi
      .me()
      .then((m) => setMe({ name: m.name, stores: m.stores.map((s, i) => ({ id: s.id, name: s.name, short: shortName(s.name), color: STORE_COLORS[i] ?? '#8A8F94' })) }))
      .catch(fail);
    // The "Tekshirish" numbers take longer; the price screen does not wait for them.
    partnerApi.overview().then(setOverview).catch((e) => e instanceof Unauthorized && onLogout());
  };
  useEffect(load, []);

  // Counts change on the spot when the owner answers (no reload of everything).
  const countDelta = (kind: ProblemKind, d: number) =>
    setOverview((o) => (o ? { ...o, problemCounts: { ...o.problemCounts, [kind]: { ...o.problemCounts[kind], open: Math.max(0, o.problemCounts[kind].open + d) } } } : o));

  const openProblems = overview ? Object.values(overview.problemCounts).reduce((a, c) => a + c.open, 0) : 0;
  const go = (t: 'compare' | 'problems') => {
    setTab(t);
    window.scrollTo({ top: 0 });
  };

  return (
    <div className="hk">
      <header className="hk-head">
        <div>
          <div className="hk-brand">ArzonBor · {me && me.stores.length < 2 ? me.stores[0]?.name : "Do'konlaringiz paneli"}</div>
          <div className="hk-hello">{me ? `Assalomu alaykum, ${me.name}` : 'Yuklanmoqda…'}</div>
        </div>
        <button className="btn-link hk-logout" onClick={onLogout}>Chiqish</button>
      </header>

      <nav className="hk-tabs">
        <button className={tab === 'compare' ? 'on' : ''} onClick={() => go('compare')}>Narxlar</button>
        <button className={tab === 'problems' ? 'on' : ''} onClick={() => go('problems')}>
          Tekshirish {openProblems > 0 && <span className="hk-badge">{num(openProblems)}</span>}
        </button>
      </nav>

      {error && <div className="card hk-error">Ma'lumotni yuklab bo'lmadi: {error} <button className="btn btn-outline" onClick={load}>Qayta urinish</button></div>}
      {!me && !error && <div className="card hk-loading">Yuklanmoqda…</div>}

      {me && tab === 'compare' && <ComparePage stores={me.stores} />}
      {me && tab === 'problems' && !overview && <div className="card hk-loading">Tekshiriladigan mahsulotlar tayyorlanmoqda… (bir necha soniya)</div>}
      {me && overview && tab === 'problems' && (
        <>
          {me.stores.length > 1 && <StoreLegend stores={me.stores} />}
          <ProblemsTab o={overview} stores={me.stores} onCount={countDelta} />
        </>
      )}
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
  /** One shop: nothing to compare between branches, only names to explain. */
  const single = stores.length < 2;
  const [kind, setKind] = useState<ProblemKind>(single ? 'unclear' : 'pair');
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
      {!single && <div className="hk-kinds">
        {(Object.keys(KIND_INFO) as ProblemKind[]).map((k) => (
          <button key={k} className={`hk-kind ${kind === k ? 'on' : ''}`} onClick={() => setKind(k)}>
            <b>{KIND_INFO[k].short}</b>
            <span>{num(o.problemCounts[k].open)}</span>
          </button>
        ))}
      </div>}

      <div className="hk-hint">
        {single ? "Bu mahsulotlarning nomidan nimaligi va hajmi bilinmaydi. Nima ekanini yozib yuboring: xaridor ularni qidirib topadigan bo'ladi." : KIND_INFO[kind].hint}
      </div>

      <div className="hk-filters">
        <input className="input" type="search" placeholder="Nomi bo'yicha qidirish" value={q} onChange={(e) => setQ(e.target.value)} />
        <div className="hk-filter-row">
          {!single && <select className="input" value={storeId} onChange={(e) => setStoreId(e.target.value)}>
            <option value="">Barcha filiallar</option>
            {stores.map((s) => <option key={s.id} value={s.id}>{s.short}</option>)}
          </select>}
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
                {stores.length > 1 && p.product.prices.length === 1 && (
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
