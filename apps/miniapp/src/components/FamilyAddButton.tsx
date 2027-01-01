import { useState } from 'react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useCart } from '../state/CartContext.js';
import { useCartFly } from '../state/CartFlyContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { QuantityStepper } from './QuantityStepper.js';

/**
 * "Savatga" on a flavour card (David, 31 Dec 2026: every card gets "Savatga",
 * no "Turini tanlash"). It adds the cheapest flavour that is in stock; another
 * flavour can be picked in the product sheet. Once a flavour of this card is
 * in the cart, the card shows that flavour's quantity buttons.
 */
export function FamilyAddButton({ product, size = 'sm', block = false }: { product: ProductWithFromPriceDto; size?: 'sm' | 'md'; block?: boolean }) {
  const { items, addToCart } = useCart();
  const { flyToCart } = useCartFly();
  const { t } = useLanguage();
  const [busy, setBusy] = useState(false);

  const inCart = items.find((i) => i.product.id === product.id || (product.familyId != null && (i.product as ProductWithFromPriceDto).familyId === product.familyId));
  if (inCart) return <QuantityStepper product={inCart.product as ProductWithFromPriceDto} size={size} block={block} />;

  const add = async (target: HTMLElement) => {
    if (busy) return;
    setBusy(true);
    flyToCart(target, product.imageUrl);
    try {
      const variants = await api.getVariants(product.id);
      const cheapest = variants
        .filter((v) => v.inStock && v.fromPrice != null)
        .sort((a, b) => (a.fromPrice ?? 0) - (b.fromPrice ?? 0))[0];
      if (cheapest) {
        const { prices: _prices, ...rest } = cheapest;
        addToCart(rest);
      } else {
        addToCart(product);
      }
    } catch {
      addToCart(product);
    } finally {
      setBusy(false);
    }
  };

  return (
    <button
      disabled={product.inStock === false || busy}
      onClick={(e) => void add(e.currentTarget)}
      className="add-btn"
      style={{ height: size === 'md' ? 44 : 40, width: block ? '100%' : undefined, padding: block ? 0 : '0 16px' }}
    >
      {t.common.addToCart}
    </button>
  );
}
