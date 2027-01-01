import { useEffect, useMemo, useRef, useState } from 'react';
import { ChevronLeft, ChevronRight, SlidersHorizontal, Search as SearchIcon, X } from 'lucide-react';
import { SHOPPER_CATEGORIES, productCategoryLabel, type ProductCategoryId, type ProductWithFromPriceDto, type StoreDto } from '@arzonbor/shared';
import { localizedProductName } from '../displayName.js';
import { api } from '../api.js';
import { track } from '../track.js';
import { QuantityStepper } from '../components/QuantityStepper.js';
import { useLanguage } from '../i18n/LanguageContext.js';
import { PriceLabel } from '../components/PriceLabel.js';
import { PriceChangeCorner, PriceChangeText } from '../components/PriceChangeCorner.js';
import { ProductImage } from '../components/ProductImage.js';
import { PhotosFootnote } from '../components/PhotosFootnote.js';
import { FilterSheet, EMPTY_FILTERS, countActiveFilters, type SearchFilters } from '../components/FilterSheet.js';
import { useProductDetails } from '../state/ProductDetailsContext.js';
import { useTypewriter } from '../hooks/useTypewriter.js';
import { useTelegramBackButton } from '../telegram.js';
import { CATEGORY_ICONS } from '../components/categoryIcons.js';
import { addButtonStyle } from '../designPrefs.js';

// Short names like "Un" or "Go'sht" must be findable, so search from 2 letters.
const MIN_QUERY_LENGTH = 2;
// A category can hold thousands of products: load and draw them a page at a
// time (more come in as the shopper scrolls), never all at once.
const PAGE_SIZE = 40;
// The server's page for a typed search; a full page means there may be more.
const SEARCH_PAGE_SIZE = 60;

// Switching tabs unmounts this screen. Remember where the user was so that
// "add to cart → look at the cart → back to Search" returns to the same
// category instead of starting over.
let lastView: { query: string; filters: SearchFilters } = { query: '', filters: EMPTY_FILTERS };

interface SearchProps {
  /** Opened from the home screen's search box: start empty with the cursor in the field. */
  autoFocus?: boolean;
  /** Opened from a category shortcut on the home screen: start inside that category. */
  initialCategory?: ProductCategoryId | null;
  /** Where "back" leads once there is nothing left to go back to here (set when opened from home). */
  onBackToHome?: () => void;
  /** False while another tab is showing (the screen stays mounted so its place is kept). */
  active?: boolean;
}

export function Search({ autoFocus = false, initialCategory = null, onBackToHome, active = true }: SearchProps) {
  const fresh = autoFocus || initialCategory != null;
  const [query, setQuery] = useState(() => (fresh ? '' : lastView.query));
  const [focused, setFocused] = useState(false);
  const [results, setResults] = useState<ProductWithFromPriceDto[]>([]);
  const [searchLoading, setSearchLoading] = useState(false);
  const [searchHasMore, setSearchHasMore] = useState(false);
  const [searchLoadingMore, setSearchLoadingMore] = useState(false);
  const searchRequest = useRef(0);
  // A failed request (no internet) used to look the same as "nothing found".
  const [loadError, setLoadError] = useState(false);
  const [retryTick, setRetryTick] = useState(0);
  const [categoryLoading, setCategoryLoading] = useState(false);
  const inputRef = useRef<HTMLInputElement>(null);
  const [categoryCountsRaw, setCategoryCountsRaw] = useState<Record<string, number>>({});
  const [categoryProducts, setCategoryProducts] = useState<ProductWithFromPriceDto[]>([]);
  const [categoryTotal, setCategoryTotal] = useState(0);
  const [loadingMore, setLoadingMore] = useState(false);
  const loadMoreRef = useRef<HTMLDivElement>(null);
  const [stores, setStores] = useState<StoreDto[]>([]);
  const [storePricesByProduct, setStorePricesByProduct] = useState<Record<string, string[]>>({});
  const [filters, setFilters] = useState<SearchFilters>(() =>
    initialCategory ? { ...EMPTY_FILTERS, categoryIds: [initialCategory] } : autoFocus ? EMPTY_FILTERS : lastView.filters,
  );
  useEffect(() => {
    lastView = { query, filters };
  }, [query, filters]);
  const [filterSheetOpen, setFilterSheetOpen] = useState(false);
  const { openProduct } = useProductDetails();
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

  const searchCategoriesKey = filters.categoryIds.join(',');
  useEffect(() => {
    if (searchCategoriesKey) track('category', { text: searchCategoriesKey.slice(0, 120) });
  }, [searchCategoriesKey]);
  useEffect(() => {
    const q = query.trim();
    const request = ++searchRequest.current;
    setSearchHasMore(false);
    setSearchLoadingMore(false);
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
      setLoadError(false);
      api
        .searchProducts(q, 0, filters.categoryIds)
        .then((r) => {
          if (cancelled || request !== searchRequest.current) return;
          setResults(r);
          track('search', { text: q, num: r.length });
          setSearchHasMore(r.length >= SEARCH_PAGE_SIZE);
        })
        .catch(() => {
          if (cancelled) return;
          setResults([]);
          setLoadError(true);
        })
        .finally(() => !cancelled && setSearchLoading(false));
    }, 200);
    return () => {
      cancelled = true;
      clearTimeout(timer);
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [query, searchCategoriesKey, retryTick]);

  const isSearching = query.trim().length >= MIN_QUERY_LENGTH;
  // A typed search used to stop at 60 results; the next ones now come on request.
  const loadMoreSearch = () => {
    if (!searchHasMore || searchLoadingMore) return;
    const request = searchRequest.current;
    setSearchLoadingMore(true);
    api
      .searchProducts(query.trim(), results.length, filters.categoryIds)
      .then((page) => {
        if (request !== searchRequest.current) return;
        setResults((prev) => {
          const seen = new Set(prev.map((p) => p.id));
          return [...prev, ...page.filter((p) => !seen.has(p.id))];
        });
        setSearchHasMore(page.length >= SEARCH_PAGE_SIZE);
      })
      .catch(() => {})
      .finally(() => request === searchRequest.current && setSearchLoadingMore(false));
  };
  // Browsing a category tile (no typed query) reuses the products already
  // fetched for the grid's counts instead of hitting the search endpoint.
  const baseList = isSearching ? results : filters.categoryIds.length > 0 ? categoryProducts : [];
  const showResults = isSearching || filters.categoryIds.length > 0;

  // Store filter on typed searches: products carry the stores that list them
  // (storeIds). Only an older server leaves that out — then ask per product.
  useEffect(() => {
    if (!isSearching || filters.storeIds.length === 0 || baseList.length === 0) return;
    const missing = baseList.filter((p) => !p.storeIds);
    if (missing.length === 0) return;
    let cancelled = false;
    Promise.all(
      missing.map((p) =>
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
  }, [filters.storeIds, baseList, isSearching]);

  // A single category is already named in the header ("‹ Sut mahsulotlari"),
  // so it isn't counted as a filter: opening a category used to show
  // "Filtrlar (1)" as if the shopper had set one.
  const activeFilterCount = countActiveFilters(filters.categoryIds.length === 1 ? { ...filters, categoryIds: [] } : filters);

  const categoryCounts = useMemo(
    () => new Map(Object.entries(categoryCountsRaw) as [ProductCategoryId, number][]),
    [categoryCountsRaw],
  );

  // Browsing categories: the first page of just those categories, with the
  // price and store filters applied by the server; more pages on scroll.
  const categoryIdsKey = filters.categoryIds.join(',');
  const pageFilterKey = `${filters.storeIds.join(',')}|${filters.minPrice ?? ''}|${filters.maxPrice ?? ''}`;
  const pageFilters = { storeIds: filters.storeIds, minPrice: filters.minPrice, maxPrice: filters.maxPrice };
  const pageRequest = useRef(0);
  useEffect(() => {
    const request = ++pageRequest.current;
    setLoadingMore(false);
    if (filters.categoryIds.length === 0) {
      setCategoryProducts([]);
      setCategoryTotal(0);
      setCategoryLoading(false);
      return;
    }
    setCategoryProducts([]);
    setCategoryLoading(true);
    if (query.trim().length < MIN_QUERY_LENGTH) setLoadError(false);
    api
      .getCategoryPage(filters.categoryIds, 0, PAGE_SIZE, pageFilters)
      .catch(() => {
        if (request === pageRequest.current) setLoadError(true);
        return { items: [], total: 0 };
      })
      .then((page) => {
        if (request !== pageRequest.current) return;
        setCategoryProducts(page.items);
        setCategoryTotal(page.total);
        setCategoryLoading(false);
      });
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [categoryIdsKey, pageFilterKey, retryTick]);

  const hasMore = !isSearching && filters.categoryIds.length > 0 && !categoryLoading && categoryProducts.length < categoryTotal;
  const loadMore = () => {
    if (!hasMore || loadingMore) return;
    const request = pageRequest.current;
    setLoadingMore(true);
    api
      .getCategoryPage(filters.categoryIds, categoryProducts.length, PAGE_SIZE, pageFilters)
      .then((page) => {
        if (request !== pageRequest.current) return;
        setCategoryProducts((prev) => {
          const seen = new Set(prev.map((p) => p.id));
          return [...prev, ...page.items.filter((p) => !seen.has(p.id))];
        });
        // an empty page means the list ended early (it changed meanwhile)
        if (page.items.length === 0) setCategoryTotal(categoryProducts.length);
      })
      .catch(() => {})
      .finally(() => request === pageRequest.current && setLoadingMore(false));
  };
  // Load the next page a little before the shopper reaches the end.
  useEffect(() => {
    const el = loadMoreRef.current;
    if (!el || !hasMore) return;
    const observer = new IntersectionObserver((entries) => entries.some((e) => e.isIntersecting) && loadMore(), {
      rootMargin: '800px 0px',
    });
    observer.observe(el);
    return () => observer.disconnect();
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [hasMore, loadingMore, categoryProducts.length]);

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
    } else if (onBackToHome && initialCategory && selectedCategory === initialCategory) {
      // Came straight into this category from the home screen — go back there.
      lastView = { query: '', filters: EMPTY_FILTERS };
      onBackToHome();
      return;
    } else {
      setFilters(EMPTY_FILTERS);
    }
    window.scrollTo(0, 0);
  };
  // Inside a category or a search Telegram's own header shows "Back"
  // instead of the close button; on the plain grid it is the close button again.
  useTelegramBackButton(goBack, showResults && active);

  // The animated "Guruch… Sut…" examples only make sense on the empty start
  // screen — inside a category they looked like something the user had typed.
  const typedPlaceholder = useTypewriter(t.search.examples, !showResults && query.length === 0 && !focused);
  const loading = isSearching ? searchLoading : categoryLoading;

  const visibleResults = useMemo(() => {
    let list = baseList.filter((p) => {
      if (filters.minPrice != null && (p.fromPrice == null || p.fromPrice < filters.minPrice)) return false;
      if (filters.maxPrice != null && (p.fromPrice == null || p.fromPrice > filters.maxPrice)) return false;
      if (filters.storeIds.length > 0) {
        const productStoreIds = p.storeIds ?? storePricesByProduct[p.id];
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
          <SearchIcon size={18} color="var(--color-muted)" style={{ flex: 'none' }} />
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
              style={{ position: 'absolute', left: 42, right: 12, top: 0, bottom: 0, display: 'flex', alignItems: 'center', pointerEvents: 'none', fontSize: 15, color: 'var(--color-muted)', whiteSpace: 'nowrap', overflow: 'hidden' }}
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
              style={{ display: 'flex', alignItems: 'center', gap: 4, minWidth: 0, flex: 1, height: 40, background: 'none', border: 'none', padding: 0, color: 'var(--color-ink)', fontWeight: 600, fontSize: 14, textAlign: 'left' }}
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
                background: activeFilterCount > 0 ? 'var(--color-primary-tint)' : 'var(--color-surface)',
                border: activeFilterCount > 0 ? '1px solid var(--color-primary)' : '1px solid var(--color-border)',
                color: activeFilterCount > 0 ? 'var(--color-primary)' : 'var(--color-ink)',
                padding: '0 14px',
                fontWeight: 600,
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
        <div style={{ flex: 1, padding: '8px 16px 20px', display: 'flex', flexDirection: 'column' }}>
          <h2 className="section-title" style={{ marginBottom: 10 }}>{t.search.categoriesTitle}</h2>
          <div style={{ display: 'grid', gridTemplateColumns: 'repeat(2, minmax(0, 1fr))', gap: 8 }}>
            {SHOPPER_CATEGORIES.map((c) => {
              const Icon = CATEGORY_ICONS[c.id];
              const count = categoryCounts.get(c.id);
              return (
                <button
                  key={c.id}
                  onClick={() => openCategory(c.id)}
                  className="card category-tile"
                >
                  <div className="icon-tile" style={{ width: 36, height: 36, borderRadius: 10, flex: 'none' }}>
                    <Icon size={18} strokeWidth={1.9} />
                  </div>
                  <div style={{ minWidth: 0 }}>
                    <div style={{ fontSize: 13, fontWeight: 600, lineHeight: 1.25, display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden' }}>{productCategoryLabel(c.id, language)}</div>
                    {count != null && <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 2 }}>{t.search.categoryCount(count)}</div>}
                  </div>
                </button>
              );
            })}
          </div>
        </div>
      ) : (
        <div style={{ flex: 1, padding: '8px 16px 20px', display: 'flex', flexDirection: 'column', gap: 8 }}>
          {loading && visibleResults.length === 0 &&
            Array.from({ length: 5 }).map((_, i) => (
              <div key={i} className="card result-row">
                <div className="skeleton" style={{ width: 64, height: 64, borderRadius: 12, flex: 'none' }} />
                <div style={{ flex: 1 }}>
                  <div className="skeleton" style={{ width: '70%', height: 13, borderRadius: 6 }} />
                  <div className="skeleton" style={{ width: '40%', height: 11, borderRadius: 6, marginTop: 8 }} />
                  <div className="skeleton" style={{ width: '50%', height: 13, borderRadius: 6, marginTop: 8 }} />
                </div>
                <div className="skeleton" style={{ width: 36, height: 36, borderRadius: '50%', flex: 'none' }} />
              </div>
            ))}
          {!loading && visibleResults.length === 0 && loadError && (
            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center', marginTop: 40, padding: '0 16px' }}>
              <div style={{ fontSize: 16, fontWeight: 700 }}>{t.search.loadError}</div>
              <button
                onClick={() => setRetryTick((n) => n + 1)}
                className="pill"
                style={{ marginTop: 14, height: 40, padding: '0 18px', fontWeight: 600, fontSize: 13, background: 'var(--color-primary)', border: 'none', color: 'var(--color-on-primary)' }}
              >
                {t.search.retry}
              </button>
            </div>
          )}
          {!loading && visibleResults.length === 0 && !loadError && (
            <div style={{ display: 'flex', flexDirection: 'column', alignItems: 'center', textAlign: 'center', marginTop: 40, padding: '0 16px' }}>
              <div style={{ width: 72, height: 72, borderRadius: '50%', background: 'var(--color-neutral-tile)', color: 'var(--color-muted)', display: 'flex', alignItems: 'center', justifyContent: 'center' }}>
                <SearchIcon size={28} />
              </div>
              <div style={{ fontSize: 16, fontWeight: 700, marginTop: 14 }}>{t.search.noResults}</div>
              <div style={{ fontSize: 13, color: 'var(--color-muted)', lineHeight: 1.5, marginTop: 6 }}>{t.search.noResultsHint}</div>
            </div>
          )}
          {!isSearching && visibleResults.length > 0 && (
            <div style={{ fontSize: 12, fontWeight: 500, color: 'var(--color-muted)', padding: '0 2px' }}>
              {t.search.categoryCount(Math.max(categoryTotal, visibleResults.length))} · {t.search.sortedCheapestFirst}
            </div>
          )}
          {visibleResults.map((p) => {
            const family = (p.variantCount ?? 1) > 1;
            const open = () => openProduct(p, isSearching ? 'search' : 'open');
            return (
              <div key={p.id} className="card result-row">
                <ProductImage src={p.imageUrl} alt={localizedProductName(p, language)} isApproximate={p.isApproximate} category={p.category} size={64} radius={12} onClick={open} corner={<PriceChangeCorner change={p.priceChange} compact />} />
                {/* The text opens the product: full name, price in every store, similar products. */}
                <div style={{ flex: 1, minWidth: 0 }} onClick={open}>
                  <div style={{ fontSize: 14, fontWeight: 500, lineHeight: 1.3, display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden' }}>{localizedProductName(p, language)}</div>
                  <div style={{ fontSize: 12, color: 'var(--color-muted)', marginTop: 3 }}>
                    {t.search.storesCount(p.storeCount)}
                    {family && <> · {t.product.flavourCount(p.variantCount!)}</>}
                    {p.inStock && p.priceChange && <> · <PriceChangeText change={p.priceChange} /></>}
                  </div>
                  <div style={{ marginTop: 4 }}>
                    <PriceLabel product={p} size={15} />
                  </div>
                </div>
                {family ? (
                  addButtonStyle() === 'plus' ? (
                    <button className="row-open-btn" onClick={open} aria-label={t.product.chooseFlavour}>
                      <ChevronRight size={20} />
                    </button>
                  ) : (
                    <button className="chip" style={{ flex: 'none', height: 40 }} onClick={open}>
                      {t.product.chooseFlavour}
                    </button>
                  )
                ) : (
                  <QuantityStepper product={p} size="sm" icon />
                )}
              </div>
            );
          })}
          {hasMore && (
            <div ref={loadMoreRef} style={{ display: 'flex', justifyContent: 'center', padding: '6px 0' }}>
              <button
                onClick={loadMore}
                className="pill"
                disabled={loadingMore}
                style={{ height: 40, padding: '0 18px', fontWeight: 600, fontSize: 13, background: 'var(--color-surface)', border: '1px solid var(--color-border)', color: 'var(--color-ink)' }}
              >
                {loadingMore ? '…' : t.search.showMore}
              </button>
            </div>
          )}
          {isSearching && searchHasMore && !searchLoading && (
            <div style={{ display: 'flex', justifyContent: 'center', padding: '6px 0' }}>
              <button
                onClick={loadMoreSearch}
                className="pill"
                disabled={searchLoadingMore}
                style={{ height: 40, padding: '0 18px', fontWeight: 600, fontSize: 13, background: 'var(--color-surface)', border: '1px solid var(--color-border)', color: 'var(--color-ink)' }}
              >
                {searchLoadingMore ? '…' : t.search.showMore}
              </button>
            </div>
          )}
          {visibleResults.length > 0 && !hasMore && !(isSearching && searchHasMore) && <PhotosFootnote style={{ marginTop: 2 }} />}
        </div>
      )}

      {filterSheetOpen && (
        <FilterSheet stores={stores} value={filters} onApply={setFilters} onClose={() => setFilterSheetOpen(false)} />
      )}
    </div>
  );
}
