import { useState } from 'react';
import { Minus, Plus, Trash2 } from 'lucide-react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { useCart } from '../state/CartContext.js';
import { useCartFly } from '../state/CartFlyContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatQuantityNumber, isWeighedUnit, quantityStep, unitShortLabel } from '../i18n/format.js';
import { QuantitySheet } from './QuantitySheet.js';
import { addButtonStyle } from '../designPrefs.js';

interface QuantityStepperProps {
  product: ProductWithFromPriceDto;
  /** `md`: full-width under a product card. `sm`: compact, next to a list row. */
  size?: 'md' | 'sm';
  /** Full width of the parent (product cards). */
  block?: boolean;
  /** The row has its own delete button (cart): keep a plain minus here, greyed out at the smallest amount. */
  separateRemove?: boolean;
  /** May show a round "+" instead of "Savatga" when that style is picked (designPrefs). */
  icon?: boolean;
}

/**
 * "Savatga" until the product is in the cart, then  [🗑/−]  qty  [+].
 * The left button is a bin at the smallest amount (1 pc / 0.5 kg) and a
 * minus above it. Weighed goods move in 0.5 steps; tapping the number opens
 * a picker for typing an exact amount like 3.5 kg.
 */
export function QuantityStepper({ product, size = 'md', block = false, separateRemove = false, icon = false }: QuantityStepperProps) {
  const { items, addToCart, setQuantity, removeFromCart } = useCart();
  const { flyToCart } = useCartFly();
  const { t, language } = useLanguage();
  const [pickerOpen, setPickerOpen] = useState(false);

  const quantity = items.find((i) => i.product.id === product.id)?.quantity ?? 0;
  const step = quantityStep(product.unit);
  const weighed = isWeighedUnit(product.unit);
  // Tall enough for a thumb: 44px on cards, 40px in tight list rows.
  const height = size === 'md' ? 44 : 40;
  const inStock = product.inStock !== false;

  if (quantity === 0 && icon && addButtonStyle() === 'plus') {
    const d = size === 'md' ? 40 : 36;
    return (
      <button
        disabled={!inStock}
        aria-label={t.common.addToCart}
        onClick={(e) => {
          addToCart(product);
          flyToCart(e.currentTarget, product.imageUrl);
        }}
        className="add-icon-btn"
        style={{ width: d, height: d }}
      >
        <Plus size={size === 'md' ? 20 : 18} strokeWidth={2.4} />
      </button>
    );
  }

  if (quantity === 0) {
    return (
      <button
        disabled={!inStock}
        onClick={(e) => {
          addToCart(product);
          flyToCart(e.currentTarget, product.imageUrl);
        }}
        className="add-btn"
        style={{ height, width: block ? '100%' : undefined, padding: block ? 0 : '0 16px' }}
      >
        {t.common.addToCart}
      </button>
    );
  }

  const atMinimum = quantity <= step;
  const label = weighed ? `${formatQuantityNumber(quantity, language)} ${unitShortLabel(product.unit, t)}` : formatQuantityNumber(quantity, language);

  return (
    <>
      <div className="stepper" style={{ height, width: block ? '100%' : undefined }}>
        <button
          className={`stepper-btn${atMinimum && !separateRemove ? ' danger' : ''}`}
          aria-label={atMinimum && !separateRemove ? t.qty.remove : t.qty.decrease}
          disabled={atMinimum && separateRemove}
          onClick={() => (atMinimum ? removeFromCart(product.id) : setQuantity(product.id, quantity - step))}
          style={{ width: height, opacity: atMinimum && separateRemove ? 0.35 : 1 }}
        >
          {atMinimum && !separateRemove ? <Trash2 size={size === 'md' ? 17 : 15} /> : <Minus size={size === 'md' ? 18 : 16} strokeWidth={2.2} />}
        </button>
        <button className="stepper-value" onClick={() => setPickerOpen(true)} aria-label={t.qty.sheetTitle}>
          {label}
        </button>
        <button
          className="stepper-btn primary"
          aria-label={t.qty.increase}
          onClick={() => setQuantity(product.id, quantity + step)}
          style={{ width: height }}
        >
          <Plus size={size === 'md' ? 18 : 16} strokeWidth={2.2} />
        </button>
      </div>
      {pickerOpen && (
        <QuantitySheet
          product={product}
          value={quantity}
          onSave={(q) => setQuantity(product.id, q)}
          onClose={() => setPickerOpen(false)}
        />
      )}
    </>
  );
}
