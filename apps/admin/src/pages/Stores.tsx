import { useEffect, useState } from 'react';
import { api, type AdminStoreDto } from '../api.js';

interface RegionOption {
  id: string;
  name: string;
  children: { id: string; name: string }[];
}

function PhoneCell({ store, onSaved }: { store: AdminStoreDto; onSaved: (store: AdminStoreDto) => void }) {
  const [editing, setEditing] = useState(false);
  const [phone, setPhone] = useState(store.phone ?? '');
  const [saving, setSaving] = useState(false);

  if (!editing) {
    return (
      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        {store.phone ? <span>{store.phone}</span> : <span style={{ color: 'var(--color-muted)' }}>Kiritilmagan</span>}
        <button className="btn-link" onClick={() => setEditing(true)}>
          Tahrirlash
        </button>
      </div>
    );
  }

  const handleSave = async () => {
    setSaving(true);
    try {
      const updated = await api.updateStore(store.id, { phone: phone.trim() === '' ? null : phone.trim() });
      onSaved(updated);
      setEditing(false);
    } finally {
      setSaving(false);
    }
  };

  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
      <input className="input" style={{ width: 150 }} placeholder="+998 90 123 45 67" value={phone} onChange={(e) => setPhone(e.target.value)} />
      <button className="btn btn-primary" style={{ width: 'auto', height: 32, padding: '0 12px', fontSize: 13 }} disabled={saving} onClick={handleSave}>
        Saqlash
      </button>
    </div>
  );
}

function HoursCell({ store, onSaved }: { store: AdminStoreDto; onSaved: (store: AdminStoreDto) => void }) {
  const [editing, setEditing] = useState(false);
  const [start, setStart] = useState(store.workingHoursStart);
  const [end, setEnd] = useState(store.workingHoursEnd);
  const [saving, setSaving] = useState(false);

  if (!editing) {
    return (
      <div style={{ display: 'flex', alignItems: 'center', gap: 8, whiteSpace: 'nowrap' }}>
        <span>{store.workingHoursStart}–{store.workingHoursEnd}</span>
        <button className="btn-link" onClick={() => setEditing(true)}>
          Tahrirlash
        </button>
      </div>
    );
  }

  const valid = /^\d{2}:\d{2}$/.test(start) && /^\d{2}:\d{2}$/.test(end);
  const handleSave = async () => {
    if (!valid) return;
    setSaving(true);
    try {
      const updated = await api.updateStore(store.id, { workingHoursStart: start, workingHoursEnd: end });
      onSaved(updated);
      setEditing(false);
    } finally {
      setSaving(false);
    }
  };

  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
      <input className="input" type="time" style={{ width: 110 }} value={start} onChange={(e) => setStart(e.target.value)} />
      <span>–</span>
      <input className="input" type="time" style={{ width: 110 }} value={end} onChange={(e) => setEnd(e.target.value)} />
      <button className="btn btn-primary" style={{ width: 'auto', height: 32, padding: '0 12px', fontSize: 13 }} disabled={saving || !valid} onClick={handleSave}>
        Saqlash
      </button>
    </div>
  );
}

function LocationCell({ store, onSaved }: { store: AdminStoreDto; onSaved: (store: AdminStoreDto) => void }) {
  const [editing, setEditing] = useState(false);
  const [lat, setLat] = useState(store.lat?.toString() ?? '');
  const [lng, setLng] = useState(store.lng?.toString() ?? '');
  const [saving, setSaving] = useState(false);

  if (!editing) {
    return (
      <div style={{ display: 'flex', alignItems: 'center', gap: 8 }}>
        {store.lat != null && store.lng != null ? (
          <a
            href={`https://2gis.uz/geo/${store.lng},${store.lat}`}
            target="_blank"
            rel="noreferrer"
            style={{ color: 'var(--color-primary)', fontWeight: 700 }}
          >
            2GIS'da ko'rish
          </a>
        ) : (
          <span style={{ color: 'var(--color-muted)' }}>Belgilanmagan</span>
        )}
        <button className="btn-link" onClick={() => setEditing(true)}>
          Tahrirlash
        </button>
      </div>
    );
  }

  const handleSave = async () => {
    setSaving(true);
    try {
      const parsedLat = lat.trim() === '' ? null : Number(lat);
      const parsedLng = lng.trim() === '' ? null : Number(lng);
      const updated = await api.updateStore(store.id, { lat: parsedLat, lng: parsedLng });
      onSaved(updated);
      setEditing(false);
    } finally {
      setSaving(false);
    }
  };

  return (
    <div style={{ display: 'flex', alignItems: 'center', gap: 6 }}>
      <input className="input" style={{ width: 90 }} placeholder="lat" value={lat} onChange={(e) => setLat(e.target.value)} />
      <input className="input" style={{ width: 90 }} placeholder="lng" value={lng} onChange={(e) => setLng(e.target.value)} />
      <button className="btn btn-primary" style={{ width: 'auto', height: 32, padding: '0 12px', fontSize: 13 }} disabled={saving} onClick={handleSave}>
        Saqlash
      </button>
    </div>
  );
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
    phone: '',
    lat: '',
    lng: '',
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
    await api.addStore({
      ...form,
      lat: form.lat.trim() === '' ? null : Number(form.lat),
      lng: form.lng.trim() === '' ? null : Number(form.lng),
    });
    setShowForm(false);
    setForm((f) => ({ ...f, name: '', brand: '', address: '', phone: '', lat: '', lng: '' }));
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
        <form className="card stack-sm" onSubmit={handleAdd} style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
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
          <input className="input" placeholder="Telefon raqami, ixtiyoriy" value={form.phone} onChange={(e) => setForm({ ...form, phone: e.target.value })} style={{ gridColumn: '1 / -1' }} />
          <input className="input" placeholder="Lokatsiya — kenglik (lat), ixtiyoriy" value={form.lat} onChange={(e) => setForm({ ...form, lat: e.target.value })} />
          <input className="input" placeholder="Lokatsiya — uzunlik (lng), ixtiyoriy" value={form.lng} onChange={(e) => setForm({ ...form, lng: e.target.value })} />
          <div style={{ gridColumn: '1 / -1', fontSize: 12, color: 'var(--color-muted)', marginTop: -4 }}>
            Koordinatalarni 2GIS yoki Google Maps'da do'kon nuqtasini bosib, "Ulashish" orqali olishingiz mumkin. Bo'sh qoldirsangiz keyinroq ro'yxatdan tahrirlab qo'shsa bo'ladi.
          </div>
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
              <th>Telefon</th>
              <th>Lokatsiya</th>
              <th>Holati</th>
            </tr>
          </thead>
          <tbody>
            {stores.map((s) => (
              <tr key={s.id}>
                <td>{s.name}</td>
                <td>{s.brand}</td>
                <td>{s.address}</td>
                <td>
                  <HoursCell
                    store={s}
                    onSaved={(updated) => setStores((prev) => prev.map((p) => (p.id === updated.id ? { ...p, ...updated } : p)))}
                  />
                </td>
                <td>
                  <PhoneCell
                    store={s}
                    onSaved={(updated) => setStores((prev) => prev.map((p) => (p.id === updated.id ? { ...p, ...updated } : p)))}
                  />
                </td>
                <td>
                  <LocationCell
                    store={s}
                    onSaved={(updated) => setStores((prev) => prev.map((p) => (p.id === updated.id ? { ...p, ...updated } : p)))}
                  />
                </td>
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
