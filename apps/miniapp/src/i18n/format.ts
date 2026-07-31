export function formatSum(amount: number): string {
  return amount.toLocaleString('uz-UZ').replace(/,/g, ' ');
}
