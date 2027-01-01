import { useEffect, useRef, useState } from 'react';
import { Link, useNavigate, useParams } from 'react-router-dom';
import type { SupportConversationDto, SupportStatusDto, SupportThreadDto } from '@arzonbor/shared';
import { api } from '../../api.js';
import { ago, clock, dayLabel } from './format.js';

const TOPIC: Record<string, string> = { question: 'savol', suggestion: 'taklif', complaint: 'shikoyat', price_error: 'narx xato', off_topic: 'mavzudan tashqari' };

const ENV_PAGE = 'https://vercel.com/fazliddinovdilshodbek006-ctrls-projects/arzonbor-api/settings/environment-variables';

function Setup({ status }: { status: SupportStatusDto }) {
  if (!status.enabled) {
    return (
      <div className="card">
        <div style={{ fontSize: 14, fontWeight: 900, marginBottom: 8 }}>Support bot hali ulanmagan</div>
        <ol style={{ margin: 0, paddingLeft: 18, fontSize: 13, fontWeight: 700, lineHeight: 1.8 }}>
          <li>
            <a href="https://t.me/BotFather" target="_blank" rel="noreferrer">@BotFather</a> da yangi bot oching va tokenini oling.
          </li>
          <li>
            <a href={ENV_PAGE} target="_blank" rel="noreferrer">Vercel sozlamalarida</a> <b>SUPPORT_BOT_TOKEN</b> nomi bilan tokenni qo'shing (Production).
          </li>
          <li>Qayta yuklangandan keyin bot o'zi ulanadi, bu sahifada kod chiqadi.</li>
        </ol>
      </div>
    );
  }
  return (
    <div className="card" style={{ display: 'flex', gap: 16, flexWrap: 'wrap', alignItems: 'center' }}>
      <div style={{ flex: '1 1 260px' }}>
        <div style={{ fontSize: 14, fontWeight: 900 }}>
          Support bot:{' '}
          {status.username ? (
            <a href={`https://t.me/${status.username}`} target="_blank" rel="noreferrer">@{status.username}</a>
          ) : (
            'nomi aniqlanmadi'
          )}
        </div>
        <div style={{ fontSize: 12, fontWeight: 700, color: status.webhookOk ? 'var(--color-primary)' : 'var(--color-danger)', marginTop: 2 }}>
          {status.webhookOk ? 'Ishlayapti' : 'Ulanishda xato, tokenni tekshiring'}
          {status.webhookOk && (status.ai ? " · AI birinchi javob beradi" : ' · AI o\'chiq, hamma xabar sizga keladi')}
        </div>
      </div>
      <div style={{ flex: '1 1 260px', fontSize: 13, fontWeight: 700 }}>
        {status.adminChats > 0 ? `Xabarlar ${status.adminChats} ta Telegram chatga ham keladi.` : "Xabarlar Telegramingizga ham kelishi uchun:"}
        <div style={{ color: 'var(--color-muted-dark)', marginTop: 4 }}>
          Support botga yuboring: <b style={{ color: 'var(--color-ink)' }}>/ulash {status.connectCode}</b>
        </div>
      </div>
    </div>
  );
}

export function Support() {
  const { telegramId } = useParams();
  const navigate = useNavigate();
  const [status, setStatus] = useState<SupportStatusDto | null>(null);
  const [list, setList] = useState<SupportConversationDto[] | null>(null);
  const [thread, setThread] = useState<SupportThreadDto | null>(null);
  const [text, setText] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const end = useRef<HTMLDivElement>(null);

  const loadList = () => api.getSupportConversations().then(setList).catch(() => setList([]));
  useEffect(() => {
    api.getSupportStatus().then(setStatus).catch(() => setStatus(null));
    void loadList();
    const t = setInterval(loadList, 20_000);
    return () => clearInterval(t);
  }, []);
  useEffect(() => {
    setThread(null);
    setError(null);
    if (!telegramId) return;
    const load = () => api.getSupportThread(telegramId).then(setThread).catch((e: Error) => setError(e.message));
    void load().then(loadList);
    const t = setInterval(load, 15_000);
    return () => clearInterval(t);
  }, [telegramId]);
  useEffect(() => end.current?.scrollIntoView({ block: 'end' }), [thread?.messages.length]);

  const send = async () => {
    if (!telegramId || !text.trim()) return;
    setBusy(true);
    setError(null);
    try {
      await api.sendSupportReply(telegramId, text.trim());
      setText('');
      setThread(await api.getSupportThread(telegramId));
      void loadList();
    } catch (e) {
      setError((e as Error).message);
    } finally {
      setBusy(false);
    }
  };

  return (
    <>
      {status && <Setup status={status} />}
      <div className={`mon-support${telegramId ? ' open' : ''}`}>
        <div className="card mon-support-list">
          <div style={{ fontSize: 14, fontWeight: 900, marginBottom: 10 }}>Murojaatlar</div>
          {!list ? (
            <div>Yuklanmoqda…</div>
          ) : list.length === 0 ? (
            <div className="mon-empty">Hali hech kim yozmagan.</div>
          ) : (
            list.map((c) => (
              <button key={c.telegramId} className={`mon-conv${c.telegramId === telegramId ? ' on' : ''}`} onClick={() => navigate(`/users/support/${c.telegramId}`)}>
                <div style={{ display: 'flex', justifyContent: 'space-between', gap: 8 }}>
                  <b>{c.name}</b>
                  <span style={{ color: 'var(--color-muted)', fontSize: 11 }}>{ago(c.at)}</span>
                </div>
                <div style={{ display: 'flex', justifyContent: 'space-between', gap: 8, marginTop: 2 }}>
                  <span className="mon-conv-last">{c.lastFromUser ? '' : 'Siz: '}{c.last}</span>
                  {c.unread > 0 && <span className="mon-unread">{c.unread}</span>}
                </div>
              </button>
            ))
          )}
        </div>
        <div className="card mon-support-thread">
          {!telegramId ? (
            <div className="mon-empty">Chapdan suhbatni tanlang.</div>
          ) : !thread ? (
            <div>{error ?? 'Yuklanmoqda…'}</div>
          ) : (
            <>
              <div style={{ display: 'flex', alignItems: 'center', gap: 10, marginBottom: 10 }}>
                <Link to="/users/support" className="btn-link mon-support-back">←</Link>
                <div>
                  <div style={{ fontSize: 15, fontWeight: 900 }}>{thread.name}</div>
                  <div style={{ fontSize: 12, fontWeight: 700, color: 'var(--color-muted)' }}>
                    {thread.username ? `@${thread.username} · ` : ''}
                    {thread.userId && <Link to={`/users/${thread.userId}`}>ilovada nima qilgani</Link>}
                  </div>
                </div>
              </div>
              <div className="mon-chat">
                {thread.messages.map((m, i) => {
                  const day = dayLabel(m.at);
                  const showDay = i === 0 || dayLabel(thread.messages[i - 1].at) !== day;
                  return (
                    <div key={m.id}>
                      {showDay && <div className="mon-chat-day">{day}</div>}
                      <div className={`mon-bubble ${m.direction === 'in' ? 'in' : 'out'}`}>
                        <div style={{ whiteSpace: 'pre-wrap' }}>{m.text}</div>
                        <div className="mon-bubble-time">
                          {m.byAi && 'AI · '}
                          {m.direction === 'in' && m.escalated && 'sizga yuborildi · '}
                          {m.direction === 'in' && m.topic && TOPIC[m.topic] ? `${TOPIC[m.topic]} · ` : ''}
                          {clock(m.at)}
                        </div>
                      </div>
                    </div>
                  );
                })}
                <div ref={end} />
              </div>
              <div style={{ display: 'flex', gap: 8, marginTop: 10 }}>
                <textarea
                  className="input"
                  style={{ height: 64, padding: 10, resize: 'vertical' }}
                  placeholder="Javob yozing"
                  maxLength={4000}
                  value={text}
                  onChange={(e) => setText(e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === 'Enter' && (e.ctrlKey || e.metaKey)) void send();
                  }}
                />
                <button className="btn btn-primary" style={{ flex: 'none', height: 64 }} disabled={busy || !text.trim() || !status?.enabled} onClick={send}>
                  {busy ? '…' : 'Yuborish'}
                </button>
              </div>
              {error && <div style={{ fontSize: 13, fontWeight: 800, color: 'var(--color-danger)', marginTop: 6 }}>{error}</div>}
            </>
          )}
        </div>
      </div>
    </>
  );
}
