/**
 * Following product merges to the card that stands now.
 *
 * When one store lists a product twice, the second code's price is dropped and
 * the code is kept in a ProductMerge record ('instore', dedupe.ts). The card it
 * went into may itself be merged later into another store's card (a
 * cross-store merge), so the record's intoId can point to a product that is
 * gone. finalProduct walks fromId → intoId until it reaches a product that
 * still exists.
 */

/**
 * The product a merged id stands for now: `id` itself when it exists, else the
 * product its merge went into, and so on. null when the chain ends at a
 * product that is gone (or loops).
 */
export function finalProduct(id: string, next: ReadonlyMap<string, string>, exists: (id: string) => boolean): string | null {
  const seen = new Set<string>();
  let at: string | undefined = id;
  while (at && !seen.has(at)) {
    if (exists(at)) return at;
    seen.add(at);
    at = next.get(at);
  }
  return null;
}

/**
 * A store's merged-away codes → the card each stands for now (see finalProduct).
 * `merged`: the store's 'instore' records (dropped code, intoId); `next`: later
 * merges, fromId → intoId (the newest when one id was merged twice).
 */
export function mergedCodeTargets(
  merged: Array<{ code: string; intoId: string }>,
  next: ReadonlyMap<string, string>,
  exists: (id: string) => boolean,
): Map<string, string> {
  const out = new Map<string, string>();
  for (const m of merged) {
    const target = finalProduct(m.intoId, next, exists);
    if (target) out.set(m.code, target);
  }
  return out;
}
