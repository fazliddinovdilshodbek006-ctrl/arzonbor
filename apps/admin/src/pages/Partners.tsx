import { useEffect, useState } from 'react';
import { api, type AdminStoreDto, type PartnerAccountDto } from '../api.js';

/**
 * Hamkorlar: one login per store owner. The password is typed here and goes
 * straight to the server (stored as a hash); it is never shown again.
 */

const PANEL_URL = 'https://arzonbor-admin.vercel.app/hamkor';

function StorePicker({ stores, value, onChange }: { stores: AdminStoreDto[]; value: string[]; onChange: (v: string[]) => void }) {
  return (
    <div style={{ display: 'flex', flexWrap: 'wrap', gap: '6px 14px' }}>
      {stores.map((s) => (
        <label key={s.id} style={{ display: 'flex', gap: 6, alignItems: 'center', fontSize: 14 }}>
          <input type="checkbox" checked={value.includes(s.id)} onChange={(e) => onChange(e.target.checked ? [...value, s.id] : value.filter((x) => x !== s.id))} />
          {s.name}
        </label>
      ))}
    </div>
  );
}

function PartnerRow({ p, stores, onSaved }: { p: PartnerAccountDto; stores: AdminStoreDto[]; onSaved: (p: PartnerAccountDto) => void }) {
  const [open, setOpen] = useState(false);
  const [name, setName] = useState(p.name);
  const [ids, setIds] = useState(p.storeIds);
  const [password, setPassword] = useState('');
  const [msg, setMsg] = useState('');
  const [busy, setBusy] = useState(false);

  const save = async () => {
    setBusy(true);
    setMsg('');
    try {
      onSaved(await api.updatePartner(p.id, { name, storeIds: ids, ...(password ? { password } : {}) }));
      setPassword('');
      setOpen(false);
    } catch (e) {
      setMsg(e instanceof Error ? e.message : 'Xato');
    } finally {
      setBusy(false);
    }
  };

  return (
    <>
      <tr>
        <td><b>{p.login}</b></td>
        <td>{p.name}</td>
        <td>{p.storeIds.map((id) => stores.find((s) => s.id === id)?.name ?? id).join(', ')}</td>
        <td><button className="btn-link" onClick={() => setOpen((v) => !v)}>{open ? 'Yopish' : 'Tahrirlash'}</button></td>
      </tr>
      {open && (
        <tr>
          <td colSpan={4}>
            <div style={{ display: 'grid', gap: 10, padding: '6px 0 10px', maxWidth: 560 }}>
              <input className="input" value={name} onChange={(e) => setName(e.target.value)} placeholder="Ism" />
              <StorePicker stores={stores} value={ids} onChange={setIds} />
              <input className="input" type="password" autoComplete="new-password" value={password} onChange={(e) => setPassword(e.target.value)} placeholder="Yangi parol (o'zgartirmasangiz, bo'sh qoldiring)" />
              {msg && <div style={{ color: 'var(--color-danger)', fontSize: 13, fontWeight: 700 }}>{msg}</div>}
              <div><button className="btn btn-primary" style={{ width: 'auto', padding: '0 18px' }} disabled={busy} onClick={save}>Saqlash</button></div>
            </div>
          </td>
        </tr>
      )}
    </>
  );
}

export function Partners() {
  const [list, setList] = useState<PartnerAccountDto[]>([]);
  const [stores, setStores] = useState<AdminStoreDto[]>([]);
  const [error, setError] = useState('');
  const [login, setLogin] = useState('');
  const [name, setName] = useState('');
  const [password, setPassword] = useState('');
  const [ids, setIds] = useState<string[]>([]);
  const [busy, setBusy] = useState(false);
  const [done, setDone] = useState('');

  useEffect(() => {
    Promise.all([api.getPartners(), api.getStores()]).then(([p, s]) => { setList(p); setStores(s); }).catch((e) => setError(e.message));
  }, []);

  const add = async (e: React.FormEvent) => {
    e.preventDefault();
    setBusy(true);
    setError('');
    setDone('');
    try {
      const p = await api.createPartner({ login, name, password, storeIds: ids });
      setList((l) => [...l, p]);
      setDone(`"${p.login}" yaratildi. Kirish: ${PANEL_URL}`);
      setLogin(''); setName(''); setPassword(''); setIds([]);
    } catch (err) {
      setError(err instanceof Error ? err.message : 'Xato');
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="main-content">
      <h1 style={{ fontSize: 20, fontWeight: 900, margin: 0 }}>
        Hamkorlar <span style={{ color: 'var(--color-muted)', fontWeight: 700, fontSize: 14 }}>· do'kon egalari paneli</span>
      </h1>
      <p style={{ margin: 0, fontSize: 14, color: 'var(--color-muted-dark)' }}>
        Har bir egaga alohida login va parol. Panel manzili: <a href={PANEL_URL} target="_blank" rel="noreferrer">{PANEL_URL}</a>
      </p>
      {error && <div className="card" style={{ color: 'var(--color-danger)', fontWeight: 700 }}>{error}</div>}

      <div className="card" style={{ padding: '6px 18px', overflow: 'auto' }}>
        <table>
          <thead><tr><th>Login</th><th>Ism</th><th>Do'konlari</th><th></th></tr></thead>
          <tbody>
            {list.map((p) => (
              <PartnerRow key={p.id} p={p} stores={stores} onSaved={(n) => setList((l) => l.map((x) => (x.id === n.id ? n : x)))} />
            ))}
          </tbody>
        </table>
      </div>

      <form className="card" onSubmit={add} style={{ display: 'grid', gap: 10, maxWidth: 560 }}>
        <b>Yangi hamkor</b>
        <input className="input" placeholder="Login (masalan: vodiy)" autoCapitalize="none" value={login} onChange={(e) => setLogin(e.target.value)} required />
        <input className="input" placeholder="Ism (masalan: Ne'mathon aka)" value={name} onChange={(e) => setName(e.target.value)} required />
        <input className="input" type="password" autoComplete="new-password" placeholder="Parol (kamida 8 belgi)" value={password} onChange={(e) => setPassword(e.target.value)} required minLength={8} />
        <div style={{ fontSize: 13, color: 'var(--color-muted-dark)' }}>Qaysi do'kon(lar)ni ko'radi:</div>
        <StorePicker stores={stores} value={ids} onChange={setIds} />
        {done && <div style={{ color: 'var(--color-primary-hover)', fontWeight: 700, fontSize: 13 }}>{done}</div>}
        <button className="btn btn-primary" type="submit" disabled={busy || ids.length === 0}>Yaratish</button>
      </form>
    </div>
  );
}
