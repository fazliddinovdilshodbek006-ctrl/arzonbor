import type { Price, Product } from '@prisma/client';
import { variantNames, type ProductVariantsDto } from '@arzonbor/shared';
import { prisma } from './db.js';

type Named = Pick<Product, 'name' | 'nameLatin' | 'nameCyrillic' | 'nameRu' | 'nameEn'>;
export type ProductWithPrices = Product & { prices: Price[] };

/** The card's title and each flavour's label in every language of the app. */
export function namesOfVariants(members: Named[]) {
  const latin = variantNames(members.map((m) => m.nameLatin ?? m.name));
  const cyrillic = variantNames(members.map((m) => m.nameCyrillic ?? m.name));
  // A language some flavours lack would mix two languages in one title: use Latin then.
  const ru = members.every((m) => m.nameRu) ? variantNames(members.map((m) => m.nameRu!)) : latin;
  const en = members.every((m) => m.nameEn) ? variantNames(members.map((m) => m.nameEn!)) : latin;
  return {
    title: { latin: latin.title, cyrillic: cyrillic.title, ru: ru.title, en: en.title },
    labels: members.map((_, i) => ({
      latin: latin.labels[i],
      cyrillic: cyrillic.labels[i],
      ru: ru.labels[i],
      en: en.labels[i],
    })),
  };
}

/** productId → groupId for the products that share a card. */
export async function groupIdsOf(productIds: string[]): Promise<Map<string, string>> {
  if (productIds.length === 0) return new Map();
  const rows = await prisma.productVariant.findMany({ where: { productId: { in: productIds } }, select: { productId: true, groupId: true } });
  return new Map(rows.map((r) => [r.productId, r.groupId]));
}

/** Keeps the first product of every shared card, in the order given. */
export function onePerCard<T extends { id: string }>(list: T[], groupOf: Map<string, string>): T[] {
  const seen = new Set<string>();
  return list.filter((p) => {
    const key = groupOf.get(p.id) ?? p.id;
    if (seen.has(key)) return false;
    seen.add(key);
    return true;
  });
}

export interface CardInfo {
  variants: ProductVariantsDto;
  members: ProductWithPrices[];
}

/** Everything a list needs to draw the shared cards, by groupId. Groups with one product left are skipped. */
export async function loadCards(groupIds: string[]): Promise<Map<string, CardInfo>> {
  const out = new Map<string, CardInfo>();
  if (groupIds.length === 0) return out;
  const rows = await prisma.productVariant.findMany({
    where: { groupId: { in: [...new Set(groupIds)] } },
    include: { product: { include: { prices: true } } },
    orderBy: { productId: 'asc' },
  });
  const byGroup = new Map<string, ProductWithPrices[]>();
  for (const r of rows) byGroup.set(r.groupId, [...(byGroup.get(r.groupId) ?? []), r.product]);
  for (const [groupId, members] of byGroup) {
    if (members.length < 2) continue;
    const { title, labels } = namesOfVariants(members);
    out.set(groupId, { variants: { count: new Set(labels.map((l) => l.latin?.toLowerCase() ?? '')).size, title }, members });
  }
  return out;
}
