import { useEffect, useMemo, useState } from 'react';
import { toUzbekCyrillic, toUzbekLatin, type BrandEntry, type GlossaryEntry } from '@arzonbor/shared';
import { api, type AiSuggestionDto, type BrandDto, type GlossaryTermDto, type MissingWordDto, type TermInput } from '../api.js';

/**
 * The Russian ↔ Uzbek dictionary and brand list used to translate product
 * names. A word or brand added here applies to every product at once
 * (current and future store uploads); a person's own name corrections stay.
 */

type Tab = 'missing' | 'terms' | 'brands';

const REASON_LABEL: Record<string, string> = {
  missing_ru: "Ruscha so'z — o'zbekchasi yo'q",
  missing_uz: "O'zbekcha so'z — ruschasi yo'q",
  ambiguous: "Ko'p ma'noli so'z",
};

const GENDERS: Array<[string, string]> = [
  ['', 'Turi'],
  ['m', 'm (он)'],
  ['f', 'f (она)'],
  ['n', 'n (оно)'],
  ['p', 'ko\'plik (они)'],
];

const small = { padding: '4px 8px', fontSize: 12 } as const;

function Notice({ text }: { text: string }) {
  if (!text) return null;
  return (
    <div className="card" style={{ padding: 12, fontSize: 13, fontWeight: 700 }}>
      {text}
    </div>
  );
}

function TermForm({
  initial,
  onSaved,
  compact,
}: {
  initial: TermInput;
  onSaved: (msg: string) => void;
  compact?: boolean;
}) {
  const [t, setT] = useState<TermInput>(initial);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');
  useEffect(() => setT(initial), [initial]);

  const save = async (e?: React.FormEvent) => {
    e?.preventDefault();
    setBusy(true);
    setError('');
    try {
      const r = await api.saveTerm(t);
      onSaved(`"${t.ru} → ${t.uz}" saqlandi. ${r.updated} ta mahsulot nomi qayta hisoblandi.`);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Xatolik');
    } finally {
      setBusy(false);
    }
  };

  return (
    <form onSubmit={save} style={{ display: 'flex', gap: 6, flexWrap: 'wrap', alignItems: 'center' }}>
      <input className="input" style={{ ...small, width: 170 }} placeholder="ruscha (кириллда)" value={t.ru} onChange={(e) => setT({ ...t, ru: e.target.value })} required />
      <span>→</span>
      <input className="input" style={{ ...small, width: 170 }} placeholder="o'zbekcha (lotinda)" value={t.uz} onChange={(e) => setT({ ...t, uz: e.target.value })} required />
      <label style={{ fontSize: 12, display: 'flex', gap: 4, alignItems: 'center' }}>
        <input type="checkbox" checked={!!t.isAdj} onChange={(e) => setT({ ...t, isAdj: e.target.checked })} />
        sifat
      </label>
      {!t.isAdj && (
        <select className="input" style={{ ...small, width: 110 }} value={t.gender ?? ''} onChange={(e) => setT({ ...t, gender: e.target.value || null })}>
          {GENDERS.map(([v, l]) => (
            <option key={v} value={v}>
              {l}
            </option>
          ))}
        </select>
      )}
      {!compact && !t.isAdj && (
        <>
          <input className="input" style={{ ...small, width: 120 }} placeholder="со вкусом … (клубники)" value={t.gen ?? ''} onChange={(e) => setT({ ...t, gen: e.target.value })} />
          <input className="input" style={{ ...small, width: 120 }} placeholder="с … (шоколадом)" value={t.ins ?? ''} onChange={(e) => setT({ ...t, ins: e.target.value })} />
        </>
      )}
      <button className="btn btn-primary" style={{ padding: '5px 12px', fontSize: 12 }} disabled={busy}>
        {busy ? '…' : 'Saqlash'}
      </button>
      {error && <span style={{ color: 'var(--color-danger)', fontSize: 12 }}>{error}</span>}
    </form>
  );
}

function MissingTab({ onNotice }: { onNotice: (s: string) => void }) {
  const [rows, setRows] = useState<MissingWordDto[]>([]);
  const [loading, setLoading] = useState(true);
  const [suggestions, setSuggestions] = useState<Record<string, AiSuggestionDto>>({});
  const [aiBusy, setAiBusy] = useState(false);
  const [aiError, setAiError] = useState('');
  const [done, setDone] = useState<Set<string>>(new Set());

  const load = () => {
    setLoading(true);
    api
      .getMissingWords()
      .then((r) => setRows(r.filter((x) => x.reason !== 'no_case_form')))
      .catch(() => setRows([]))
      .finally(() => setLoading(false));
  };
  useEffect(load, []);

  const visible = rows.filter((r) => !done.has(r.reason + r.word));

  const askAi = async () => {
    setAiBusy(true);
    setAiError('');
    try {
      const list = visible.filter((r) => r.reason !== 'ambiguous').slice(0, 40);
      const res = await api.aiSuggest(list.map((r) => ({ word: r.word, reason: r.reason, example: r.examples[0] })));
      const next = { ...suggestions };
      for (const s of res) next[s.word.toLowerCase()] = s;
      setSuggestions(next);
    } catch (err) {
      setAiError(err instanceof Error ? err.message : 'Xatolik');
    } finally {
      setAiBusy(false);
    }
  };

  const markBrand = async (word: string) => {
    const latin = toUzbekLatin(word);
    const r = await api.saveBrand({ latin: latin.charAt(0).toUpperCase() + latin.slice(1), cyrillic: toUzbekCyrillic(latin.charAt(0).toUpperCase() + latin.slice(1)) });
    onNotice(`"${word}" brend sifatida saqlandi. ${r.updated} ta nom qayta hisoblandi.`);
    setDone((d) => new Set(d).add('missing_ru' + word).add('missing_uz' + word));
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
      <div style={{ fontSize: 13, color: 'var(--color-muted-dark)' }}>
        Nomlarni tarjima qilish uchun lug'atda yetishmayotgan so'zlar, eng ko'p uchraydiganlari birinchi. Bitta so'zni saqlasangiz, u
        uchragan hamma mahsulot birdaniga to'g'rilanadi. Brend yoki nom bo'lsa — <b>"Bu brend"</b> tugmasini bosing.
      </div>
      <div style={{ display: 'flex', gap: 8, alignItems: 'center' }}>
        <button className="btn btn-outline" onClick={askAi} disabled={aiBusy || visible.length === 0}>
          {aiBusy ? "AI o'ylayapti…" : "AI'dan taklif olish (40 ta so'z)"}
        </button>
        <span style={{ fontSize: 12, color: 'var(--color-muted)' }}>AI taklifi faqat maydonlarni to'ldiradi — siz tekshirib "Saqlash"ni bosasiz.</span>
      </div>
      {aiError && <div style={{ color: 'var(--color-danger)', fontSize: 13 }}>{aiError}</div>}
      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
        <table>
          <thead>
            <tr>
              <th>So'z</th>
              <th>Nechta nomda</th>
              <th>Tarjimasi</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {visible.map((r) => {
              const s = suggestions[r.word.toLowerCase()];
              const initial: TermInput = s
                ? { ru: s.ru, uz: s.uz, isAdj: s.isAdjective, gender: s.gender }
                : r.reason === 'missing_uz'
                  ? { ru: '', uz: toUzbekLatin(r.word).toLowerCase() }
                  : { ru: r.word, uz: '' };
              return (
                <tr key={r.reason + r.word}>
                  <td style={{ maxWidth: 280 }}>
                    <div style={{ fontWeight: 800 }}>{r.word}</div>
                    <div style={{ fontSize: 11, color: 'var(--color-muted)' }}>{REASON_LABEL[r.reason] ?? r.reason}</div>
                    <div style={{ fontSize: 11, color: 'var(--color-muted)' }}>{r.examples.join(' · ')}</div>
                    {s?.isBrandOrName && <div style={{ fontSize: 11, color: '#B87A0E', fontWeight: 700 }}>AI: brend yoki nomga o'xshaydi</div>}
                    {r.reason === 'ambiguous' && (
                      <div style={{ fontSize: 11, color: '#B87A0E' }}>
                        Ma'nosi yonidagi so'zga bog'liq: butun iborani qo'shing (masalan "масло сливочное → sariyog'").
                      </div>
                    )}
                  </td>
                  <td>{r.count}</td>
                  <td>
                    <TermForm
                      compact
                      initial={initial}
                      onSaved={(msg) => {
                        onNotice(msg);
                        setDone((d) => new Set(d).add(r.reason + r.word));
                      }}
                    />
                  </td>
                  <td>
                    {r.reason !== 'ambiguous' && (
                      <button className="btn-link" style={{ fontSize: 12 }} onClick={() => markBrand(r.word)}>
                        Bu brend
                      </button>
                    )}
                  </td>
                </tr>
              );
            })}
          </tbody>
        </table>
        {!loading && visible.length === 0 && <div style={{ padding: 16, color: 'var(--color-muted)' }}>Yetishmayotgan so'z yo'q.</div>}
        {loading && <div style={{ padding: 16, color: 'var(--color-muted)' }}>Yuklanmoqda…</div>}
      </div>
    </div>
  );
}

function TermsTab({ onNotice }: { onNotice: (s: string) => void }) {
  const [builtin, setBuiltin] = useState<GlossaryEntry[]>([]);
  const [owner, setOwner] = useState<GlossaryTermDto[]>([]);
  const [q, setQ] = useState('');
  const [editing, setEditing] = useState<TermInput>({ ru: '', uz: '' });

  const load = () =>
    api.getTerms().then((r) => {
      setBuiltin(r.builtin);
      setOwner(r.owner);
    });
  useEffect(() => {
    load();
  }, []);

  const ownerByRu = useMemo(() => new Map(owner.map((o) => [o.ru, o])), [owner]);
  const query = q.trim().toLowerCase();
  const match = (ru: string, uz: string) => !query || ru.includes(query) || uz.toLowerCase().includes(query);

  const disable = async (ru: string, uz: string) => {
    const r = await api.saveTerm({ ru, uz, status: 'disabled' });
    onNotice(`"${ru}" o'chirildi. ${r.updated} ta nom qayta hisoblandi.`);
    load();
  };
  const remove = async (id: string) => {
    const r = await api.deleteTerm(id);
    onNotice(`O'chirildi. ${r.updated} ta nom qayta hisoblandi.`);
    load();
  };

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
      <div className="card" style={{ display: 'flex', flexDirection: 'column', gap: 8 }}>
        <div style={{ fontWeight: 900 }}>So'z yoki ibora qo'shish / o'zgartirish</div>
        <div style={{ fontSize: 12, color: 'var(--color-muted-dark)' }}>
          Ruschasi asosiy shaklda (sifatlar: "молочный"). Bir necha so'zli iboralar ("масло сливочное") yakka so'zlardan oldin tekshiriladi.
          "со вкусом …" va "с …" ustunlari o'zbekcha nomni ruschaga o'girishda kerak: "qulupnay ta'mli" → "со вкусом клубники".
        </div>
        <TermForm
          initial={editing}
          onSaved={(msg) => {
            onNotice(msg);
            setEditing({ ru: '', uz: '' });
            load();
          }}
        />
      </div>
      <input className="input" style={{ width: 260 }} placeholder="Lug'atdan qidirish" value={q} onChange={(e) => setQ(e.target.value)} />
      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
        <table>
          <thead>
            <tr>
              <th>Ruscha</th>
              <th>O'zbekcha</th>
              <th>Qayerdan</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {owner
              .filter((o) => match(o.ru, o.uz))
              .map((o) => (
                <tr key={o.id}>
                  <td style={{ textDecoration: o.status === 'disabled' ? 'line-through' : undefined }}>{o.ru}</td>
                  <td>{o.status === 'disabled' ? "o'chirilgan" : o.uz}</td>
                  <td style={{ fontSize: 12, color: 'var(--color-muted)' }}>siz qo'shgan</td>
                  <td>
                    <button className="btn-link" style={{ fontSize: 12 }} onClick={() => setEditing({ ru: o.ru, uz: o.uz, gender: o.gender, isAdj: o.isAdj, gen: o.gen, ins: o.ins })}>
                      O'zgartirish
                    </button>{' '}
                    <button className="btn-link" style={{ fontSize: 12, color: 'var(--color-danger)' }} onClick={() => remove(o.id)}>
                      O'chirish
                    </button>
                  </td>
                </tr>
              ))}
            {builtin
              .filter((b) => !ownerByRu.has(b.ru) && match(b.ru, b.uz))
              .map((b) => (
                <tr key={b.ru}>
                  <td>{b.ru}</td>
                  <td>{b.uz.replace('|', ' yoki ')}</td>
                  <td style={{ fontSize: 12, color: 'var(--color-muted)' }}>tayyor ro'yxat</td>
                  <td>
                    <button className="btn-link" style={{ fontSize: 12 }} onClick={() => setEditing({ ru: b.ru, uz: b.uz, gender: b.g ?? null, isAdj: !!b.adj, gen: b.gen ?? null, ins: b.ins ?? null })}>
                      O'zgartirish
                    </button>{' '}
                    <button className="btn-link" style={{ fontSize: 12, color: 'var(--color-danger)' }} onClick={() => disable(b.ru, b.uz)}>
                      O'chirish
                    </button>
                  </td>
                </tr>
              ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

function CandidateRow({ c, onDone }: { c: { name: string; count: number; examples: string[] }; onDone: (msg: string) => void }) {
  const latin0 = toUzbekLatin(c.name);
  const [latin, setLatin] = useState(latin0);
  const [cyrillic, setCyrillic] = useState(toUzbekCyrillic(latin0));
  const [busy, setBusy] = useState(false);
  const save = async (status: 'approved' | 'rejected') => {
    setBusy(true);
    try {
      const r = await api.saveBrand({ latin, cyrillic, status });
      onDone(status === 'approved' ? `"${latin}" brend sifatida saqlandi. ${r.updated} ta nom qayta hisoblandi.` : `"${c.name}" brend emas deb belgilandi.`);
    } finally {
      setBusy(false);
    }
  };
  return (
    <tr>
      <td style={{ maxWidth: 300 }}>
        <div style={{ fontWeight: 800 }}>
          {c.name} <span style={{ color: 'var(--color-muted)', fontWeight: 600 }}>· {c.count} ta</span>
        </div>
        <div style={{ fontSize: 11, color: 'var(--color-muted)' }}>{c.examples.join(' · ')}</div>
      </td>
      <td>
        <input className="input" style={{ ...small, width: 150 }} value={latin} onChange={(e) => setLatin(e.target.value)} />
      </td>
      <td>
        <input className="input" style={{ ...small, width: 150 }} value={cyrillic} onChange={(e) => setCyrillic(e.target.value)} />
      </td>
      <td style={{ whiteSpace: 'nowrap' }}>
        <button className="btn btn-primary" style={{ padding: '5px 10px', fontSize: 12 }} disabled={busy} onClick={() => save('approved')}>
          Brend
        </button>{' '}
        <button className="btn btn-outline" style={{ padding: '5px 10px', fontSize: 12 }} disabled={busy} onClick={() => save('rejected')}>
          Brend emas
        </button>
      </td>
    </tr>
  );
}

function BrandsTab({ onNotice }: { onNotice: (s: string) => void }) {
  const [candidates, setCandidates] = useState<Array<{ name: string; count: number; examples: string[] }>>([]);
  const [builtin, setBuiltin] = useState<BrandEntry[]>([]);
  const [owner, setOwner] = useState<BrandDto[]>([]);
  const [q, setQ] = useState('');
  const [form, setForm] = useState({ latin: '', cyrillic: '', aliases: '' });

  const load = () => {
    api.getBrandCandidates().then(setCandidates).catch(() => setCandidates([]));
    api.getBrands().then((r) => {
      setBuiltin(r.builtin);
      setOwner(r.owner);
    });
  };
  useEffect(load, []);

  const add = async (e: React.FormEvent) => {
    e.preventDefault();
    const r = await api.saveBrand(form);
    onNotice(`"${form.latin}" saqlandi. ${r.updated} ta nom qayta hisoblandi.`);
    setForm({ latin: '', cyrillic: '', aliases: '' });
    load();
  };
  const query = q.trim().toLowerCase();
  const ownerLatin = new Set(owner.map((o) => o.latin.toLowerCase()));

  return (
    <div style={{ display: 'flex', flexDirection: 'column', gap: 10 }}>
      <div style={{ fontSize: 13, color: 'var(--color-muted-dark)' }}>
        Brend hech qachon tarjima qilinmaydi: lotin nomda lotin shakli, kirill va rus nomda kirill shakli yoziladi.
      </div>
      <form className="card" onSubmit={add} style={{ display: 'flex', gap: 6, flexWrap: 'wrap', alignItems: 'center' }}>
        <b style={{ fontSize: 13 }}>Brend qo'shish:</b>
        <input className="input" style={{ ...small, width: 150 }} placeholder="Lotincha (Yashkino)" value={form.latin} onChange={(e) => setForm({ ...form, latin: e.target.value })} required />
        <input className="input" style={{ ...small, width: 150 }} placeholder="Kirillcha (Яшкино)" value={form.cyrillic} onChange={(e) => setForm({ ...form, cyrillic: e.target.value })} required />
        <input className="input" style={{ ...small, width: 220 }} placeholder="Boshqa yozilishlari, vergul bilan" value={form.aliases} onChange={(e) => setForm({ ...form, aliases: e.target.value })} />
        <button className="btn btn-primary" style={{ padding: '5px 12px', fontSize: 12 }}>
          Saqlash
        </button>
      </form>

      <div style={{ fontWeight: 900, marginTop: 6 }}>Brendga o'xshagan nomlar ({candidates.length})</div>
      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
        <table>
          <thead>
            <tr>
              <th>Nom</th>
              <th>Lotin</th>
              <th>Kirill</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {candidates.map((c) => (
              <CandidateRow
                key={c.name}
                c={c}
                onDone={(msg) => {
                  onNotice(msg);
                  setCandidates((list) => list.filter((x) => x.name !== c.name));
                }}
              />
            ))}
          </tbody>
        </table>
        {candidates.length === 0 && <div style={{ padding: 16, color: 'var(--color-muted)' }}>Yangi nomzod yo'q.</div>}
      </div>

      <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginTop: 6 }}>
        <b>Brendlar ro'yxati</b>
        <input className="input" style={{ width: 220 }} placeholder="Qidirish" value={q} onChange={(e) => setQ(e.target.value)} />
      </div>
      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
        <table>
          <thead>
            <tr>
              <th>Lotin</th>
              <th>Kirill</th>
              <th>Qayerdan</th>
              <th />
            </tr>
          </thead>
          <tbody>
            {owner
              .filter((o) => !query || o.latin.toLowerCase().includes(query) || o.cyrillic.toLowerCase().includes(query))
              .map((o) => (
                <tr key={o.id}>
                  <td style={{ textDecoration: o.status === 'rejected' ? 'line-through' : undefined }}>{o.latin}</td>
                  <td>{o.status === 'rejected' ? 'brend emas' : o.cyrillic}</td>
                  <td style={{ fontSize: 12, color: 'var(--color-muted)' }}>siz qo'shgan</td>
                  <td>
                    <button
                      className="btn-link"
                      style={{ fontSize: 12, color: 'var(--color-danger)' }}
                      onClick={async () => {
                        const r = await api.deleteBrand(o.id);
                        onNotice(`O'chirildi. ${r.updated} ta nom qayta hisoblandi.`);
                        load();
                      }}
                    >
                      O'chirish
                    </button>
                  </td>
                </tr>
              ))}
            {builtin
              .filter((b) => !ownerLatin.has(b.latin.toLowerCase()))
              .filter((b) => !query || b.latin.toLowerCase().includes(query) || b.cyrillic.toLowerCase().includes(query))
              .map((b) => (
                <tr key={b.latin}>
                  <td>{b.latin}</td>
                  <td>{b.cyrillic}</td>
                  <td style={{ fontSize: 12, color: 'var(--color-muted)' }}>tayyor ro'yxat</td>
                  <td>
                    <button className="btn-link" style={{ fontSize: 12 }} onClick={() => setForm({ latin: b.latin, cyrillic: b.cyrillic, aliases: (b.aliases ?? []).join(', ') })}>
                      O'zgartirish
                    </button>
                  </td>
                </tr>
              ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}

export function Dictionary() {
  const [tab, setTab] = useState<Tab>('missing');
  const [notice, setNotice] = useState('');
  const TABS: Array<[Tab, string]> = [
    ['missing', "Yetishmayotgan so'zlar"],
    ['terms', "Lug'at"],
    ['brands', 'Brendlar'],
  ];
  return (
    <div className="main-content">
      <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>Lug'at va brendlar</h1>
      <div style={{ display: 'flex', gap: 8 }}>
        {TABS.map(([id, label]) => (
          <button key={id} className={tab === id ? 'btn btn-primary' : 'btn btn-outline'} style={{ padding: '6px 14px', fontSize: 13 }} onClick={() => setTab(id)}>
            {label}
          </button>
        ))}
      </div>
      <Notice text={notice} />
      {tab === 'missing' && <MissingTab onNotice={setNotice} />}
      {tab === 'terms' && <TermsTab onNotice={setNotice} />}
      {tab === 'brands' && <BrandsTab onNotice={setNotice} />}
    </div>
  );
}
