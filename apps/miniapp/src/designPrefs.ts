/**
 * Small design choices that can be tried before they go live.
 *
 * "Savatga" stays the add button (David, 31 Dec 2026: bring it back after the
 * round "+" was tried). The "+" is kept as an option for trying out.
 */
export type AddButtonStyle = 'bar' | 'plus';

export function addButtonStyle(): AddButtonStyle {
  return 'bar';
}
