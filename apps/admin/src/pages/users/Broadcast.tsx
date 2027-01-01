import { useEffect, useState } from 'react';
import type { BroadcastDto } from '@arzonbor/shared';
import { api } from '../../api.js';
import { MessageBox } from './MessageBox.js';
import { clock, dayLabel } from './format.js';

const AUDIENCES = [
  ['all', 'Hammaga'],
  ['active7d', "Oxirgi 7 kunda kirganlarga"],
  ['inactive7d', '7 kundan beri kirmaganlarga'],
  ['bot', 'Botni ishga tushirganlarga'],
] as const;

export function Broadcast() {
  const [audience, setAudience] = useState('all');
  const [count, setCount] = useState<number | null>(null);
  const [history, setHistory] = useState<BroadcastDto[]>([]);
  const [progress, setProgress] = useState<BroadcastDto | null>(null);

  const loadHistory = () => api.getBroadcasts().then(setHistory).catch(() => {});
  useEffect(() => {
    void loadHistory();
  }, []);
  useEffect(() => {
    setCount(null);
    api.countAudience(audience).then((r) => setCount(r.count)).catch(() => setCount(null));
  }, [audience]);

  /** Sends part after part until everyone got it (the page must stay open). */
  const run = async (b: BroadcastDto) => {
    let cur = b;
    setProgress(cur);
    while (!cur.done && !cur.finishedAt) {
      cur = await api.sendBroadcastPart(cur.id);
      setProgress(cur);
    }
    await loadHistory();
  };

  return (
    <>
      <div className="card">
        <div style={{ fontSize: 14, fontWeight: 900, marginBottom: 4 }}>Foydalanuvchilarga xabar yuborish</div>
        <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted)', marginBottom: 12 }}>
          Botni bloklaganlarga yuborilmaydi. Bir odamga bir xabar bir marta boradi. Yuborish tugamaguncha sahifani yopmang.
        </div>
        <div className="mon-chips" style={{ marginBottom: 12 }}>
          {AUDIENCES.map(([v, l]) => (
            <button key={v} className={`mon-chip${audience === v ? ' on' : ''}`} onClick={() => setAudience(v)}>
              {l}
            </button>
          ))}
        </div>
        <MessageBox
          sendLabel={count != null ? `${count} kishiga yuborish` : 'Yuborish'}
          disabled={!count || Boolean(progress && !progress.finishedAt && !progress.done)}
          note="Avval o'zingizga sinab ko'rmoqchi bo'lsangiz: Foydalanuvchilar ro'yxatidan o'zingizni topib, o'sha yerdan yozing."
          onSend={async (v) => {
            if (!window.confirm(`Xabar ${count} kishiga yuboriladi. Yuborilgan xabarni qaytarib bo'lmaydi. Yuborilsinmi?`)) {
              throw new Error('Bekor qilindi');
            }
            const b = await api.createBroadcast({ ...v, audience });
            await run(b);
          }}
        />
        {progress && (
          <div style={{ marginTop: 12 }}>
            <div className="mon-bar" style={{ height: 8 }}>
              <div style={{ width: `${progress.total ? ((progress.sent + progress.failed + progress.blocked) / progress.total) * 100 : 100}%` }} />
            </div>
            <div style={{ fontSize: 12, fontWeight: 700, marginTop: 6 }}>
              {progress.sent} yetib bordi · {progress.blocked} bloklagan · {progress.failed} xato · {progress.total} dan
              {progress.finishedAt || progress.done ? ' · tugadi' : ' · yuborilmoqda…'}
            </div>
          </div>
        )}
      </div>

      <div className="card">
        <div style={{ fontSize: 14, fontWeight: 900, marginBottom: 10 }}>Oldingi xabarlar</div>
        {history.length === 0 ? (
          <div className="mon-empty">Hali hech narsa yuborilmagan.</div>
        ) : (
          <div>
            <table>
              <thead>
                <tr>
                  <th>Sana</th>
                  <th>Matn</th>
                  <th>Kimga</th>
                  <th>Bordi</th>
                  <th>Bloklagan</th>
                  <th>Xato</th>
                  <th></th>
                </tr>
              </thead>
              <tbody>
                {history.map((b) => (
                  <tr key={b.id}>
                    <td style={{ whiteSpace: 'nowrap' }}>{dayLabel(b.createdAt)} {clock(b.createdAt)}</td>
                    <td style={{ maxWidth: 320, whiteSpace: 'nowrap', overflow: 'hidden', textOverflow: 'ellipsis' }}>{b.text}</td>
                    <td>{AUDIENCES.find(([v]) => v === b.audience)?.[1] ?? b.audience}</td>
                    <td>{b.sent}</td>
                    <td>{b.blocked}</td>
                    <td>{b.failed}</td>
                    <td>
                      {!b.finishedAt && (
                        <button className="btn-link" onClick={() => void run(b)}>
                          Davom ettirish
                        </button>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
        )}
      </div>
    </>
  );
}
