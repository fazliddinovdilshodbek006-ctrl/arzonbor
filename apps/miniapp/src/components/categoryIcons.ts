import { Beef, Candy, Carrot, Croissant, CupSoda, Milk, SprayCan, Wheat, type LucideIcon } from 'lucide-react';
import type { ProductCategoryId } from '@arzonbor/shared';

/** One icon per department — used for photo placeholders. */
export const CATEGORY_ICONS: Record<ProductCategoryId, LucideIcon> = {
  MEVA_SABZAVOT: Carrot,
  SUT_TUXUM: Milk,
  NON: Croissant,
  YORMA_DON: Wheat,
  ICHIMLIK: CupSoda,
  MAISHIY_KIMYO: SprayCan,
  GOSHT_KOLBASA: Beef,
  SHIRINLIK_GAZAK: Candy,
};
