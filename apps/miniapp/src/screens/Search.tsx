import { useEffect, useMemo, useRef, useState } from 'react';
import {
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
  X,
  type LucideIcon,
} from 'lucide-react';
import { PRODUCT_CATEGORIES, productCategoryLabel, type ProductCategoryId, localizedProductName, type ProductWithFromPriceDto, type StoreDto } from '@arzonbor/shared';
import { api } from '../api.js';
import { QuantityStepper } from '../components/QuantityStepper.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { formatSum } from '../i18n/format.js';
import { ProductImage } from '../components/ProductImage.js';
import { PhotosFootnote } from '../components/PhotosFootnote.js';
import { FilterSheet, EMPTY_FILTERS, countActiveFilters, type SearchFilters } from '../components/FilterSheet.js';
import { SimilarProductsSheet } from '../components/SimilarProductsSheet.js';
import { useTypewriter } from '../hooks/useTypewriter.js';
import { useTelegramBackButton } from '../telegram.js';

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

// Switching tabs unmounts this screen. Remember where the user was so that
// "add to cart → look at the cart → back to Search" returns to the same
// category instead of starting over.
let lastView: { query: string; filters: SearchFilters } = { query: '', filters: EMPTY_FILTERS };

export function Search({ autoFocus = false }: { autoFocus?: boolean }) {
  const [query, setQuery] = useState(() => (autoFocus ? '' : lastView.query));
  const [focused, setFocused] = useState(false);
  const [results, setResults] = useState<ProductWithFromPriceDto[]>([]);
  const [searchLoading, setSearchLoading] = useState(false);
  const [categoryLoading, setCategoryLoading] = useState(false);
  const inputRef = useRef<HTMLInputElement>(null);
  const [categoryCountsRaw, setCategoryCountsRaw] = useState<Record<string, number>>({});
  const [categoryProducts, setCategoryProducts] = useState<ProductWithFromPriceDto[]>([]);
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [storePricesByProduct, setStorePricesByProduct] = useState<Record<string, string[]>>({});
  const [filters, setFilters] = useState<SearchFilters>(() => (autoFocus ? EMPTY_FILTERS : lastView.filters));
  useEffect(() => {
    lastView = { query, filters };
  }, [query, filters]);
  const [filterSheetOpen, setFilterSheetOpen] = useState(false);
  const [similarProductsFor, setSimilarProductsFor] = useState<ProductWithFromPriceDto | null>(null);
  const { t, language } = useLanguage();

  // Coming from the home screen's search box: put the cursor in the field
  // straight away so the keyboard opens without a second tap.
  useEffect(() => {
    if (autoFocus) inputRef.current?.focus();
  }, [autoFocus]);

  useEffect(() => {
    api.getStores().then(setStores).catch(() => setStores([]));
    api.getCategoryCounts().then(setCategoryCountsRaw).catch(() => setCategoryCountsRaw({}));
  }, []);

  useEffect(() => {
    const q = query.trim();
    if (q.length < MIN_QUERY_LENGTH) {
      setResults([]);
      setSearchLoading(false);
      return;
    }
    setSearchLoading(true);
    // `cancelled` drops answers to older queries that arrive late, so typing
    // "u" → "un" can't end up showing the results for "u".
    let cancelled = false;
    const timer = setTimeout(() => {
      api
        .searchProducts(q)
        .then((r) => !cancelled && setResults(r))
        .catch(() => !cancelled && setResults([]))
        .finally(() => !cancelled && setSearchLoading(false));
    }, 200);
    return () => {
      cancelled = true;
      clearTimeout(timer);
    };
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

  // Browsing categories loads just those categories from the server.
  const categoryIdsKey = filters.categoryIds.join(',');
  useEffect(() => {
    if (filters.categoryIds.length === 0) {
      setCategoryProducts([]);
      setCategoryLoading(false);
      return;
    }
    let cancelled = false;
    setCategoryLoading(true);
    Promise.all(filters.categoryIds.map((c) => api.getCategoryProducts(c).catch(() => [])))
      .then((lists) => {
        if (cancelled) return;
        setCategoryProducts(lists.flat());
        setCategoryLoading(false);
      });
    return () => {
      cancelled = true;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [categoryIdsKey]);

  const selectedCategory = filters.categoryIds.length === 1 ? filters.categoryIds[0] : null;

  const openCategory = (id: ProductCategoryId) => {
    setFilters({ ...EMPTY_FILTERS, categoryIds: [id] });
    window.scrollTo(0, 0);
  };

  // One step back: a typed search is cleared first (back to the category
  // it was typed in, if any), then the category/filters, landing on the grid.
  const goBack = () => {
    if (query.length > 0) {
      setQuery('');
      inputRef.current?.blur();
    } else {
      setFilters(EMPTY_FILTERS);
    }
    window.scrollTo(0, 0);
  };
  // Inside a category or a search Telegram's own header shows "Back"
  // instead of the close button; on the plain grid it is the close button again.
  useTelegramBackButton(goBack, showResults);

  // The animated "Guruch… Sut…" examples only make sense on the empty start
  // screen — inside a category they looked like something the user had typed.
  const typedPlaceholder = useTypewriter(t.search.examples, !showResults && query.length === 0 && !focused);
  const loading = isSearching ? searchLoading : categoryLoading;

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
          <SearchIcon size={17} color="var(--color-primary)" style={{ flex: 'none' }} />
          <input
            ref={inputRef}
            value={query}
            onChange={(e) => setQuery(e.target.value)}
            onFocus={() => setFocused(true)}
            onBlur={() => setFocused(false)}
            enterKeyHint="search"
            aria-label={t.search.placeholder}
            style={{ border: 'none', outline: 'none', background: 'none', fontSize: 16, flex: 1, minWidth: 0, color: 'var(--color-ink)' }}
          />
          {query.length === 0 && (
            <div
              aria-hidden
              style={{ position: 'absolute', left: 43, right: 12, top: 0, bottom: 0, display: 'flex', alignItems: 'center', pointerEvents: 'none', fontSize: 15, color: 'var(--color-muted)', whiteSpace: 'nowrap', overflow: 'hidden' }}
            >
              {selectedCategory ? (
                <span style={{ overflow: 'hidden', textOverflow: 'ellipsis' }}>{t.search.searchInCategory(productCategoryLabel(selectedCategory, language))}</span>
              ) : showResults || focused ? (
                t.search.placeholder
              ) : (
                <>
                  {typedPlaceholder}
                  <span className="typewriter-caret" />
                </>
              )}
            </div>
          )}
          {query.length > 0 && (
            <button
              onClick={() => {
                setQuery('');
                inputRef.current?.focus();
              }}
              aria-label={t.search.clear}
              style={{ flex: 'none', width: 44, height: 44, marginRight: -12, background: 'none', border: 'none', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'var(--color-muted)' }}
            >
              <X size={18} />
            </button>
          )}
        </div>

        {/* Lives in the pinned header so "back" never scrolls out of reach. */}
        {showResults && (
          <div style={{ display: 'flex', alignItems: 'center', gap: 8, marginTop: 10 }}>
            <button
              onClick={goBack}
              style={{ display: 'flex', alignItems: 'center', gap: 4, minWidth: 0, flex: 1, height: 40, background: 'none', border: 'none', padding: 0, color: 'var(--color-ink)', fontWeight: 800, fontSize: 14, textAlign: 'left' }}
            >
              <ChevronLeft size={20} style={{ flex: 'none', marginLeft: -4 }} />
              <span style={{ overflow: 'hidden', textOverflow: 'ellipsis', whiteSpace: 'nowrap' }}>
                {selectedCategory ? productCategoryLabel(selectedCategory, language) : t.search.back}
              </span>
            </button>
            <button
              onClick={() => setFilterSheetOpen(true)}
              className="pill"
              style={{
                flex: 'none',
                height: 40,
                background: activeFilterCount > 0 ? 'var(--color-primary-tint)' : 'var(--color-surface-alt)',
                border: activeFilterCount > 0 ? '1.5px solid var(--color-primary)' : '1.5px solid transparent',
                color: activeFilterCount > 0 ? 'var(--color-primary)' : 'var(--color-ink)',
                padding: '0 14px',
                fontWeight: 800,
                fontSize: 13,
                display: 'flex',
                alignItems: 'center',
                gap: 6,
              }}
            >
              <SlidersHorizontal size={14} />
              {activeFilterCount > 0 ? t.search.filtersActiveButton(activeFilterCount) : t.search.filtersButton}
            </button>
          </div>
        )}
      </div>

      {!showResults ? (
        <div style={{ flex: 1, padding: '16px 20px 20px', display: 'flex', flexDirection: 'column' }}>
          <div style={{ fontSize: 16, fontWeight: 900, marginBottom: 10 }}>{t.search.categoriesTitle}</div>
          <div style={{ display: 'grid', gridTemplateColumns: '1fr 1fr', gap: 8 }}>
            {PRODUCT_CATEGORIES.map((c) => {
              const Icon = CATEGORY_ICONS[c.id];
              const count = categoryCounts.get(c.id);
              return (
                <button
                  key={c.id}
                  onClick={() => openCategory(c.id)}
                  className="card"
                  style={{ display: 'flex', alignItems: 'center', gap: 9, padding: '8px 10px', minHeight: 56, borderRadius: 16, textAlign: 'left', border: '1.5px solid var(--color-border)' }}
                >
                  <div className="icon-tile" style={{ width: 34, height: 34, borderRadius: 10, flex: 'none' }}>
                    <Icon size={17} />
                  </div>
                  <div style={{ minWidth: 0 }}>
                    <div style={{ fontSize: 13, fontWeight: 800, lineHeight: 1.2, display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden' }}>{productCategoryLabel(c.id, language)}</div>
                    {count != null && <div style={{ fontSize: 11, color: 'var(--color-muted)', marginTop: 1 }}>{t.search.categoryCount(count)}</div>}
                  </div>
                </button>
              );
            })}
          </div>
        </div>
      ) : (
        <div style={{ flex: 1, padding: '12px 20px 20px', display: 'flex', flexDirection: 'column', gap: 10 }}>
          {loading && visibleResults.length === 0 &&
            Array.from({ length: 5 }).map((_, i) => (
              <div key={i} className="card" style={{ padding: 14, display: 'flex', gap: 14, alignItems: 'center' }}>
                <div className="skeleton" style={{ width: 56, height: 56, borderRadius: 12, flex: 'none' }} />
                <div style={{ flex: 1 }}>
                  <div className="skeleton" style={{ width: '70%', height: 13, borderRadius: 6 }} />
                  <div className="skeleton" style={{ width: '40%', height: 11, borderRadius: 6, marginTop: 8 }} />
                  <div className="skeleton" style={{ width: '50%', height: 13, borderRadius: 6, marginTop: 8 }} />
                </div>
                <div className="skeleton" style={{ width: 84, height: 36, borderRadius: 12, flex: 'none' }} />
              </div>
            ))}
          {!loading && visibleResults.length === 0 && (
            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center', marginTop: 40, padding: '0 16px' }}>
              <div style={{ width: 72, height: 72, borderRadius: '50%', background: 'var(--color-neutral-tile)', color: 'var(--color-muted)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <SearchIcon size={28} />
              </div>
              <div style={{ fontSize: 16, fontWeight: 900, marginTop: 14 }}>{t.search.noResults}</div>
              <div style={{ fontSize: 13, color: 'var(--color-muted)', lineHeight: 1.5, marginTop: 6 }}>{t.search.noResultsHint}</div>
            </div>
          )}
          {!isSearching && visibleResults.length > 0 && (
            <div style={{ fontSize: 12, fontWeight: 700, color: 'var(--color-muted)', padding: '0 2px' }}>
              {t.search.categoryCount(visibleResults.length)} · {t.search.sortedCheapestFirst}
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
                <QuantityStepper product={p} size="sm" />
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
          {visibleResults.length > 0 && <PhotosFootnote style={{ marginTop: 2 }} />}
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
