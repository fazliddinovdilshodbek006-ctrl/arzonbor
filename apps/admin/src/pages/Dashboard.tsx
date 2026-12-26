import { useEffect, useState } from 'react';
import type { DashboardStatsDto } from '@arzonbor/shared';
import { api } from '../api.js';

function StatCard({ label, value, delta }: { label: string; value: string; delta?: string }) {
  return (
    <div className="card">
      <div style={{ fontSize: 12, fontWeight: 700, color: 'var(--color-muted)' }}>{label}</div>
      <div style={{ fontSize: 26, fontWeight: 900, marginTop: 4 }}>{value}</div>
      {delta && <div style={{ fontSize: 12, fontWeight: 800, color: 'var(--color-primary)', marginTop: 2 }}>{delta}</div>}
    </div>
  );
}

export function Dashboard() {
  const [stats, setStats] = useState<DashboardStatsDto | null>(null);

  useEffect(() => {
    api.getDashboard().then(setStats).catch(() => setStats(null));
  }, []);

  if (!stats) return <div className="main-content">Yuklanmoqda…</div>;

  const maxWeekly = Math.max(1, ...stats.weeklyPriceUpdates);
  const asOfTime = new Date(stats.asOf).toLocaleTimeString('uz-UZ', { hour: '2-digit', minute: '2-digit' });

  return (
    <div className="main-content">
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>Umumiy ko'rsatkichlar</h1>
        <div style={{ width: 40, height: 40, background: 'var(--color-primary)', color: '#fff', borderRadius: 12, display: 'flex', alignItems: 'center', justifyContent: 'center', fontWeight: 900 }}>
          A
        </div>
      </div>

      <div className="stat-card-grid">
        <StatCard label="Jami do'konlar" value={String(stats.totalStores)} delta={`+${stats.storesDeltaThisMonth} shu oy`} />
        <StatCard label="Mahsulotlar" value={stats.totalProducts.toLocaleString('uz-UZ')} delta={`+${stats.productsDeltaThisMonth} shu oy`} />
        <StatCard label="Bugungi narx yangilanishi" value={String(stats.todayPriceUpdates)} delta={`${asOfTime} holatiga`} />
        <StatCard label="Faol foydalanuvchilar" value={stats.activeUsers.toLocaleString('uz-UZ')} />
      </div>

      <div className="stack-sm" style={{ display: 'grid', gridTemplateColumns: '1.4fr 1fr', gap: 14 }}>
        <div className="card">
          <div style={{ fontSize: 13, fontWeight: 800, color: 'var(--color-muted)', marginBottom: 10 }}>
            Haftalik narx yangilanishlari
          </div>
          <div style={{ display: 'flex', gap: 10, alignItems: 'flex-end', height: 110 }}>
            {stats.weeklyPriceUpdates.map((v, i) => (
              <div
                key={i}
                style={{
                  flex: 1,
                  height: `${Math.max(6, (v / maxWeekly) * 100)}%`,
                  background: i === stats.weeklyPriceUpdates.length - 1 ? 'var(--color-primary)' : '#D3F0E1',
                  borderRadius: 8,
                }}
              />
            ))}
          </div>
        </div>
        <div className="card">
          <div style={{ fontSize: 13, fontWeight: 800, color: 'var(--color-muted)', marginBottom: 10 }}>So'nggi faoliyat</div>
          <div style={{ display: 'flex', flexDirection: 'column', gap: 10, fontSize: 13, fontWeight: 700 }}>
            {stats.recentActivity.length === 0 && <div style={{ color: 'var(--color-muted)' }}>Faoliyat yo'q</div>}
            {stats.recentActivity.map((a, i) => (
              <div key={i}>
                {a.text} <span style={{ color: 'var(--color-muted)', fontWeight: 600 }}>· {a.minutesAgo} daq</span>
              </div>
            ))}
          </div>
        </div>
      </div>
    </div>
  );
}
