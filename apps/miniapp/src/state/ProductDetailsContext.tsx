import { createContext, useContext, useState, type ReactNode } from 'react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { ProductSheet } from '../components/ProductSheet.js';
import { api } from '../api.js';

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
  const [product, setProduct] = useState<ProductWithFromPriceDto | null>(null);
  const open = (p: ProductWithFromPriceDto, source: OpenSource = 'open') => {
    setProduct(p);
    void api.trackInterest(p.id, source);
  };

  return (
    <ProductDetailsContext.Provider value={{ openProduct: open }}>
      {children}
      {product && <ProductSheet key={product.id} product={product} onOpenOther={(p) => open(p)} onClose={() => setProduct(null)} />}
    </ProductDetailsContext.Provider>
  );
}

export function useProductDetails(): ProductDetailsContextValue {
  const ctx = useContext(ProductDetailsContext);
  if (!ctx) throw new Error('useProductDetails must be used within ProductDetailsProvider');
  return ctx;
}
