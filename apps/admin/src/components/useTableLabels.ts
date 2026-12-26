import { useEffect } from 'react';

/**
 * On a phone each table row is shown as a card (tokens.css), so every cell
 * needs its column's name beside it. This copies the header texts onto the
 * cells as `data-label`, for every table in the panel and after each change.
 */
export function useTableLabels(): void {
  useEffect(() => {
    const label = () => {
      for (const table of document.querySelectorAll('table')) {
        const heads = [...table.querySelectorAll('thead th')].map((th) => th.textContent?.trim() ?? '');
        for (const row of table.querySelectorAll('tbody tr')) {
          [...row.children].forEach((cell, i) => {
            const text = (cell as HTMLTableCellElement).colSpan > 1 ? '' : (heads[i] ?? '');
            if (cell.getAttribute('data-label') !== text) cell.setAttribute('data-label', text);
          });
        }
      }
    };
    label();
    const seen = new MutationObserver(label);
    seen.observe(document.body, { childList: true, subtree: true, characterData: true });
    return () => seen.disconnect();
  }, []);
}
