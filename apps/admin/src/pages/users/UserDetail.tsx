import { useEffect, useState } from 'react';
import { Link, useParams } from 'react-router-dom';
import type { MonitorUserDetailDto } from '@arzonbor/shared';
import { api } from '../../api.js';
import { ago, clock, dayLabel, EVENT_LABEL, LANGUAGE, mapsLink, MESSAGE_KIND, platformName, TAB_LABEL } from './format.js';
import { MessageBox } from './MessageBox.js';

type Ev = MonitorUserDetailDto['events'][number];

function eventText(e: Ev): string {
  const label = EVENT_LABEL[e.type] ?? e.type;
  switch (e.type) {
    case 'search':
      return `${label}: "${e.text ?? ''}"${e.num != null ? ` · ${e.num} ta natija` : ''}`;
    case 'screen':
      return `${label}: ${TAB_LABEL[e.text ?? ''] ?? e.text ?? ''}`;
    case 'category':
      return `${label}: ${e.text ?? ''}`;
    case 'location':
      return `${label}${e.store ? ` · eng yaqin: ${e.store}` : ''}${e.num != null ? ` (${e.num < 1000 ? `${e.num} m` : `${(e.num / 1000).toFixed(1)} km`})` : ''}`;
    case 'share':
      return `${label}: ${e.product ?? (e.text === 'cart' ? "xaridlar ro'yxati" : '')}`;
    default:
      return [label, e.product, e.store].filter(Boolean).join(': ');
  }
}

function Row({ k, v }: { k: string; v: React.ReactNode }) {
  return (
    <div style={{ display: 'flex', gap: 10, fontSize: 13, padding: '5px 0' }}>
      <div style={{ width: 150, flex: 'none', color: 'var(--color-muted)', fontWeight: 700 }}>{k}</div>
      <div style={{ fontWeight: 700, minWidth: 0 }}>{v}</div>
    </div>
  );
}

export function UserDetail() {
  const { id = '' } = useParams();
  const [u, setU] = useState<MonitorUserDetailDto | null>(null);
  const [error, setError] = useState<string | null>(null);
  const load = () => api.getMonitorUser(id).then(setU).catch((e: Error) => setError(e.message));
  useEffect(() => {
    void load();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [id]);

  if (error) return <div className="card" style={{ color: 'var(--color-danger)' }}>{error}</div>;
  if (!u) return <div className="card">Yuklanmoqda…</div>;

  // Timeline grouped by day (Tashkent).
  const days: { day: string; items: Ev[] }[] = [];
  for (const e of u.events) {
    const d = dayLabel(e.at);
    if (days[days.length - 1]?.day !== d) days.push({ day: d, items: [] });
    days[days.length - 1].items.push(e);
  }
  const counts = (type: string) => u.events.filter((e) => e.type === type).length;

  return (
    <>
      <div>
        <Link to="/users/list" className="btn-link">
          ← Ro'yxatga qaytish
        </Link>
      </div>
      <div className="mon-grid-2">
        <div className="card">
          <div style={{ fontSize: 20, fontWeight: 900 }}>{u.name}</div>
          <div style={{ fontSize: 13, fontWeight: 700, color: 'var(--color-muted)', marginBottom: 10 }}>
            {u.username ? <a href={`https://t.me/${u.username}`} target="_blank" rel="noreferrer">@{u.username}</a> : "username yo'q"}
          </div>
          <Row k="Telefon" v={u.phone ?? 'ulashmagan'} />
          <Row k="Qurilma" v={platformName(u.platform)} />
          <Row k="Telegram tili" v={u.language ? LANGUAGE[u.language] ?? u.language : "noma'lum"} />
          <Row k="Qayerdan kelgan" v={u.source ?? "to'g'ridan-to'g'ri"} />
          <Row k="Birinchi kirgan" v={new Date(u.createdAt).toLocaleDateString('uz-UZ')} />
          <Row k="Oxirgi kirgan" v={ago(u.lastSeenAt)} />
          <Row k="Kirishlar soni" v={u.sessions} />
          <Row
            k="Bot"
            v={u.botBlockedAt ? `Bloklagan (${ago(u.botBlockedAt)})` : u.botStartedAt ? `Ishga tushirgan (${ago(u.botStartedAt)})` : 'Ishga tushirmagan'}
          />
          <Row
            k="Joylashuv"
            v={
              u.location ? (
                <a href={mapsLink(u.location.lat, u.location.lng)} target="_blank" rel="noreferrer">
                  Xaritada ochish ({ago(u.location.at)})
                </a>
              ) : (
                'ulashmagan'
              )
            }
          />
          {u.nearestStores.length > 0 && <Row k="Eng yaqin do'konlar" v={u.nearestStores.map((s, i) => `${i + 1}. ${s.name}`).join(', ')} />}
        </div>
        <div className="card">
          <div style={{ fontSize: 14, fontWeight: 900, marginBottom: 10 }}>Qisqacha</div>
          <div className="mon-mini-stats">
            <div><b>{counts('search')}</b>qidiruv</div>
            <div><b>{counts('product_open')}</b>mahsulot ko'rdi</div>
            <div><b>{counts('cart_add')}</b>savatga qo'shdi</div>
            <div><b>{counts('store_select')}</b>do'kon tanladi</div>
          </div>
          <div style={{ fontSize: 13, fontWeight: 900, margin: '14px 0 6px' }}>Arzonlashsa xabar kutayotgani ({u.watches.length})</div>
          {u.watches.length === 0 ? <div className="mon-empty">Yo'q</div> : u.watches.map((w) => <div key={w.productId} style={{ fontSize: 13, fontWeight: 700, padding: '3px 0' }}>{w.name}</div>)}
          <div style={{ fontSize: 13, fontWeight: 900, margin: '14px 0 6px' }}>Savatida ({u.cart.length})</div>
          {u.cart.length === 0 ? <div className="mon-empty">Bo'sh</div> : u.cart.map((c) => <div key={c.productId} style={{ fontSize: 13, fontWeight: 700, padding: '3px 0' }}>{c.name} × {c.quantity}</div>)}
        </div>
      </div>

      <div className="card">
        <div style={{ fontSize: 14, fontWeight: 900, marginBottom: 10 }}>Botdan xabar yozish</div>
        {u.botBlockedAt || !u.telegramId ? (
          <div className="mon-empty">Bu foydalanuvchi botni bloklagan yoki ishga tushirmagan, xabar bormaydi.</div>
        ) : (
          <MessageBox
            sendLabel="Shu odamga yuborish"
            onSend={async (v) => {
              await api.sendDirect({ userId: u.id, ...v });
              await load();
            }}
          />
        )}
      </div>

      <div className="mon-grid-2">
        <div className="card">
          <div style={{ fontSize: 14, fontWeight: 900, marginBottom: 10 }}>Nima qildi (oxirgi {u.events.length} ta)</div>
          {days.length === 0 && <div className="mon-empty">Hali harakat yozilmagan.</div>}
          {days.map((d) => (
            <div key={d.day} style={{ marginBottom: 12 }}>
              <div style={{ fontSize: 12, fontWeight: 900, color: 'var(--color-muted)', margin: '6px 0' }}>{d.day}</div>
              {d.items.map((e) => (
                <div key={e.id} className="mon-event">
                  <span className="mon-event-time">{clock(e.at)}</span>
                  <span>{eventText(e)}</span>
                </div>
              ))}
            </div>
          ))}
        </div>
        <div className="card">
          <div style={{ fontSize: 14, fontWeight: 900, marginBottom: 10 }}>Bot xabarlari</div>
          {u.messages.length === 0 && <div className="mon-empty">Xabar yo'q.</div>}
          {u.messages.map((m) => (
            <div key={m.id} className={`mon-msg ${m.direction === 'in' ? 'in' : 'out'}`}>
              <div className="mon-msg-meta">
                {MESSAGE_KIND[m.kind] ?? m.kind} · {dayLabel(m.at)} {clock(m.at)}
                {!m.ok && <span style={{ color: 'var(--color-danger)' }}> · bormadi</span>}
              </div>
              <div style={{ whiteSpace: 'pre-wrap' }}>{m.text}</div>
            </div>
          ))}
        </div>
      </div>
    </>
  );
}
