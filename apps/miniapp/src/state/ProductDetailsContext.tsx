import { createContext, useContext, useState, type ReactNode } from 'react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { ProductSheet } from '../components/ProductSheet.js';
import { api } from '../api.js';
import { track } from '../track.js';

/** Where the product was opened from: opening one from search counts most for Home's "popular" row. */
export type OpenSource = 'search' | 'open';

interface ProductDetailsContextValue {
  /** Opens the details sheet for a product (from any list or card). */
  openProduct: (product: ProductWithFromPriceDto, source?: OpenSource) => void;
}

const ProductDetailsContext = createContext<ProductDetailsContextValue | null>(null);

/**
 * One details sheet for the whole app, so every product list opens the same
 * thing without each screen keeping its own "which product is open" state.
 */
export function ProductDetailsProvider({ children }: { children: ReactNode }) {
  // Products opened one from another ("O'xshash mahsulotlar"): Back returns to
  // the previous one instead of closing everything; the cross closes them all.
  const [stack, setStack] = useState<ProductWithFromPriceDto[]>([]);
  const product = stack.length > 0 ? stack[stack.length - 1] : null;
  const open = (p: ProductWithFromPriceDto, source: OpenSource = 'open') => {
    setStack([p]);
    void api.trackInterest(p.id, source);
    track('product_open', { productId: p.id, text: source });
  };
  const openOther = (p: ProductWithFromPriceDto) => {
    setStack((prev) => [...prev.filter((x) => x.id !== p.id), p]);
    void api.trackInterest(p.id, 'open');
    track('product_open', { productId: p.id, text: 'similar' });
  };

  return (
    <ProductDetailsContext.Provider value={{ openProduct: open }}>
      {children}
      {product && (
        <ProductSheet
          key={product.id}
          product={product}
          onOpenOther={openOther}
          onBack={() => setStack((prev) => prev.slice(0, -1))}
          onClose={() => setStack([])}
        />
      )}
    </ProductDetailsContext.Provider>
  );
}

export function useProductDetails(): ProductDetailsContextValue {
  const ctx = useContext(ProductDetailsContext);
  if (!ctx) throw new Error('useProductDetails must be used within ProductDetailsProvider');
  return ctx;
}
