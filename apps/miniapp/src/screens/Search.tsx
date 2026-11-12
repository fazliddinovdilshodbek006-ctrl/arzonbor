import { useEffect, useMemo, useState } from 'react';
import {
  ArrowUp,
  Beef,
  Candy,
  Carrot,
  ChevronLeft,
  Croissant,
  CupSoda,
  Milk,
  SlidersHorizontal,
  Search as SearchIcon,
  SprayCan,
  TriangleAlert,
  Wheat,
  type LucideIcon,
} from 'lucide-react';
import { PRODUCT_CATEGORIES, productCategoryLabel, type ProductCategoryId, localizedProductName, type ProductWithFromPriceDto, type StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { useCart } from '../state/CartContext.js';
import { useCartFly } from '../state/CartFlyContext.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { ProductImage } from '../components/ProductImage.js';
import { FilterSheet, EMPTY_FILTERS, countActiveFilters, type SearchFilters } from '../components/FilterSheet.js';
import { SimilarProductsSheet } from '../components/SimilarProductsSheet.js';
import { useTypewriter } from '../hooks/useTypewriter.js';

const CATEGORY_ICONS: Record<ProductCategoryId, LucideIcon> = {
  MEVA_SABZAVOT: Carrot,
  SUT_TUXUM: Milk,
  NON: Croissant,
  YORMA_DON: Wheat,
  ICHIMLIK: CupSoda,
  MAISHIY_KIMYO: SprayCan,
  GOSHT_KOLBASA: Beef,
  SHIRINLIK_GAZAK: Candy,
};

// Short names like "Un" or "Go'sht" must be findable, so search from 2 letters.
const MIN_QUERY_LENGTH = 2;

export function Search() {
  const [query, setQuery] = useState('');
  const [focused, setFocused] = useState(false);
  const [results, setResults] = useState<ProductWithFromPriceDto[]>([]);
  const [categoryCountsRaw, setCategoryCountsRaw] = useState<Record<string, number>>({});
  const [categoryProducts, setCategoryProducts] = useState<ProductWithFromPriceDto[]>([]);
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
    api.getCategoryCounts().then(setCategoryCountsRaw).catch(() => setCategoryCountsRaw({}));
  }, []);

  useEffect(() => {
    const q = query.trim();
    if (q.length < MIN_QUERY_LENGTH) {
      setResults([]);
      return;
    }
    const timer = setTimeout(() => {
      api.searchProducts(q).then(setResults).catch(() => setResults([]));
    }, 200);
    return () => clearTimeout(timer);
  }, [query]);

  const isSearching = query.trim().length >= MIN_QUERY_LENGTH;
  // Browsing a category tile (no typed query) reuses the products already
  // fetched for the grid's counts instead of hitting the search endpoint.
  const baseList = isSearching ? results : filters.categoryIds.length > 0 ? categoryProducts : [];
  const showResults = isSearching || filters.categoryIds.length > 0;

  // Store filter needs per-store price data, which product lists don't
  // carry (only the aggregate fromPrice) — fetch it lazily, only for the
  // products currently shown, only once a store filter is actually active.
  useEffect(() => {
    if (filters.storeIds.length === 0 || baseList.length === 0) return;
    let cancelled = false;
    Promise.all(
      baseList.map((p) =>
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
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [filters.storeIds, baseList]);

  const activeFilterCount = countActiveFilters(filters);

  const categoryCounts = useMemo(
    () => new Map(Object.entries(categoryCountsRaw) as [ProductCategoryId, number][]),
    [categoryCountsRaw],
  );

  // Browsing categories loads them from the server a page (40) at a time.
  const categoryIdsKey = filters.categoryIds.join(',');
  const [categoryPage, setCategoryPage] = useState(0);
  const [categoryHasMore, setCategoryHasMore] = useState(false);
  const [categoryLoading, setCategoryLoading] = useState(false);
  const loadCategoryPage = (page: number, replace: boolean) => {
    setCategoryLoading(true);
    return Promise.all(filters.categoryIds.map((c) => api.getCategoryProducts(c, page).catch(() => [])))
      .then((lists) => {
        setCategoryProducts((prev) => (replace ? lists.flat() : [...prev, ...lists.flat()]));
        setCategoryHasMore(lists.some((l) => l.length >= 40));
        setCategoryPage(page);
      })
      .finally(() => setCategoryLoading(false));
  };
  useEffect(() => {
    if (filters.categoryIds.length === 0) {
      setCategoryProducts([]);
      setCategoryHasMore(false);
      return;
    }
    loadCategoryPage(0, true);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [categoryIdsKey]);

  const selectedCategory = filters.categoryIds.length === 1 ? filters.categoryIds[0] : null;

  const toggleCategoryTile = (id: ProductCategoryId) => {
    setFilters((prev) => ({ ...prev, categoryIds: prev.categoryIds[0] === id ? [] : [id] }));
  };

  const visibleResults = useMemo(() => {
    let list = baseList.filter((p) => {
      if (filters.minPrice != null && (p.fromPrice == null || p.fromPrice < filters.minPrice)) return false;
      if (filters.maxPrice != null && (p.fromPrice == null || p.fromPrice > filters.maxPrice)) return false;
      if (filters.storeIds.length > 0) {
        const productStoreIds = storePricesByProduct[p.id];
        if (!productStoreIds || !productStoreIds.some((id) => filters.storeIds.includes(id))) return false;
      }
      if (filters.categoryIds.length > 0 && !filters.categoryIds.includes(p.category)) return false;
      return true;
    });
    // Typed searches keep the server's best-match order; category browsing is
    // sorted by price. Out-of-stock items stay visible (labelled), after the rest.
    if (!isSearching) {
      list = [...list].sort((a, b) => Number(b.inStock) - Number(a.inStock) || (a.fromPrice ?? Infinity) - (b.fromPrice ?? Infinity));
    }
    return list;
  }, [baseList, filters, storePricesByProduct, isSearching]);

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
            aria-label={t.search.placeholder}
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

      {!showResults ? (
        <div style={{ flex: 1, padding: '18px 20px 20px', display: 'flex', flexDirection: 'column' }}>
          <ArrowUp size={30} color="var(--color-primary)" strokeWidth={2.6} className="arrow-hint" style={{ marginLeft: 6, marginBottom: 10 }} />
          <h2 style={{ fontSize: 20, fontWeight: 900, margin: '0 0 4px' }}>{t.search.title}</h2>
          <p style={{ fontSize: 13.5, color: 'var(--color-muted)', lineHeight: 1.5, margin: '0 0 20px' }}>
            {t.search.body}
          </p>
          <div style={{ fontSize: 16, fontWeight: 900, marginBottom: 12 }}>{t.search.categoriesTitle}</div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 10 }}>
            {PRODUCT_CATEGORIES.map((c) => {
              const Icon = CATEGORY_ICONS[c.id];
              const count = categoryCounts.get(c.id) ?? 0;
              return (
                <button
                  key={c.id}
                  onClick={() => toggleCategoryTile(c.id)}
                  className="card"
                  style={{ display: 'flex', alignItems: 'center', gap: 10, padding: 12, textAlign: 'left', border: '1.5px solid var(--color-border)' }}
                >
                  <div className="icon-tile" style={{ width: 40, height: 40, borderRadius: 12, flex: 'none' }}>
                    <Icon size={19} />
                  </div>
                  <div style={{ minWidth: 0 }}>
                    <div style={{ fontSize: 12.5, fontWeight: 800, lineHeight: 1.25 }}>{productCategoryLabel(c.id, language)}</div>
                    <div style={{ fontSize: 11, color: 'var(--color-muted)', marginTop: 2 }}>{t.search.categoryCount(count)}</div>
                  </div>
                </button>
              );
            })}
          </div>
        </div>
      ) : (
        <div style={{ flex: 1, padding: '12px 20px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
          {!isSearching && selectedCategory && (
            <button
              onClick={() => toggleCategoryTile(selectedCategory)}
              style={{ display: 'flex', alignItems: 'center', gap: 6, background: 'none', border: 'none', padding: 0, alignSelf: 'flex-start', color: 'var(--color-muted-dark)', fontWeight: 800, fontSize: 13 }}
            >
              <ChevronLeft size={16} /> {productCategoryLabel(selectedCategory, language)}
            </button>
          )}
          <div style={{ display: 'flex', gap: 8 }}>
            {!isSearching && (
              <div
                className="pill"
                style={{ background: 'var(--color-primary-tint)', border: '1.5px solid var(--color-primary)', color: 'var(--color-primary)', padding: '9px 14px', fontWeight: 800, fontSize: 12.5 }}
              >
                {t.search.sortByPrice}
              </div>
            )}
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
                  <div style={{ fontSize: 14, fontWeight: 900, marginTop: 4, color: p.inStock && p.fromPrice ? 'var(--color-primary)' : 'var(--color-muted)' }}>
                    {!p.inStock ? t.common.outOfStock : !p.fromPrice ? t.common.noPrice : p.unit === 'kg' ? t.common.perKg(formatSum(p.fromPrice)) : t.common.fromPrice(formatSum(p.fromPrice))}
                  </div>
                </div>
                <button
                  disabled={!p.inStock}
                  onClick={(e) => {
                    addToCart(p);
                    flyToCart(e.currentTarget, p.imageUrl);
                  }}
                  style={{ height: 36, padding: '0 14px', background: p.inStock ? 'var(--color-primary)' : 'var(--color-surface-alt)', color: p.inStock ? 'var(--color-on-primary)' : 'var(--color-muted)', border: 'none', borderRadius: 10, fontWeight: 800, fontSize: 12 }}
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
          {!isSearching && categoryHasMore && (
            <button
              onClick={() => loadCategoryPage(categoryPage + 1, false)}
              disabled={categoryLoading}
              style={{ height: 44, background: 'var(--color-surface)', color: 'var(--color-primary)', border: '1.5px solid var(--color-primary)', borderRadius: 12, fontWeight: 800, fontSize: 13 }}
            >
              {t.search.showMore}
            </button>
          )}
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
