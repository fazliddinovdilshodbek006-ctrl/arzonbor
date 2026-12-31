/**
 * Design choices that David can try on his phone in a preview build before a
 * change goes live (31 Dec 2026: "show me the preview first, and make it easy
 * to change"). The panel that sets them (components/DesignPanel.tsx) exists
 * only in preview builds; the live app always uses DEFAULTS below. When he
 * picks settings, copy them into DEFAULTS in a PR.
 */
export const DESIGN_PANEL: boolean = typeof __DESIGN_PANEL__ !== 'undefined' && __DESIGN_PANEL__;

export type AddButtonStyle = 'bar' | 'plus';
export type Accent = 'green' | 'classic' | 'teal' | 'blue';

export interface DesignPrefs {
  accent: Accent;
  font: 'inter' | 'system';
  /** Size of everything on screen, 1 = as designed. */
  scale: 0.92 | 1 | 1.08;
  radius: 's' | 'm' | 'l';
  /** "Savatga" bar or a round "+" (David asked for "Savatga", 31 Dec 2026). */
  add: AddButtonStyle;
  snow: boolean;
  /** Price-change marks on photos and in lists. */
  badges: boolean;
}

export const DEFAULTS: DesignPrefs = {
  accent: 'green',
  font: 'inter',
  scale: 1,
  radius: 'm',
  add: 'bar',
  snow: true,
  badges: true,
};

const KEY = 'arzonbor_design';

export function loadDesignPrefs(): DesignPrefs {
  if (!DESIGN_PANEL) return DEFAULTS;
  try {
    return { ...DEFAULTS, ...JSON.parse(localStorage.getItem(KEY) ?? '{}') };
  } catch {
    return DEFAULTS;
  }
}

export function saveDesignPrefs(p: DesignPrefs): void {
  try {
    localStorage.setItem(KEY, JSON.stringify(p));
  } catch {
    // private mode: the change still shows until the page is reloaded
  }
  applyDesignPrefs(p);
}

/** Puts the choices on <html> as data attributes; tokens.css does the rest. */
export function applyDesignPrefs(p: DesignPrefs = loadDesignPrefs()): void {
  const root = document.documentElement;
  const set = (name: string, value: string | null) => (value == null ? root.removeAttribute(name) : root.setAttribute(name, value));
  set('data-accent', p.accent === DEFAULTS.accent ? null : p.accent);
  set('data-font', p.font === 'inter' ? null : p.font);
  set('data-radius', p.radius === 'm' ? null : p.radius);
  set('data-badges', p.badges ? null : 'off');
  document.body.style.zoom = p.scale === 1 ? '' : String(p.scale);
}

export function addButtonStyle(): AddButtonStyle {
  return loadDesignPrefs().add;
}

export function snowAllowed(): boolean {
  return loadDesignPrefs().snow;
}
