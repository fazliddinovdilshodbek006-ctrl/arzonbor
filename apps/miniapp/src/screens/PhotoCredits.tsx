import { useEffect, useState } from 'react';
import { ChevronLeft } from 'lucide-react';
import { useLanguage } from '../i18n/LanguageContext.js';
import { useTelegramBackButton } from '../telegram.js';

interface Credit {
  source: string;
  author: string;
  license: string;
}

/**
 * Product photos come from Wikimedia Commons under open licences (CC BY,
 * CC BY-SA, CC0, public domain). CC BY / BY-SA require naming the author,
 * the licence and the source, so they are listed here. Backgrounds were
 * removed and the photos placed on white.
 */
export function PhotoCredits({ onBack }: { onBack: () => void }) {
  const { t } = useLanguage();
  const [credits, setCredits] = useState<[string, Credit][]>([]);
  // Some photos are composed of two source photos, so an entry can be a list.

  useTelegramBackButton(onBack, true);

  useEffect(() => {
    fetch('/products/credits.json')
      .then((r) => r.json())
      .then((data: Record<string, Credit | Credit[]>) =>
        setCredits(Object.entries(data).flatMap(([key, c]) => (Array.isArray(c) ? c : [c]).map((x) => [key, x] as [string, Credit]))),
      )
      .catch(() => setCredits([]));
  }, []);

  return (
    <div className="screen">
      <div style={{ padding: '16px 20px 0', display: 'flex', alignItems: 'center', gap: 8 }}>
        <button onClick={onBack} style={{ background: 'none', border: 'none', display: 'flex', padding: 0 }}>
          <ChevronLeft size={22} />
        </button>
        <h1 style={{ fontSize: 18, fontWeight: 900, margin: 0 }}>{t.profile.photoCredits}</h1>
      </div>
      <div style={{ flex: 1, overflowY: 'auto', padding: '14px 20px 24px' }}>
        <p style={{ fontSize: 13, color: 'var(--color-muted-dark)', lineHeight: 1.5, marginTop: 0 }}>{t.profile.photoCreditsIntro}</p>
        {credits.map(([key, c], i) => (
          <div key={`${key}-${i}`} style={{ display: 'flex', gap: 10, alignItems: 'center', padding: '8px 0', borderBottom: '1px solid var(--color-border-alt)' }}>
            <img src={`/products/${key}.jpg`} alt="" style={{ width: 40, height: 40, borderRadius: 8, objectFit: 'cover', flex: 'none' }} />
            <div style={{ minWidth: 0, fontSize: 12, lineHeight: 1.4 }}>
              <div style={{ fontWeight: 800, overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>{c.author || '—'}</div>
              <a href={c.source} target="_blank" rel="noreferrer" style={{ color: 'var(--color-primary)', textDecoration: 'none' }}>
                {c.license} · Wikimedia Commons
              </a>
            </div>
          </div>
        ))}
      </div>
    </div>
  );
}
