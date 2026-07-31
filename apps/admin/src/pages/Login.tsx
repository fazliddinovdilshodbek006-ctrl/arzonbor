import { useState } from 'react';
import { useNavigate } from 'react-router-dom';
import { useAdminAuth } from '../state/AdminAuthContext.js';

export function Login() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [error, setError] = useState<string | null>(null);
  const { login } = useAdminAuth();
  const navigate = useNavigate();

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);
    try {
      await login(email, password);
      navigate('/');
    } catch {
      setError('Email yoki parol noto\'g\'ri');
    }
  };

  return (
    <div className="login-page">
      <form className="login-card" onSubmit={handleSubmit}>
        <div style={{ fontSize: 22, fontWeight: 900, color: 'var(--color-primary)' }}>ArzonBor</div>
        <div style={{ fontSize: 14, color: 'var(--color-muted)', marginBottom: 8 }}>Boshqaruv paneliga kirish</div>
        <input className="input" placeholder="Email" type="email" value={email} onChange={(e) => setEmail(e.target.value)} required />
        <input className="input" placeholder="Parol" type="password" value={password} onChange={(e) => setPassword(e.target.value)} required />
        {error && <div style={{ color: 'var(--color-danger)', fontSize: 13, fontWeight: 700 }}>{error}</div>}
        <button className="btn btn-primary" style={{ width: '100%', height: 48 }} type="submit">
          Kirish
        </button>
      </form>
    </div>
  );
}
