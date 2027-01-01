import { lazy, Suspense, useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import type { MonitorCountRow, MonitorOverviewDto } from '@arzonbor/shared';
import { api } from '../../api.js';
import { fmt, LANGUAGE, platformName } from './format.js';

const UsersMap = lazy(() => import('./UsersMap.js'));

function Stat({ label, value, sub }: { label: string; value: string; sub?: string }) {
  return (
    <div className="card">
      <div style={{ fontSize: 12, fontWeight: 700, color: 'var(--color-muted)' }}>{label}</div>
      <div style={{ fontSize: 26, fontWeight: 900, marginTop: 4 }}>{value}</div>
      {sub && <div style={{ fontSize: 12, fontWeight: 700, color: 'var(--color-muted-dark)', marginTop: 2 }}>{sub}</div>}
    </div>
  );
}

function Title({ children, hint }: { children: React.ReactNode; hint?: string }) {
  return (
    <div style={{ marginBottom: 10 }}>
      <div style={{ fontSize: 14, fontWeight: 900 }}>{children}</div>
      {hint && <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted)', marginTop: 2 }}>{hint}</div>}
    </div>
  );
}

/** A ranked list with a thin bar under each row. */
function Ranked({ rows, empty, unit = 'marta' }: { rows: MonitorCountRow[]; empty: string; unit?: string }) {
  const max = Math.max(1, ...rows.map((r) => r.count));
  if (rows.length === 0) return <div className="mon-empty">{empty}</div>;
  return (
    <div className="mon-ranked">
      {rows.map((r, i) => (
        <div key={`${r.key}-${i}`} className="mon-ranked-row">
          <div className="mon-ranked-text">
            <span className="mon-ranked-label">{r.label}</span>
            <span className="mon-ranked-num">
              {fmt(r.count)} {unit}
              {r.users !== r.count && <span style={{ color: 'var(--color-muted)' }}> · {r.users} kishi</span>}
            </span>
          </div>
          <div className="mon-bar">
            <div style={{ width: `${(r.count / max) * 100}%` }} />
          </div>
        </div>
      ))}
    </div>
  );
}

function Daily({ data }: { data: MonitorOverviewDto['daily'] }) {
  const max = Math.max(1, ...data.map((d) => Math.max(d.active, d.newUsers)));
  return (
    <div className="mon-daily">
      {data.map((d) => (
        <div key={d.day} className="mon-daily-col" title={`${d.day}: ${d.active} faol, ${d.newUsers} yangi, ${d.sessions} ochish, ${d.searches} qidiruv`}>
          <div className="mon-daily-num">{d.active || ''}</div>
          <div className="mon-daily-bars">
            <div className="mon-daily-active" style={{ height: `${(d.active / max) * 100}%` }} />
            <div className="mon-daily-new" style={{ height: `${(d.newUsers / max) * 100}%` }} />
          </div>
          <div className="mon-daily-day">{d.day.slice(8)}.{d.day.slice(5, 7)}</div>
        </div>
      ))}
    </div>
  );
}

function Funnel({ f }: { f: MonitorOverviewDto['funnel'] }) {
  const steps = [
    ['Ilovani ochdi', f.opened],
    ['Qidirdi', f.searched],
    ["Mahsulot ko'rdi", f.viewed],
    ["Savatga qo'shdi", f.carted],
    ["Do'kon tanladi", f.picked],
  ] as const;
  const base = Math.max(1, f.opened);
  return (
    <div className="mon-ranked">
      {steps.map(([label, n]) => (
        <div key={label} className="mon-ranked-row">
          <div className="mon-ranked-text">
            <span className="mon-ranked-label">{label}</span>
            <span className="mon-ranked-num">
              {n} kishi <span style={{ color: 'var(--color-muted)' }}>· {Math.round((n / base) * 100)}%</span>
            </span>
          </div>
          <div className="mon-bar">
            <div style={{ width: `${(n / base) * 100}%` }} />
          </div>
        </div>
      ))}
    </div>
  );
}

const PERIODS = [
  [1, 'Bugun'],
  [7, '7 kun'],
  [30, '30 kun'],
] as const;

export function Overview() {
  const [days, setDays] = useState(7);
  const [data, setData] = useState<MonitorOverviewDto | null>(null);
  const [error, setError] = useState<string | null>(null);

  useEffect(() => {
    setError(null);
    api.getMonitorOverview(days).then(setData).catch((e: Error) => setError(e.message));
  }, [days]);

  if (error) return <div className="card" style={{ color: 'var(--color-danger)' }}>Yuklab bo'lmadi: {error}</div>;
  if (!data) return <div className="card">Yuklanmoqda…</div>;
  const t = data.totals;
  const mb = (b: number) => `${Math.round(b / 1024 / 1024)} MB`;

  return (
    <>
      <div className="mon-chips">
        {PERIODS.map(([d, label]) => (
          <button key={d} className={`mon-chip${days === d ? ' on' : ''}`} onClick={() => setDays(d)}>
            {label}
          </button>
        ))}
        <span style={{ fontSize: 12, fontWeight: 700, color: 'var(--color-muted)', marginLeft: 'auto' }}>
          {new Date(data.asOf).toLocaleTimeString('uz-UZ', { hour: '2-digit', minute: '2-digit', timeZone: 'Asia/Tashkent' })} holatiga
        </span>
      </div>

      <div className="stat-card-grid">
        <Stat label="Jami foydalanuvchi" value={fmt(t.users)} sub={`+${t.newUsers} yangi (${days === 1 ? 'bugun' : `${days} kunda`})`} />
        <Stat label="Bugun kirgan" value={fmt(t.active1d)} sub={`7 kunda: ${t.active7d}`} />
        <Stat label="Botni ishga tushirgan" value={fmt(t.botStarted)} sub={t.botBlocked ? `${t.botBlocked} tasi bloklagan` : 'Bloklagan yo\'q'} />
        <Stat label="Joylashuv ulashgan" value={fmt(t.withLocation)} sub={`Telefon ulashgan: ${t.withPhone}`} />
      </div>

      <div className="mon-grid-2">
        <div className="card">
          <Title hint="Yashil: kirganlar soni. Sariq: yangi qo'shilganlar.">Kunlik faollik</Title>
          <Daily data={data.daily} />
        </div>
        <div className="card">
          <Title hint="Shu davrda ilovani ochganlarning qanchasi keyingi qadamga o'tdi">Foydalanuvchi yo'li</Title>
          <Funnel f={data.funnel} />
        </div>
      </div>

      <div className="card">
        <Title hint="Ko'k: foydalanuvchilar (taxminan 100 m aniqlikda), yashil: do'konlar. Faqat joylashuvini ulashganlar.">Qayerdan kirishyapti</Title>
        <Suspense fallback={<div style={{ height: 320 }} />}>
          <UsersMap users={data.userPoints} stores={data.storePoints} />
        </Suspense>
      </div>

      <div className="card">
        <Title hint="Tizim foydalanuvchiga qaysi do'konni eng yaqin deb ko'rsatgani, va ular nimani tanlagani">Do'konlar</Title>
        {data.stores.length === 0 ? (
          <div className="mon-empty">Hali joylashuv ulashgan yoki do'kon tanlagan foydalanuvchi yo'q.</div>
        ) : (
          <div>
            <table>
              <thead>
                <tr>
                  <th>Do'kon</th>
                  <th>Eng yaqin chiqdi</th>
                  <th>Yaqin 3 talikda</th>
                  <th>Xarid uchun tanlandi</th>
                  <th>Kartasi ochildi</th>
                </tr>
              </thead>
              <tbody>
                {data.stores.map((s) => (
                  <tr key={s.id}>
                    <td>{s.name}</td>
                    <td>{s.nearestFirst}</td>
                    <td>{s.nearestTop3}</td>
                    <td>{s.selected}</td>
                    <td>{s.opened}</td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>

      <div className="mon-grid-2">
        <div className="card">
          <Title>Ko'p qidirilgan so'zlar</Title>
          <Ranked rows={data.searches} empty="Hali qidiruv yo'q." />
        </div>
        <div className="card">
          <Title hint="Bazada yo'q yoki topilmagan mahsulotlar: shularni qo'shish kerak">Natija chiqmagan qidiruvlar</Title>
          <Ranked rows={data.emptySearches} empty="Hamma qidiruvda natija chiqdi." />
        </div>
      </div>

      <div className="card">
        <Title hint="Qidiruvdan ochilgan mahsulotlar, eng ko'p qidirilgani tepada. Yonida: qaysi do'konlarda bor (arzonidan boshlab)">
          Qidirilayotgan mahsulotlar va do'konlari
        </Title>
        {data.searchedProducts.length === 0 ? (
          <div className="mon-empty">Hali qidiruvdan ochilgan mahsulot yo'q.</div>
        ) : (
          <>
            <div style={{ display: 'flex', flexWrap: 'wrap', gap: 6, marginBottom: 12 }}>
              {data.searchedByStore.map((s) => (
                <span key={s.id} className="mon-chip" title="Qidirilgan mahsulotlardan nechtasi shu do'konda bor">
                  {s.name}: {s.have}/{s.of}
                </span>
              ))}
            </div>
            <table>
              <thead>
                <tr>
                  <th>Mahsulot</th>
                  <th>Qidirildi</th>
                  <th>Qaysi do'konlarda bor</th>
                </tr>
              </thead>
              <tbody>
                {data.searchedProducts.map((p) => (
                  <tr key={p.id}>
                    <td>{p.label}</td>
                    <td>{fmt(p.searches)} marta</td>
                    <td style={{ fontSize: 12 }}>
                      {p.stores.length === 0
                        ? <span style={{ color: 'var(--color-muted)' }}>Hech qayerda yo'q</span>
                        : `${p.stores.length} ta: ${p.stores.map((s) => `${s.name} (${fmt(s.amount)})`).join(', ')}`}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </>
        )}
      </div>

      <div className="mon-grid-3">
        <div className="card">
          <Title>Ko'p ko'rilgan mahsulotlar</Title>
          <Ranked rows={data.openedProducts} empty="Hali yo'q." />
        </div>
        <div className="card">
          <Title>Savatga ko'p qo'shilgan</Title>
          <Ranked rows={data.cartProducts} empty="Hali yo'q." />
        </div>
        <div className="card">
          <Title hint="Sevimlilar o'rnida: narxini kuzatayotganlar">Arzonlashsa xabar kutilayotgan</Title>
          <Ranked rows={data.watchedProducts} empty="Hali hech kim yoqmagan." unit="kishi" />
        </div>
      </div>

      <div className="mon-grid-3">
        <div className="card">
          <Title>Qurilma</Title>
          <Ranked rows={data.platforms.map((r) => ({ ...r, label: platformName(r.key) }))} empty="—" unit="kishi" />
        </div>
        <div className="card">
          <Title>Telegram tili</Title>
          <Ranked rows={data.languages.map((r) => ({ ...r, label: r.key ? LANGUAGE[r.key] ?? r.key : "Noma'lum" }))} empty="—" unit="kishi" />
        </div>
        <div className="card">
          <Title hint="Botga qaysi havola orqali kelgani (t.me/bot?start=...)">Qayerdan kelgan</Title>
          <Ranked rows={data.sources.map((r) => ({ ...r, label: r.key ?? "To'g'ridan-to'g'ri" }))} empty="—" unit="kishi" />
        </div>
      </div>

      <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted)' }}>
        Kuzatuv yozuvlari: {fmt(data.storage.events)} ta, {mb(data.storage.bytes)}. Baza: {mb(data.storage.dbBytes)} / 1 GB (bepul chegara).{' '}
        <Link to="/users/list">Foydalanuvchilar ro'yxati</Link>
      </div>
    </>
  );
}
