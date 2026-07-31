import { useEffect, useState } from 'react';
import { api, type AdminStoreDto } from '../api.js';

interface RegionOption {
  id: string;
  name: string;
  children: { id: string; name: string }[];
}

export function Stores() {
  const [stores, setStores] = useState<AdminStoreDto[]>([]);
  const [regions, setRegions] = useState<RegionOption[]>([]);
  const [showForm, setShowForm] = useState(false);
  const [form, setForm] = useState({
    name: '',
    brand: '',
    address: '',
    regionId: '',
    workingHoursStart: '09:00',
    workingHoursEnd: '21:00',
  });

  const load = () => {
    api.getStores().then(setStores).catch(() => setStores([]));
  };

  useEffect(() => {
    load();
    api.getRegions().then((r) => {
      setRegions(r);
      const firstDistrict = r[0]?.children[0];
      if (firstDistrict) setForm((f) => ({ ...f, regionId: firstDistrict.id }));
    });
  }, []);

  const handleAdd = async (e: React.FormEvent) => {
    e.preventDefault();
    await api.addStore(form);
    setShowForm(false);
    setForm((f) => ({ ...f, name: '', brand: '', address: '' }));
    load();
  };

  return (
    <div className="main-content">
      <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
        <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>
          Do'konlar <span style={{ color: 'var(--color-muted)', fontWeight: 700, fontSize: 14 }}>· {stores.length} ta</span>
        </h1>
        <button className="btn btn-primary" onClick={() => setShowForm((v) => !v)}>
          + Do'kon qo'shish
        </button>
      </div>

      {showForm && (
        <form className="card" onSubmit={handleAdd} style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
          <input className="input" placeholder="Nomi" required value={form.name} onChange={(e) => setForm({ ...form, name: e.target.value })} />
          <input className="input" placeholder="Brend" required value={form.brand} onChange={(e) => setForm({ ...form, brand: e.target.value })} />
          <input className="input" placeholder="Manzil" required value={form.address} onChange={(e) => setForm({ ...form, address: e.target.value })} style={{ gridColumn: '1 / -1' }} />
          <select className="input" value={form.regionId} onChange={(e) => setForm({ ...form, regionId: e.target.value })} style={{ gridColumn: '1 / -1' }}>
            {regions.map((r) => (
              <optgroup key={r.id} label={r.name}>
                {r.children.map((c) => (
                  <option key={c.id} value={c.id}>
                    {c.name}
                  </option>
                ))}
              </optgroup>
            ))}
          </select>
          <input className="input" type="time" value={form.workingHoursStart} onChange={(e) => setForm({ ...form, workingHoursStart: e.target.value })} />
          <input className="input" type="time" value={form.workingHoursEnd} onChange={(e) => setForm({ ...form, workingHoursEnd: e.target.value })} />
          <button className="btn btn-primary" type="submit" style={{ gridColumn: '1 / -1' }}>
            Saqlash
          </button>
        </form>
      )}

      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
        <table>
          <thead>
            <tr>
              <th>Nomi</th>
              <th>Brend</th>
              <th>Manzil</th>
              <th>Ish vaqti</th>
              <th>Holati</th>
            </tr>
          </thead>
          <tbody>
            {stores.map((s) => (
              <tr key={s.id}>
                <td>{s.name}</td>
                <td>{s.brand}</td>
                <td>{s.address}</td>
                <td>{s.workingHoursStart}–{s.workingHoursEnd}</td>
                <td>
                  <span className={`status-pill ${s.status === 'ACTIVE' ? 'active' : 'pending'}`}>
                    {s.status === 'ACTIVE' ? 'Faol' : 'Tekshirilmoqda'}
                  </span>
                </td>
              </tr>
            ))}
          </tbody>
        </table>
      </div>
    </div>
  );
}
