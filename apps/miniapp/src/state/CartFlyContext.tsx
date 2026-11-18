import { createContext, useCallback, useContext, useEffect, useRef, useState, type CSSProperties, type MutableRefObject, type ReactNode } from 'react';
import { createPortal } from 'react-dom';

interface FlyItem {
  id: number;
  imageUrl: string | null;
  startRect: DOMRect;
}

interface CartFlyContextValue {
  registerCartTarget: (el: HTMLElement | null) => void;
  flyToCart: (originEl: HTMLElement, imageUrl: string | null) => void;
}

const CartFlyContext = createContext<CartFlyContextValue | null>(null);

export function CartFlyProvider({ children }: { children: ReactNode }) {
  const targetRef = useRef<HTMLElement | null>(null);
  const [items, setItems] = useState<FlyItem[]>([]);
  const idRef = useRef(0);

  const registerCartTarget = useCallback((el: HTMLElement | null) => {
    targetRef.current = el;
  }, []);

  const flyToCart = useCallback((originEl: HTMLElement, imageUrl: string | null) => {
    if (!targetRef.current) return;
    const id = idRef.current++;
    setItems((prev) => [...prev, { id, imageUrl, startRect: originEl.getBoundingClientRect() }]);
    const target = targetRef.current;
    target.classList.remove('cart-icon-bump');
    void target.offsetWidth; // restart the bump animation even if it's already mid-play
    target.classList.add('cart-icon-bump');
    window.setTimeout(() => {
      setItems((prev) => prev.filter((i) => i.id !== id));
    }, 600);
  }, []);

  return (
    <CartFlyContext.Provider value={{ registerCartTarget, flyToCart }}>
      {children}
      {createPortal(
        <>
          {items.map((item) => (
            <FlyingProduct key={item.id} item={item} targetRef={targetRef} />
          ))}
        </>,
        document.body,
      )}
    </CartFlyContext.Provider>
  );
}

function FlyingProduct({ item, targetRef }: { item: FlyItem; targetRef: MutableRefObject<HTMLElement | null> }) {
  const [style, setStyle] = useState<CSSProperties>(() => ({
    position: 'fixed',
    left: item.startRect.left,
    top: item.startRect.top,
    width: item.startRect.width,
    height: item.startRect.height,
    borderRadius: 12,
    overflow: 'hidden',
    zIndex: 999,
    pointerEvents: 'none',
    opacity: 1,
    boxShadow: '0 8px 20px rgba(20,30,25,.28)',
    background: 'var(--color-primary)',
    transition: 'left 0.45s cubic-bezier(.32,.84,.4,1), top 0.45s cubic-bezier(.32,.84,.4,1), width 0.45s cubic-bezier(.32,.84,.4,1), height 0.45s cubic-bezier(.32,.84,.4,1), opacity 0.4s ease-in 0.1s',
  }));

  useEffect(() => {
    const target = targetRef.current;
    if (!target) return;
    const raf = requestAnimationFrame(() => {
      const rect = target.getBoundingClientRect();
      setStyle((s) => ({
        ...s,
        left: rect.left + rect.width / 2 - 9,
        top: rect.top + rect.height / 2 - 9,
        width: 18,
        height: 18,
        opacity: 0,
      }));
    });
    return () => cancelAnimationFrame(raf);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  return (
    <div style={style}>
      {item.imageUrl && <img src={item.imageUrl} alt="" style={{ width: '100%', height: '100%', objectFit: 'cover' }} />}
    </div>
  );
}

export function useCartFly(): CartFlyContextValue {
  const ctx = useContext(CartFlyContext);
  if (!ctx) throw new Error('useCartFly must be used within CartFlyProvider');
  return ctx;
}
