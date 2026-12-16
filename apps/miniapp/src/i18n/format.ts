export function formatSum(amount: number): string {
  return amount.toLocaleString('uz-UZ').replace(/,/g, ' ');
}

/** "12,5" for Uzbek/Russian, "12.5" for English (the "arzonladi / qimmatladi" percent). */
export function formatPercent(p: number, language: string): string {
  const s = String(p);
  return language === 'en' ? s : s.replace('.', ',');
}

/** Goods sold by weight/volume, which can be bought in half steps (0.5 kg, 1.5 kg, ...). */
export function isWeighedUnit(unit: string): boolean {
  return unit === 'kg' || unit === 'litr';
}

export function quantityStep(unit: string): number {
  return isWeighedUnit(unit) ? 0.5 : 1;
}

/** "3,5" for Uzbek/Russian, "3.5" for English. */
export function formatQuantityNumber(q: number, language: string): string {
  const s = Number.isInteger(q) ? String(q) : q.toFixed(1);
  return language === 'en' ? s : s.replace('.', ',');
}

export function unitShortLabel(unit: string, t: { qty: { kg: string; litr: string; pcs: string } }): string {
  if (unit === 'kg') return t.qty.kg;
  if (unit === 'litr') return t.qty.litr;
  return t.qty.pcs;
}

/** "12-dekabr" / "12 дек" / "12 Dec" for an ISO date, in the phone's own time zone; null if none. */
export function formatDay(iso: string | null | undefined, dayMonth: (day: number, month: number) => string): string | null {
  if (!iso) return null;
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return null;
  return dayMonth(d.getDate(), d.getMonth());
}
