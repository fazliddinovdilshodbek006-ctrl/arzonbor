import { createContext, useContext, useEffect, useState, type ReactNode } from 'react';
import type { ProductWithFromPriceDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { track } from '../track.js';
import { haptic } from '../telegram.js';
import { useAuth } from './AuthContext.js';

interface LocalCartItem {
  product: ProductWithFromPriceDto;
  quantity: number;
}

export interface SelectedStore {
  storeId: string;
  storeName: string;
  total: number;
}

interface CartContextValue {
  items: LocalCartItem[];
  addToCart: (product: ProductWithFromPriceDto) => void;
  removeFromCart: (productId: string) => void;
  clearCart: () => void;
  setQuantity: (productId: string, quantity: number) => void;
  count: number;
  selectedStore: SelectedStore | null;
  selectStore: (store: SelectedStore | null) => void;
  /** Lines the shopper unticked in the cart: kept, but left out of totals and store comparisons. */
  excluded: Record<string, boolean>;
  toggleExcluded: (productId: string) => void;
  /** The ticked lines — what every total and store comparison is worked out for. */
  activeItems: LocalCartItem[];
}

const CartContext = createContext<CartContextValue | null>(null);
const STORAGE_KEY = 'arzonbor_cart';
const SELECTED_STORE_KEY = 'arzonbor_cart_selected_store';
const EXCLUDED_KEY = 'arzonbor_cart_excluded';

export function CartProvider({ children }: { children: ReactNode }) {
  const { user } = useAuth();
  const [items, setItems] = useState<LocalCartItem[]>(() => {
    try {
      const raw = localStorage.getItem(STORAGE_KEY);
      return raw ? (JSON.parse(raw) as LocalCartItem[]) : [];
    } catch {
      return [];
    }
  });
  const [selectedStore, setSelectedStore] = useState<SelectedStore | null>(() => {
    try {
      const raw = localStorage.getItem(SELECTED_STORE_KEY);
      return raw ? (JSON.parse(raw) as SelectedStore) : null;
    } catch {
      return null;
    }
  });

  const [excluded, setExcluded] = useState<Record<string, boolean>>(() => {
    try {
      const raw = localStorage.getItem(EXCLUDED_KEY);
      return raw ? (JSON.parse(raw) as Record<string, boolean>) : {};
    } catch {
      return {};
    }
  });

  useEffect(() => {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(items));
    // Forget ticks for products no longer in the cart.
    setExcluded((prev) => {
      const ids = new Set(items.map((i) => i.product.id));
      const next = Object.fromEntries(Object.entries(prev).filter(([id, off]) => off && ids.has(id)));
      return Object.keys(next).length === Object.keys(prev).length ? prev : next;
    });
    // A stale store pick doesn't mean anything once the cart it was chosen for is gone.
    if (items.length === 0 && selectedStore) setSelectedStore(null);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [items]);

  // Products in a saved cart can be stale (price/stock changed) or deleted
  // altogether, so refresh them from the server once per app open.
  useEffect(() => {
    const ids = items.map((i) => i.product.id);
    if (ids.length === 0) return;
    api
      .getProductsByIds(ids)
      .then((fresh) => {
        // A card merged into another since it was saved comes back under the
        // new card (replacesIds), so the line moves there instead of vanishing.
        const byId = new Map<string, ProductWithFromPriceDto>();
        for (const p of fresh) {
          byId.set(p.id, p);
          for (const old of p.replacesIds ?? []) if (!byId.has(old)) byId.set(old, p);
        }
        setItems((prev) => {
          const next: LocalCartItem[] = [];
          for (const i of prev) {
            const p = byId.get(i.product.id);
            if (!p) continue;
            const same = next.find((n) => n.product.id === p.id);
            if (same) same.quantity = Math.max(same.quantity, i.quantity);
            else next.push({ ...i, product: p });
          }
          return next;
        });
      })
      .catch(() => {});
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  useEffect(() => {
    try {
      localStorage.setItem(EXCLUDED_KEY, JSON.stringify(excluded));
    } catch {
      // storage unavailable — ticks just won't survive a reload
    }
  }, [excluded]);

  const toggleExcluded = (productId: string) => setExcluded((prev) => ({ ...prev, [productId]: !prev[productId] }));
  const activeItems = items.filter((i) => !excluded[i.product.id]);

  useEffect(() => {
    if (selectedStore) localStorage.setItem(SELECTED_STORE_KEY, JSON.stringify(selectedStore));
    else localStorage.removeItem(SELECTED_STORE_KEY);
  }, [selectedStore]);

  const selectStore = (store: SelectedStore | null) => {
    if (store) track('store_select', { storeId: store.storeId });
    setSelectedStore(store);
  };

  const addToCart = (product: ProductWithFromPriceDto) => {
    haptic('light');
    setItems((prev) => {
      const existing = prev.find((i) => i.product.id === product.id);
      if (existing) {
        return prev.map((i) => (i.product.id === product.id ? { ...i, quantity: i.quantity + 1 } : i));
      }
      return [...prev, { product, quantity: 1 }];
    });
    if (user) api.addToCart(product.id).catch(() => {});
    if (!items.some((i) => i.product.id === product.id)) {
      void api.trackInterest(product.id, 'cart');
      track('cart_add', { productId: product.id });
    }
  };

  const removeFromCart = (productId: string) => {
    track('cart_remove', { productId });
    setItems((prev) => prev.filter((i) => i.product.id !== productId));
    if (user) api.removeFromCart(productId).catch(() => {});
  };

  const clearCart = () => {
    const ids = items.map((i) => i.product.id);
    setItems([]);
    if (user) ids.forEach((id) => api.removeFromCart(id).catch(() => {}));
  };

  const setQuantity = (productId: string, rawQuantity: number) => {
    // Half steps only (0.5 kg, 1.5 kg); also cleans up float noise like 1.4999999.
    const quantity = Math.round(rawQuantity * 2) / 2;
    if (quantity <= 0) {
      removeFromCart(productId);
      return;
    }
    setItems((prev) => prev.map((i) => (i.product.id === productId ? { ...i, quantity } : i)));
    if (user) api.addToCart(productId, quantity).catch(() => {});
  };

  // Number of different products, not the sum of quantities — "2,5 kg" of
  // potatoes is one line in the cart, not two and a half.
  const count = items.length;

  return (
    <CartContext.Provider value={{ items, addToCart, removeFromCart, clearCart, setQuantity, count, selectedStore, selectStore, excluded, toggleExcluded, activeItems }}>
      {children}
    </CartContext.Provider>
  );
}

export function useCart(): CartContextValue {
  const ctx = useContext(CartContext);
  if (!ctx) throw new Error('useCart must be used within CartProvider');
  return ctx;
}
