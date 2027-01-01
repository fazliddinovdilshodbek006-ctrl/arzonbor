import { useEffect, useState } from 'react';
import { Link } from 'react-router-dom';
import type { InboxMessageDto } from '@arzonbor/shared';
import { api } from '../../api.js';
import { clock, dayLabel } from './format.js';

/** What users wrote to the bot chat (the bot doesn't answer these yet). */
export function Inbox() {
  const [rows, setRows] = useState<InboxMessageDto[] | null>(null);
  useEffect(() => {
    api.getInbox().then(setRows).catch(() => setRows([]));
  }, []);
  return (
    <div className="card">
      <div style={{ fontSize: 14, fontWeight: 900, marginBottom: 4 }}>Botga yozilgan xabarlar</div>
      <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted)', marginBottom: 12 }}>
        Bot bularga hozircha javob bermaydi. Javob yozish uchun ismni bosing.
      </div>
      {!rows ? (
        <div>Yuklanmoqda…</div>
      ) : rows.length === 0 ? (
        <div className="mon-empty">Hali hech kim yozmagan.</div>
      ) : (
        rows.map((m) => (
          <div key={m.id} className="mon-msg in">
            <div className="mon-msg-meta">
              {m.userId ? <Link to={`/users/${m.userId}`}>{m.name}</Link> : m.name} · {dayLabel(m.at)} {clock(m.at)}
            </div>
            <div style={{ whiteSpace: 'pre-wrap' }}>{m.text}</div>
          </div>
        ))
      )}
    </div>
  );
}
