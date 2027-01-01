import { useEffect, useState } from 'react';
import { useNavigate } from 'react-router-dom';
import type { MonitorUserRow } from '@arzonbor/shared';
import { api } from '../../api.js';
import { ago, platformName } from './format.js';

const FILTERS = [
  ['', 'Hammasi'],
  ['location', 'Joylashuv bor'],
  ['phone', 'Telefon bor'],
  ['watches', 'Narx kuzatayotgan'],
  ['nobot', 'Botni ochmagan'],
  ['blocked', 'Botni bloklagan'],
] as const;

const SORTS = [
  ['', "So'nggi kirgan"],
  ['new', 'Yangi qo\'shilgan'],
  ['sessions', "Ko'p kirgan"],
] as const;

export function UserList() {
  const navigate = useNavigate();
  const [q, setQ] = useState('');
  const [filter, setFilter] = useState('');
  const [sort, setSort] = useState('');
  const [data, setData] = useState<{ total: number; users: MonitorUserRow[] } | null>(null);
  const [skip, setSkip] = useState(0);

  useEffect(() => {
    const timer = setTimeout(() => {
      api
        .getMonitorUsers({ q, filter, sort, skip })
        .then(setData)
        .catch(() => setData({ total: 0, users: [] }));
    }, q ? 300 : 0);
    return () => clearTimeout(timer);
  }, [q, filter, sort, skip]);

  return (
    <div className="card">
      <div style={{ display: 'flex', gap: 10, flexWrap: 'wrap', marginBottom: 10 }}>
        <input
          className="input"
          style={{ flex: '1 1 220px', width: 'auto' }}
          placeholder="Ism, @username yoki telefon"
          value={q}
          onChange={(e) => {
            setSkip(0);
            setQ(e.target.value);
          }}
        />
        <select className="input" style={{ flex: '0 0 auto', width: 'auto' }} value={sort} onChange={(e) => setSort(e.target.value)}>
          {SORTS.map(([v, l]) => (
            <option key={v} value={v}>
              {l}
            </option>
          ))}
        </select>
      </div>
      <div className="mon-chips" style={{ marginBottom: 12 }}>
        {FILTERS.map(([v, l]) => (
          <button
            key={v}
            className={`mon-chip${filter === v ? ' on' : ''}`}
            onClick={() => {
              setSkip(0);
              setFilter(v);
            }}
          >
            {l}
          </button>
        ))}
      </div>
      {!data ? (
        <div>Yuklanmoqda…</div>
      ) : data.users.length === 0 ? (
        <div className="mon-empty">Hech kim topilmadi.</div>
      ) : (
        <>
          <div style={{ fontSize: 12, fontWeight: 700, color: 'var(--color-muted)', marginBottom: 4 }}>{data.total} kishi</div>
          <div>
            <table>
              <thead>
                <tr>
                  <th>Foydalanuvchi</th>
                  <th>Oxirgi kirish</th>
                  <th>Kirish</th>
                  <th>Qidiruv</th>
                  <th>Savat</th>
                  <th>Kuzatuv</th>
                  <th>Eng yaqin do'kon</th>
                  <th>Bot</th>
                </tr>
              </thead>
              <tbody>
                {data.users.map((u) => (
                  <tr key={u.id} className="mon-row" onClick={() => navigate(`/users/${u.id}`)}>
                    <td>
                      <div>{u.name}</div>
                      <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted)' }}>
                        {[u.username && `@${u.username}`, u.phone, platformName(u.platform)].filter(Boolean).join(' · ')}
                      </div>
                    </td>
                    <td style={{ whiteSpace: 'nowrap' }}>{ago(u.lastSeenAt)}</td>
                    <td>{u.sessions}</td>
                    <td>{u.searches}</td>
                    <td>{u.cart}</td>
                    <td>{u.watches}</td>
                    <td>{u.nearestStore ?? (u.hasLocation ? '—' : <span style={{ color: 'var(--color-muted)' }}>joylashuv yo'q</span>)}</td>
                    <td>
                      {u.botBlocked ? (
                        <span className="status-pill mon-pill-red">Bloklagan</span>
                      ) : u.botStarted ? (
                        <span className="status-pill active">Faol</span>
                      ) : (
                        <span className="status-pill pending">Ochmagan</span>
                      )}
                    </td>
                  </tr>
                ))}
              </tbody>
            </table>
          </div>
          {data.total > 50 && (
            <div style={{ display: 'flex', gap: 10, marginTop: 12 }}>
              <button className="btn btn-outline" disabled={skip === 0} onClick={() => setSkip(Math.max(0, skip - 50))}>
                Oldingi
              </button>
              <button className="btn btn-outline" disabled={skip + 50 >= data.total} onClick={() => setSkip(skip + 50)}>
                Keyingi
              </button>
            </div>
          )}
        </>
      )}
    </div>
  );
}
