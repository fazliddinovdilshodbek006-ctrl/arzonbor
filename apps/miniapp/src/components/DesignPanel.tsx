import { useState } from 'react';
import { Palette } from 'lucide-react';
import { Sheet } from './Sheet.js';
import { DEFAULTS, loadDesignPrefs, saveDesignPrefs, type DesignPrefs } from '../designPrefs.js';

/**
 * Preview-only panel (never in the live app) where David tries design options
 * on his phone. Choices are kept on this phone only; he tells us which to keep.
 */
type Option<K extends keyof DesignPrefs> = { value: DesignPrefs[K]; label: string };

const ROWS: { key: keyof DesignPrefs; label: string; options: Option<keyof DesignPrefs>[]; reload?: boolean }[] = [
  {
    key: 'accent',
    label: 'Asosiy rang',
    options: [
      { value: 'green', label: 'Yashil' },
      { value: 'classic', label: "To'q yashil" },
      { value: 'teal', label: 'Feruza' },
      { value: 'blue', label: "Ko'k" },
    ],
  },
  {
    key: 'font',
    label: 'Shrift',
    options: [
      { value: 'inter', label: 'Inter' },
      { value: 'system', label: 'Telefonniki' },
    ],
  },
  {
    key: 'scale',
    label: "Yozuv va o'lcham",
    options: [
      { value: 0.92, label: 'Kichik' },
      { value: 1, label: "O'rta" },
      { value: 1.08, label: 'Katta' },
    ],
  },
  {
    key: 'radius',
    label: 'Burchaklar',
    options: [
      { value: 's', label: "O'tkir" },
      { value: 'm', label: "O'rta" },
      { value: 'l', label: 'Yumaloq' },
    ],
  },
  {
    key: 'add',
    label: "Savatga qo'shish",
    reload: true,
    options: [
      { value: 'bar', label: '"Savatga" tugmasi' },
      { value: 'plus', label: 'Kichik "+"' },
    ],
  },
  {
    key: 'snow',
    label: 'Qor va yangi yil bezagi',
    reload: true,
    options: [
      { value: true, label: 'Bor' },
      { value: false, label: "Yo'q" },
    ],
  },
  {
    key: 'badges',
    label: 'Narx o\'zgarishi belgilari',
    options: [
      { value: true, label: 'Bor' },
      { value: false, label: "Yo'q" },
    ],
  },
];

export function DesignPanel() {
  const [open, setOpen] = useState(false);
  const [prefs, setPrefs] = useState<DesignPrefs>(loadDesignPrefs);
  const [copied, setCopied] = useState(false);

  const choose = (key: keyof DesignPrefs, value: DesignPrefs[keyof DesignPrefs], reload?: boolean) => {
    const next = { ...prefs, [key]: value } as DesignPrefs;
    setPrefs(next);
    saveDesignPrefs(next);
    if (reload) window.location.reload();
  };

  const summary = ROWS.map((row) => {
    const picked = row.options.find((o) => o.value === prefs[row.key]);
    return `${row.label}: ${picked?.label ?? prefs[row.key]}`;
  }).join('\n');

  const copy = async () => {
    try {
      await navigator.clipboard.writeText(summary);
      setCopied(true);
      setTimeout(() => setCopied(false), 2000);
    } catch {
      // clipboard blocked: the list is on screen anyway
    }
  };

  return (
    <>
      <button className="design-fab" onClick={() => setOpen(true)} aria-label="Dizayn">
        <Palette size={19} strokeWidth={2.2} />
      </button>
      {open && (
        <Sheet
          title="Dizaynni sinash"
          onClose={() => setOpen(false)}
          footer={
            <div style={{ flex: 1, display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
              <button className="btn btn-secondary" onClick={() => { saveDesignPrefs(DEFAULTS); window.location.reload(); }}>
                Asl holiga
              </button>
              <button className="btn btn-primary" onClick={copy}>
                {copied ? 'Nusxalandi' : 'Nusxalash'}
              </button>
            </div>
          }
        >
          <p style={{ fontSize: 13, color: 'var(--color-muted)', margin: '0 0 16px' }}>
            Bu oyna faqat sinov havolasida bor. Tanlovlar shu telefonda saqlanadi. Yoqqanini nusxalab menga yuboring.
          </p>
          {ROWS.map((row) => (
            <div className="design-row" key={row.key}>
              <div className="design-row-label">{row.label}</div>
              <div className="segmented">
                {row.options.map((o) => (
                  <button
                    key={String(o.value)}
                    className={prefs[row.key] === o.value ? 'active' : ''}
                    onClick={() => choose(row.key, o.value, row.reload)}
                  >
                    {o.label}
                  </button>
                ))}
              </div>
            </div>
          ))}
        </Sheet>
      )}
    </>
  );
}
