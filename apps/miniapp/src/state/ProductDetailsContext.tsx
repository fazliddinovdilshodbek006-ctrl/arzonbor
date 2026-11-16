import { createContext, useContext, useState, type ReactNode } from 'react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { ProductSheet } from '../components/ProductSheet.js';

interface ProductDetailsContextValue {
  /** Opens the details sheet for a product (from any list or card). */
  openProduct: (product: ProductWithFromPriceDto) => void;
}

const ProductDetailsContext = createContext<ProductDetailsContextValue | null>(null);

/**
 * One details sheet for the whole app, so every product list opens the same
 * thing without each screen keeping its own "which product is open" state.
 */
export function ProductDetailsProvider({ children }: { children: ReactNode }) {
  const [product, setProduct] = useState<ProductWithFromPriceDto | null>(null);

  return (
    <ProductDetailsContext.Provider value={{ openProduct: setProduct }}>
      {children}
      {product && <ProductSheet key={product.id} product={product} onOpenOther={setProduct} onClose={() => setProduct(null)} />}
    </ProductDetailsContext.Provider>
  );
}

export function useProductDetails(): ProductDetailsContextValue {
  const ctx = useContext(ProductDetailsContext);
  if (!ctx) throw new Error('useProductDetails must be used within ProductDetailsProvider');
  return ctx;
}
