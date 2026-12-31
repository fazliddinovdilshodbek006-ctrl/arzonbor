import { useEffect, useMemo, useState } from 'react';
import {
  buildSavedMapping,
  detectColumns,
  parseSavedMapping,
  type ColumnDetection,
  type ImportLineDto,
  type ImportOptionsDto,
  type ImportPlanDto,
  type ImportResultDto,
  type ImportRowDto,
} from '@arzonbor/shared';
import { Link } from 'react-router-dom';
import { api, type AdminStoreDto } from '../api.js';
import { PreparedUpload } from '../components/PreparedUpload.js';
import { FIELDS, readSheet, toRows, unknownCsv, type Field, type SheetData } from '../importFile.js';

const SOURCE_LABEL = { saved: 'eslab qolingan', header: 'sarlavhasidan', content: "ichidagi ma'lumotdan" } as const;

/** New rows per request. */
const PART = 1000;

const fmt = (n: number | null | undefined) => (n == null ? '—' : n.toLocaleString('ru-RU').replace(/,/g, ' '));

type Tab = 'review' | 'linked' | 'created' | 'updated' | 'suspicious' | 'unknown' | 'held' | 'missing';
type Choices = Record<string, 'same' | 'new'>;
const TABS: Array<{ id: Tab; label: string; hint: string }> = [
  {
    id: 'review',
    label: 'Narxi keskin farq',
    hint: "Nomi va hajmi bazadagi mahsulot bilan bir xil, lekin narxi 70% dan ko'p farq qiladi. \"Bir xil\": o'sha kartochkaga qo'shiladi, \"Boshqa\": yangi kartochka ochiladi. Belgilanmasa, hech narsa yozilmaydi.",
  },
  { id: 'linked', label: "Boshqa do'kon bilan bog'landi", hint: "Brendi va hajmi bir xil, narxi yaqin: ilovada bitta kartochkada solishtiriladi." },
  { id: 'created', label: 'Yangi mahsulot', hint: "Nomi tozalangan, bo'limi topilgan holda qo'shiladi. Faqat ta'mi boshqa bo'lsa, o'sha mahsulotning kartochkasiga ta'm bo'lib tushadi." },
  { id: 'updated', label: "Narxi o'zgardi", hint: "Bu do'konda bor mahsulotning narxi yangilanadi." },
  { id: 'suspicious', label: 'Shubhali narx', hint: "Narx 50% dan ko'p o'zgargan, faylda xato bo'lishi mumkin. Belgilamasangiz, eski narx qoladi." },
  { id: 'unknown', label: "Bo'limi noaniq", hint: "Qo'shiladi va qidiruvda chiqadi, lekin nomidan nima ekani bilinmagani uchun \"Aniqlanmagan\" bo'limida turadi. Ro'yxatni do'konga yuborib so'rang." },
  { id: 'held', label: "Qo'shilmaydi", hint: "Narxi noto'g'ri (100 so'mdan past yoki 999 999 kabi soxta narx; bunday narx yozilmaydi, mahsulot eski narxida qoladi) yoki nomini o'qib bo'lmaydi." },
  { id: 'missing', label: "Faylda yo'q", hint: "Bu do'konda bor edi, yangi faylda yo'q: \"rastada yo'q\" deb belgilanadi." },
];

const WHY: Record<string, string> = {
  price: 'narxi farq qiladi',
  size: 'hajmi faqat bittasida yozilgan',
  unit: 'biri kg, biri litr',
  words: "nomida qo'shimcha so'z bor",
};

function Lines({ tab, lines, choices, choose }: { tab: Tab; lines: ImportLineDto[]; choices?: Choices; choose?: (code: string, c: 'same' | 'new' | null) => void }) {
  const [limit, setLimit] = useState(200);
  if (!lines.length) return <div style={{ color: 'var(--color-muted)', padding: 12 }}>Bo'sh</div>;
  return (
    <>
      <table>
        <thead>
          <tr>
            <th>Kod</th>
            <th>Fayldagi nomi</th>
            <th>Narx</th>
            {(tab === 'linked' || tab === 'review') && <th>{tab === 'review' ? "O'xshash mahsulot" : 'Katalogdagi mahsulot'}</th>}
            {(tab === 'linked' || tab === 'review') && <th>{tab === 'review' ? 'Uning narxi' : "Boshqa do'kon narxi"}</th>}
            {tab === 'review' && <th>Nimasi aniq emas</th>}
            {tab === 'review' && <th>Qaror</th>}
            {tab === 'linked' && <th>Qanday topildi</th>}
            {(tab === 'updated' || tab === 'suspicious') && <th>Eski narx</th>}
            {(tab === 'created' || tab === 'unknown') && <th>Ilovadagi nomi</th>}
            {tab === 'created' && <th>Bo'lim</th>}
            {tab === 'created' && <th>Kimning kartochkasida</th>}
            {tab === 'held' && <th>Sababi</th>}
          </tr>
        </thead>
        <tbody>
          {lines.slice(0, limit).map((l, i) => (
            <tr key={`${l.code}-${i}`}>
              <td style={{ color: 'var(--color-muted)' }}>{l.code ?? '—'}</td>
              <td>{l.name}</td>
              <td>{fmt(l.price)}</td>
              {(tab === 'linked' || tab === 'review') && (
                <td>
                  {l.productName}
                  {tab === 'review' && !l.productId && <span style={{ color: 'var(--color-muted)' }}> (shu fayldagi boshqa qator)</span>}
                </td>
              )}
              {(tab === 'linked' || tab === 'review') && <td>{fmt(l.otherPrice)}</td>}
              {tab === 'linked' && (
                <td style={{ color: 'var(--color-muted)' }}>{l.via === 'master' ? 'asosiy bazadan' : l.via === 'review' ? 'siz belgilagansiz' : l.via === 'merged' ? "birlashtirilgan koddan" : 'nomidan'}</td>
              )}
              {tab === 'review' && (
                <td style={{ color: 'var(--color-muted)' }}>
                  {WHY[l.why ?? 'words']}
                  {l.diff?.length ? `: ${l.diff.join(', ')}` : ''}
                </td>
              )}
              {tab === 'review' && l.code && choose && (
                <td style={{ whiteSpace: 'nowrap' }}>
                  {(['same', 'new'] as const).map((c) => (
                    <button
                      key={c}
                      className={choices?.[l.code!] === c ? 'btn btn-primary' : 'btn btn-outline'}
                      style={{ width: 'auto', height: 28, padding: '0 10px', fontSize: 12, marginRight: 4 }}
                      onClick={() => choose(l.code!, choices?.[l.code!] === c ? null : c)}
                    >
                      {c === 'same' ? 'Bir xil' : 'Boshqa'}
                    </button>
                  ))}
                </td>
              )}
              {(tab === 'updated' || tab === 'suspicious') && <td>{fmt(l.oldPrice)}</td>}
              {(tab === 'created' || tab === 'unknown') && <td>{l.appName}</td>}
              {tab === 'created' && <td>{l.label ?? 'Aniqlanmagan'}</td>}
              {tab === 'created' && <td style={{ color: 'var(--color-muted)' }}>{l.flavourOf ?? ''}</td>}
              {tab === 'held' && <td>{l.label}</td>}
            </tr>
          ))}
        </tbody>
      </table>
      {lines.length > limit && (
        <button className="btn-link" style={{ margin: 10 }} onClick={() => setLimit((n) => n + 500)}>
          Yana ko'rsatish ({lines.length - limit} ta qoldi)
        </button>
      )}
    </>
  );
}

export function Import() {
  const [stores, setStores] = useState<AdminStoreDto[]>([]);
  const [storeId, setStoreId] = useState('');
  const [file, setFile] = useState<File | null>(null);
  const [sheet, setSheet] = useState<SheetData | null>(null);
  const [cols, setCols] = useState<Partial<Record<Field, number>>>({});
  const [detection, setDetection] = useState<ColumnDetection | null>(null);
  /** Columns the person picked by hand: no longer a guess. */
  const [handPicked, setHandPicked] = useState<Field[]>([]);
  const [confirmed, setConfirmed] = useState<string[]>([]);
  const [choices, setChoices] = useState<Choices>({});
  const choose = (code: string, c: 'same' | 'new' | null) =>
    setChoices((prev) => {
      const next = { ...prev };
      if (c) next[code] = c;
      else delete next[code];
      return next;
    });
  const [options, setOptions] = useState<ImportOptionsDto>({ auto: true, applySuspicious: false, markMissing: true })
  /** Rows settled so far, while a big file goes through in parts. */
  const [progress, setProgress] = useState<[number, number] | null>(null);
  const [plan, setPlan] = useState<ImportPlanDto | null>(null);
  const [result, setResult] = useState<ImportResultDto | null>(null);
  const [tab, setTab] = useState<Tab>('linked');
  const [busy, setBusy] = useState<'' | 'read' | 'preview' | 'apply'>('');
  const [error, setError] = useState('');

  useEffect(() => {
    api.getStores().then(setStores).catch(() => setStores([]));
  }, []);

  const store = stores.find((s) => s.id === storeId);
  const savedJson = store?.importColumns ?? null;
  const saved = useMemo(() => parseSavedMapping(savedJson), [savedJson]);

  // Re-read when the file or the store changes (not when the saved columns
  // change after an import — that would wipe the result).
  useEffect(() => {
    setPlan(null);
    setChoices({});
    setResult(null);
    setError('');
    if (!file) return setSheet(null);
    setBusy('read');
    readSheet(file)
      .then((s) => {
        setSheet(s);
        const d = detectColumns(s.headers, s.rows, saved);
        setDetection(d);
        setHandPicked([]);
        setCols(Object.fromEntries(Object.entries(d.picks).map(([f, p]) => [f, p!.index])) as Partial<Record<Field, number>>);
      })
      .catch((e) => { console.error(e); setError("Faylni o'qib bo'lmadi. Excel (.xlsx) yoki CSV fayl tanlang."); })
      .finally(() => setBusy(''));
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [file, storeId]);

  const rows: ImportRowDto[] = useMemo(() => (sheet ? toRows(sheet, cols) : []), [sheet, cols]);
  const missingRequired = FIELDS.filter((f) => f.required && cols[f.id] == null);
  const width = sheet ? Math.max(sheet.headers.length, ...sheet.rows.slice(0, 200).map((r) => r.length)) : 0;
  const columnLabel = (i: number) => {
    const sample = sheet?.rows.find((r) => r[i] != null && String(r[i]).trim() !== '')?.[i];
    return `${sheet?.headers[i] || `${i + 1}-ustun`}${sample != null ? ` (masalan: ${String(sample).slice(0, 30)})` : ''}`;
  };
  // what the server's safety check needs to know about the columns
  const columnNotes = (): Pick<ImportOptionsDto, 'columnChanges' | 'unsureColumns'> => ({
    columnChanges: detection?.changes.length ? detection.changes : undefined,
    unsureColumns: detection?.unsure.filter((f) => !handPicked.includes(f)).map((f) => FIELDS.find((x) => x.id === f)!.label),
  });

  const partsOf = (at: number[]) => Array.from({ length: Math.ceil(at.length / PART) }, (_, i) => at.slice(i * PART, (i + 1) * PART).map((k) => rows[k]));

  // Known products first (whole file, quick), then the new ones in parts: the server stops any request after 60 seconds.
  const previewInParts = async (): Promise<ImportPlanDto> => {
    const all = await api.importPreview(storeId, rows, { ...options, ...columnNotes(), part: 'known' });
    const todo = all.pending ?? [];
    all.held ??= [];
    let done = 0;
    for (const part of partsOf(todo)) {
      setProgress([done, todo.length]);
      const p = await api.importPreview(storeId, part, { ...options, part: 'new', reviewChoices: choices });
      for (const k of ['review', 'linked', 'created', 'unknown'] as const) all[k].push(...p[k]);
      all.held.push(...(p.held ?? []));
      all.skipped += p.skipped;
      done += part.length;
    }
    return all;
  };

  const preview = async () => {
    setBusy('preview');
    setError('');
    setResult(null);
    try {
      const p = await previewInParts();
      setPlan(p);
      setConfirmed([]);
      setTab(p.review.length ? 'review' : p.linked.length ? 'linked' : p.updated.length ? 'updated' : 'created');
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setBusy('');
      setProgress(null);
    }
  };

  const apply = async () => {
    setBusy('apply');
    setError('');
    try {
      const mapping = buildSavedMapping(sheet!.headers, sheet!.rows, cols, rows.length);
      const sum = await api.importApply(storeId, rows, { ...options, ...columnNotes(), confirm: confirmed, part: 'known' }, mapping);
      const todo = plan?.pending ?? [];
      let done = 0;
      for (const part of partsOf(todo)) {
        setProgress([done, todo.length]);
        const r = await api.importApply(storeId, part, { ...options, part: 'new', markMissing: false, reviewChoices: choices });
        for (const k of ['linked', 'created', 'heldForReview'] as const) sum[k] += r[k];
        done += part.length;
      }
      setResult(sum);
      setChoices({});
      setPlan(null);
      api.getStores().then(setStores).catch(() => {});
    } catch (e) {
      setError(`${(e as Error).message} Tugmani yana bosing: yozilganlari takrorlanmaydi, qolganidan davom etadi.`);
    } finally {
      setBusy('');
      setProgress(null);
    }
  };

  const downloadUnknown = () => {
    if (!plan) return;
    const blob = new Blob(['﻿' + unknownCsv(plan.unknown)], { type: 'text/csv;charset=utf-8' });
    const a = document.createElement('a');
    a.href = URL.createObjectURL(blob);
    a.download = `${store?.name ?? 'dokon'}_noaniq_mahsulotlar.csv`;
    a.click();
  };

  const progressText = progress ? ` ${fmt(progress[0])} / ${fmt(progress[1])}` : '';
  const counts: Record<Tab, number> = plan
    ? { review: plan.review.length, linked: plan.linked.length, created: plan.created.length, updated: plan.updated.length, suspicious: plan.suspicious.length, unknown: plan.unknown.length, held: plan.held?.length ?? 0, missing: plan.missing.length }
    : { review: 0, linked: 0, created: 0, updated: 0, suspicious: 0, unknown: 0, held: 0, missing: 0 };

  return (
    <div className="main-content">
      <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>Fayl yuklash</h1>
      <div style={{ color: 'var(--color-muted)', fontSize: 14, maxWidth: 760 }}>
        Do'konning xom faylini (Excel yoki CSV) yuklang: krillcha, lotincha, xato yozilgan nomlar o'zi tozalanadi, bo'limi topiladi va boshqa
        do'konlardagi bir xil mahsulot bilan bog'lanadi. Avval nima o'zgarishini ko'rasiz, keyin tasdiqlaysiz. Qoldiq soniga qaralmaydi.
      </div>

      <div className="card stack-sm" style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 12 }}>
        <label style={{ display: 'grid', gap: 6, fontWeight: 800, fontSize: 13 }}>
          1. Do'kon
          <select className="input" value={storeId} onChange={(e) => setStoreId(e.target.value)}>
            <option value="">Tanlang…</option>
            {stores.map((s) => (
              <option key={s.id} value={s.id}>
                {s.name}
              </option>
            ))}
          </select>
          <span style={{ fontWeight: 600, color: 'var(--color-muted)' }}>
            Do'kon ro'yxatda yo'qmi? <Link to="/stores">Avval do'kon qo'shing →</Link> (nomi, manzili, joylashuvi), keyin shu sahifaga qaytib faylni yuklang.
          </span>
        </label>
        <label style={{ display: 'grid', gap: 6, fontWeight: 800, fontSize: 13 }}>
          2. Fayl
          <input className="input" type="file" accept=".xlsx,.csv" disabled={!storeId} onChange={(e) => setFile(e.target.files?.[0] ?? null)} />
          {sheet && (
            <span style={{ fontWeight: 600, color: 'var(--color-muted)' }}>
              {rows.length} ta mahsulot qatori topildi
              {sheet.headerRow >= 0 ? ` (sarlavha ${sheet.headerRow + 1}-qatorda).` : " (faylda sarlavha yo'q — ustunlar ichidagi ma'lumotdan topildi)."}
            </span>
          )}
        </label>
      </div>

      {sheet && (
        <div className="card" style={{ display: 'grid', gap: 10 }}>
          <div style={{ fontWeight: 800, fontSize: 13 }}>
            3. Ustunlar {saved ? "(bu do'kon uchun avvalgi tanlov eslab qolingan)" : '(o\'zi topildi — xato bo\'lsa, o\'zgartiring)'}
          </div>
          <div className="stack-sm" style={{ display: 'grid', gridTemplateColumns: 'repeat(3, 1fr)', gap: 10 }}>
            {FIELDS.map((f) => (
              <label key={f.id} style={{ display: 'grid', gap: 4, fontSize: 13, fontWeight: 700 }}>
                {f.label}
                {f.required ? ' *' : ''}
                <select
                  className="input"
                  value={cols[f.id] ?? ''}
                  onChange={(e) => {
                    setCols({ ...cols, [f.id]: e.target.value === '' ? undefined : Number(e.target.value) });
                    setHandPicked((h) => [...h, f.id]);
                    setPlan(null);
                  }}
                >
                  <option value="">— yo'q —</option>
                  {Array.from({ length: width }, (_, i) => (
                    <option key={i} value={i}>
                      {columnLabel(i)}
                    </option>
                  ))}
                </select>
                {detection?.picks[f.id] && !handPicked.includes(f.id) && (
                  <span style={{ fontWeight: 600, fontSize: 12, color: detection.unsure.includes(f.id) ? 'var(--color-danger)' : 'var(--color-muted)' }}>
                    {SOURCE_LABEL[detection.picks[f.id]!.source]}
                    {detection.unsure.includes(f.id) ? ' — taxmin, tekshiring' : ''}
                  </span>
                )}
              </label>
            ))}
          </div>
          {detection && detection.changes.length > 0 && (
            <div style={{ fontSize: 13, color: 'var(--color-danger)', display: 'grid', gap: 4 }}>
              <b>Bu do'konning avvalgi faylidan farqi:</b>
              {detection.changes.map((c) => (
                <span key={c}>• {c}</span>
              ))}
            </div>
          )}
          {rows.length > 0 && (
            <div style={{ fontSize: 13, color: 'var(--color-muted)' }}>
              Namuna: {rows.slice(0, 3).map((r) => `${r.name} — ${fmt(r.price)}`).join(' · ')}
            </div>
          )}
          <div style={{ display: 'flex', gap: 18, flexWrap: 'wrap', fontSize: 13, fontWeight: 700 }}>
            <label>
              <input type="checkbox" checked={!!options.markMissing} onChange={(e) => setOptions({ ...options, markMissing: e.target.checked })} /> Faylda yo'q
              mahsulotlarni "rastada yo'q" qilish
            </label>
            <label>
              <input type="checkbox" checked={!!options.applySuspicious} onChange={(e) => setOptions({ ...options, applySuspicious: e.target.checked })} />{' '}
              Shubhali narxlarni ham qo'llash
            </label>
          </div>
          <button
            className="btn btn-primary"
            style={{ width: 'auto', justifySelf: 'start' }}
            disabled={!!busy || missingRequired.length > 0 || rows.length === 0}
            onClick={preview}
          >
            {busy === 'preview' ? `Hisoblanmoqda…${progressText} (sahifani yopmang)` : '4. Nima o\'zgarishini ko\'rish'}
          </button>
          {missingRequired.length > 0 && (
            <div style={{ color: 'var(--color-danger)', fontSize: 13 }}>Tanlang: {missingRequired.map((f) => f.label).join(', ')}</div>
          )}
        </div>
      )}

      {error && <div className="card" style={{ color: 'var(--color-danger)' }}>{error}</div>}

      {result && (
        <div className="card" style={{ fontSize: 15 }}>
          <b>Tayyor.</b> {result.linked} ta mahsulot boshqa do'kon bilan bog'landi, {result.created} ta yangi qo'shildi, {result.updated} ta narx
          yangilandi, {result.markedMissing} ta "rastada yo'q" bo'ldi, {result.cheaper} tasi arzonladi, {result.pricier} tasi qimmatladi. Ilovada darhol ko'rinadi.
          {result.heldForReview > 0 && ` ${result.heldForReview} ta qator tekshiruvda qoldi: ular uchun hech narsa yozilmadi, keyingi faylda yana so'raladi.`}
        </div>
      )}

      {plan && (
        <div className="card" style={{ display: 'grid', gap: 12 }}>
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap' }}>
            {TABS.map((t) => (
              <button
                key={t.id}
                className={tab === t.id ? 'btn btn-primary' : 'btn btn-outline'}
                style={{ width: 'auto', height: 34, padding: '0 12px', fontSize: 13 }}
                onClick={() => setTab(t.id)}
              >
                {t.label}: {counts[t.id]}
              </button>
            ))}
          </div>
          <div style={{ fontSize: 13, color: 'var(--color-muted)' }}>
            {TABS.find((t) => t.id === tab)!.hint} O'zgarmagan narxlar: {plan.unchanged}, o'tkazib yuborilgan qatorlar (narxsiz yoki takror): {plan.skipped}.
          </div>
          {tab === 'unknown' && plan.unknown.length > 0 && (
            <button className="btn btn-outline" style={{ width: 'auto', justifySelf: 'start' }} onClick={downloadUnknown}>
              Do'konga yuborish uchun ro'yxatni yuklab olish (CSV)
            </button>
          )}
          <div style={{ maxHeight: 460, overflow: 'auto' }}>
            <Lines key={tab} tab={tab} lines={plan[tab] ?? []} choices={choices} choose={choose} />
          </div>
          {plan.safety.length > 0 && (
            <div style={{ display: 'grid', gap: 8, padding: 12, borderRadius: 10, background: 'var(--color-surface-alt)' }}>
              <b style={{ fontSize: 14 }}>Xavfsizlik tekshiruvi</b>
              {plan.safety.map((x) => (
                <label key={x.code} style={{ fontSize: 13, display: 'flex', gap: 8, alignItems: 'flex-start', color: x.level === 'block' ? 'var(--color-danger)' : 'inherit' }}>
                  {x.level === 'block' ? (
                    <input
                      type="checkbox"
                      checked={confirmed.includes(x.code)}
                      onChange={(e) => setConfirmed((c) => (e.target.checked ? [...c, x.code] : c.filter((k) => k !== x.code)))}
                    />
                  ) : (
                    <b style={{ color: 'var(--color-muted-dark)' }}>!</b>
                  )}
                  <span>
                    {x.message}
                    {x.level === 'block' && <b> Tekshirdim, davom etish mumkin.</b>}
                  </span>
                </label>
              ))}
            </div>
          )}
          <button
            className="btn btn-primary"
            style={{ width: 'auto', justifySelf: 'start' }}
            disabled={!!busy || plan.safety.some((x) => x.level === 'block' && !confirmed.includes(x.code))}
            onClick={apply}
          >
            {busy === 'apply' ? `Yozilmoqda…${progressText} (sahifani yopmang)` : '5. Tasdiqlash va ilovaga qo\'shish'}
          </button>
        </div>
      )}

      <PreparedUpload />
    </div>
  );
}
