import { useEffect, useMemo, useState } from 'react';
import { ArrowUp, SlidersHorizontal, Search as SearchIcon, TriangleAlert } from 'lucide-react';
import { localizedProductName, type ProductWithFromPriceDto, type StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useCart } from '../state/CartContext.js';
import { useCartFly } from '../state/CartFlyContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { ProductImage } from '../components/ProductImage.js';
import { FilterSheet, EMPTY_FILTERS, countActiveFilters, type SearchFilters } from '../components/FilterSheet.js';
import { SimilarProductsSheet } from '../components/SimilarProductsSheet.js';
import { useTypewriter } from '../hooks/useTypewriter.js';

export function Search() {
  const [query, setQuery] = useState('');
  const [focused, setFocused] = useState(false);
  const [results, setResults] = useState<ProductWithFromPriceDto[]>([]);
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [storePricesByProduct, setStorePricesByProduct] = useState<Record<string, string[]>>({});
  const [filters, setFilters] = useState<SearchFilters>(EMPTY_FILTERS);
  const [filterSheetOpen, setFilterSheetOpen] = useState(false);
  const [similarProductsFor, setSimilarProductsFor] = useState<ProductWithFromPriceDto | null>(null);
  const { addToCart } = useCart();
  const { flyToCart } = useCartFly();
  const { t, language } = useLanguage();

  const typedPlaceholder = useTypewriter(t.search.examples, query.length === 0 && !focused);

  useEffect(() => {
    api.getStores().then(setStores).catch(() => setStores([]));
  }, []);

  useEffect(() => {
    const q = query.trim();
    if (q.length < 3) {
      setResults([]);
      return;
    }
    const timer = setTimeout(() => {
      api.searchProducts(q).then(setResults).catch(() => setResults([]));
    }, 200);
    return () => clearTimeout(timer);
  }, [query]);

  // Store filter needs per-store price data, which search results don't
  // carry (only the aggregate fromPrice) — fetch it lazily, only for the
  // products currently shown, only once a store filter is actually active.
  useEffect(() => {
    if (filters.storeIds.length === 0 || results.length === 0) return;
    let cancelled = false;
    Promise.all(
      results.map((p) =>
        api
          .getProductPrices(p.id)
          .then((prices) => [p.id, prices.map((price) => price.storeId)] as const)
          .catch(() => [p.id, []] as const),
      ),
    ).then((entries) => {
      if (!cancelled) setStorePricesByProduct(Object.fromEntries(entries));
    });
    return () => {
      cancelled = true;
    };
  }, [filters.storeIds, results]);

  const activeFilterCount = countActiveFilters(filters);

  const visibleResults = useMemo(() => {
    let list = results.filter((p) => {
      if (filters.minPrice != null && (p.fromPrice == null || p.fromPrice < filters.minPrice)) return false;
      if (filters.maxPrice != null && (p.fromPrice == null || p.fromPrice > filters.maxPrice)) return false;
      if (filters.storeIds.length > 0) {
        const productStoreIds = storePricesByProduct[p.id];
        if (!productStoreIds || !productStoreIds.some((id) => filters.storeIds.includes(id))) return false;
      }
      if (filters.categoryIds.length > 0 && !filters.categoryIds.includes(p.category)) return false;
      return true;
    });
    list = [...list].sort((a, b) => (a.fromPrice ?? Infinity) - (b.fromPrice ?? Infinity));
    return list;
  }, [results, filters, storePricesByProduct]);

  return (
    <div className="screen" style={{ background: 'var(--color-page-bg)' }}>
      <div className="top-header">
        <div className="search-field" style={{ position: 'relative' }}>
          <SearchIcon size={17} color="var(--color-primary)" />
          <input
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            onFocus={() => setFocused(true)}
            onBlur={() => setFocused(false)}
            style={{ border: 'none', outline: 'none', background: 'none', fontSize: 15, flex: 1, color: 'var(--color-ink)' }}
          />
          {query.length === 0 && (
            <div
              aria-hidden
              style={{ position: 'absolute', left: 43, top: 0, bottom: 0, display: 'flex', alignItems: 'center', pointerEvents: 'none', fontSize: 15, color: 'var(--color-muted)' }}
            >
              {typedPlaceholder}
              <span className="typewriter-caret" />
            </div>
          )}
        </div>
      </div>

      {query.trim().length < 3 ? (
        <div style={{ flex: 1, padding: '20px 24px 0', textAlign: 'center', display: 'flex', flexDirection: 'column', alignItems: 'center' }}>
          <ArrowUp size={34} color="var(--color-primary)" strokeWidth={2.6} className="arrow-hint" style={{ alignSelf: 'flex-start', marginLeft: 10, marginBottom: 8 }} />
          <div className="icon-tile" style={{ width: 96, height: 96, borderRadius: '50%' }}>
            <SearchIcon size={38} />
          </div>
          <h2 style={{ fontSize: 22, fontWeight: 900, margin: '18px 0 10px' }}>{t.search.title}</h2>
          <p style={{ fontSize: 14, color: 'var(--color-muted)', lineHeight: 1.5 }}>
            {t.search.body}
          </p>
          <div style={{ fontWeight: 800, fontSize: 14, color: 'var(--color-muted-dark)', marginTop: 16 }}>{t.search.examplesLabel}</div>
          <div style={{ display: 'flex', gap: 8, flexWrap: 'wrap', justifyContent: 'center', marginTop: 12 }}>
            {t.search.examples.map((ex) => (
              <button
                key={ex}
                onClick={() => setQuery(ex)}
                className="pill"
                style={{ background: 'var(--color-surface)', border: '1.5px solid var(--color-border-strong)', padding: '11px 16px', fontWeight: 800, fontSize: 13, color: 'var(--color-ink)', display: 'flex', alignItems: 'center', gap: 6 }}
              >
                <SearchIcon size={13} color="var(--color-primary)" /> {ex}
              </button>
            ))}
          </div>
        </div>
      ) : (
        <div style={{ flex: 1, padding: '12px 20px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
          <div style={{ display: 'flex', gap: 8 }}>
            <div
              className="pill"
              style={{ background: 'var(--color-primary-tint)', border: '1.5px solid var(--color-primary)', color: 'var(--color-primary)', padding: '9px 14px', fontWeight: 800, fontSize: 12.5 }}
            >
              {t.search.sortByPrice}
            </div>
            <button
              onClick={() => setFilterSheetOpen(true)}
              className="pill"
              style={{
                background: activeFilterCount > 0 ? 'var(--color-primary-tint)' : 'var(--color-surface)',
                border: activeFilterCount > 0 ? '1.5px solid var(--color-primary)' : 'none',
                color: activeFilterCount > 0 ? 'var(--color-primary)' : 'var(--color-ink)',
                padding: '9px 14px',
                fontWeight: 800,
                fontSize: 12.5,
                display: 'flex',
                alignItems: 'center',
                gap: 6,
              }}
            >
              <SlidersHorizontal size={13} />
              {activeFilterCount > 0 ? t.search.filtersActiveButton(activeFilterCount) : t.search.filtersButton}
            </button>
          </div>

          {visibleResults.length === 0 && (
            <div style={{ textAlign: 'center', color: 'var(--color-muted)', fontSize: 14, marginTop: 24 }}>
              {t.search.noResults}
            </div>
          )}
          {visibleResults.map((p) => (
            <div key={p.id} className="card" style={{ padding: 14 }}>
              <div style={{ display: 'flex', gap: 14, alignItems: 'center' }}>
                <ProductImage src={p.imageUrl} alt={localizedProductName(p, language)} isApproximate={p.isApproximate} size={56} radius={12} />
                <div style={{ flex: 1 }}>
                  <div style={{ fontSize: 14, fontWeight: 800 }}>{localizedProductName(p, language)}</div>
                  <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2 }}>
                    {t.search.storesCount(p.storeCount)}
                  </div>
                  <div style={{ fontSize: 14, fontWeight: 900, marginTop: 4 }}>
                    {p.fromPrice ? t.common.fromPrice(formatSum(p.fromPrice)) : t.common.noPrice}
                  </div>
                </div>
                <button
                  onClick={(e) => {
                    addToCart(p);
                    flyToCart(e.currentTarget, p.imageUrl);
                  }}
                  style={{ height: 36, padding: '0 14px', background: 'var(--color-primary)', color: 'var(--color-on-primary)', border: 'none', borderRadius: 10, fontWeight: 800, fontSize: 12 }}
                >
                  {t.common.addToCart}
                </button>
              </div>
              <button
                onClick={() => setSimilarProductsFor(p)}
                style={{ width: '100%', height: 34, marginTop: 10, background: 'var(--color-surface-alt)', color: 'var(--color-muted-dark)', border: 'none', borderRadius: 10, fontWeight: 800, fontSize: 12 }}
              >
                {t.search.similarProducts}
              </button>
              {p.isApproximate && (
                <div style={{ display: 'flex', alignItems: 'flex-start', gap: 6, marginTop: 10, paddingTop: 10, borderTop: '1px solid var(--color-border-alt)' }}>
                  <TriangleAlert size={13} color="var(--color-warning)" style={{ flex: 'none', marginTop: 1 }} />
                  <span style={{ fontSize: 11.5, color: 'var(--color-warning)', fontWeight: 700, lineHeight: 1.4 }}>{t.search.variablePriceNote}</span>
                </div>
              )}
            </div>
          ))}
        </div>
      )}

      {filterSheetOpen && (
        <FilterSheet stores={stores} value={filters} onApply={setFilters} onClose={() => setFilterSheetOpen(false)} />
      )}
      {similarProductsFor && (
        <SimilarProductsSheet product={similarProductsFor} onClose={() => setSimilarProductsFor(null)} />
      )}
    </div>
  );
}
