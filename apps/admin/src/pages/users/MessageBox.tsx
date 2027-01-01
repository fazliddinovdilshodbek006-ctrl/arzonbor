import { useState } from 'react';

interface Props {
  /** Sends; resolves when done, throws with a message on failure. */
  onSend: (v: { text: string; withButton: boolean; buttonText: string }) => Promise<void>;
  sendLabel: string;
  /** Extra line under the button, e.g. how many people it reaches. */
  note?: React.ReactNode;
  disabled?: boolean;
}

/** Text + optional "open the app" button, with a Telegram-like preview. */
export function MessageBox({ onSend, sendLabel, note, disabled }: Props) {
  const [text, setText] = useState('');
  const [withButton, setWithButton] = useState(true);
  const [buttonText, setButtonText] = useState("ArzonBor'ni ochish");
  const [busy, setBusy] = useState(false);
  const [result, setResult] = useState<{ ok: boolean; msg: string } | null>(null);

  const send = async () => {
    setBusy(true);
    setResult(null);
    try {
      await onSend({ text: text.trim(), withButton, buttonText: buttonText.trim() });
      setResult({ ok: true, msg: 'Yuborildi' });
      setText('');
    } catch (e) {
      setResult({ ok: false, msg: (e as Error).message });
    } finally {
      setBusy(false);
    }
  };

  return (
    <div className="mon-compose">
      <div style={{ display: 'flex', flexDirection: 'column', gap: 10, flex: '1 1 280px' }}>
        <textarea
          className="input"
          style={{ height: 130, padding: 12, resize: 'vertical' }}
          placeholder="Xabar matni"
          maxLength={4000}
          value={text}
          onChange={(e) => setText(e.target.value)}
        />
        <label style={{ display: 'flex', alignItems: 'center', gap: 8, fontSize: 13, fontWeight: 700 }}>
          <input type="checkbox" checked={withButton} onChange={(e) => setWithButton(e.target.checked)} />
          Pastida mini appni ochish tugmasi
        </label>
        {withButton && (
          <input className="input" maxLength={40} value={buttonText} onChange={(e) => setButtonText(e.target.value)} placeholder="Tugma yozuvi" />
        )}
        <button className="btn btn-primary" disabled={busy || disabled || !text.trim()} onClick={send}>
          {busy ? 'Yuborilmoqda…' : sendLabel}
        </button>
        {note && <div style={{ fontSize: 12, fontWeight: 600, color: 'var(--color-muted)' }}>{note}</div>}
        {result && (
          <div style={{ fontSize: 13, fontWeight: 800, color: result.ok ? 'var(--color-primary)' : 'var(--color-danger)' }}>{result.msg}</div>
        )}
      </div>
      <div className="mon-tg-preview">
        <div style={{ fontSize: 11, fontWeight: 800, color: '#6b7b8c', marginBottom: 6 }}>Telegramda shunday ko'rinadi</div>
        <div className="mon-tg-bubble">{text.trim() || <span style={{ color: '#9aa7b3' }}>Xabar matni</span>}</div>
        {withButton && <div className="mon-tg-button">{buttonText.trim() || "ArzonBor'ni ochish"}</div>}
      </div>
    </div>
  );
}
