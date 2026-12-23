import type { ReactNode } from 'react';
import { X } from 'lucide-react';
import { useTelegramBackButton } from '../telegram.js';

interface SheetProps {
  title: ReactNode;
  onClose: () => void;
  children: ReactNode;
  /** Pinned under the scrolling content (main action buttons). */
  footer?: ReactNode;
  /**
   * `auto`: as tall as the content (short pickers, menus).
   * `full`: fills most of the screen (long lists).
   */
  size?: 'auto' | 'full';
  /** What Telegram's Back button does, when it shouldn't simply close (e.g. go back to the previous product). */
  onBack?: () => void;
}

/**
 * The one bottom-sheet shell every popup uses, so they all share the same
 * handle, title size, close button, padding and Telegram Back Button behaviour.
 */
export function Sheet({ title, onClose, children, footer, size = 'full', onBack }: SheetProps) {
  useTelegramBackButton(onBack ?? onClose, true);

  return (
    <>
      <div className="sheet-scrim" onClick={onClose} />
      <div className={`sheet${size === 'auto' ? ' sheet-auto' : ''}`} role="dialog" aria-modal="true">
        <div className="sheet-handle" />
        <div className="sheet-header">
          <h2 className="sheet-title">{title}</h2>
          <button className="sheet-close" onClick={onClose} aria-label="close">
            <X size={15} strokeWidth={2.4} />
          </button>
        </div>
        <div className="sheet-body">{children}</div>
        {footer && <div className="sheet-footer">{footer}</div>}
      </div>
    </>
  );
}
