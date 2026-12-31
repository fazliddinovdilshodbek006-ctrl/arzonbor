# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this is

Arzonbor — a grocery/goods price-comparison platform for Uzbekistan. Users browse products, see the cheapest store for each item across nearby stores, and build a cart, primarily through a Telegram Mini App. An admin back-office manages stores, the product catalog, and a manual price matrix.

npm workspaces monorepo:
- `apps/api` — Fastify + Prisma/PostgreSQL backend
- `apps/miniapp` — Telegram Mini App (React + Vite), the customer-facing client
- `apps/admin` — Back-office SPA (React + Vite + react-router), for managing stores/catalog/prices
- `packages/shared` — Types, region data, and design tokens shared by all three

## Commands

Run from the repo root (npm workspaces):

```bash
npm run dev:api               # apps/api dev server (tsx watch, port 4000)
npm run dev:miniapp           # apps/miniapp Vite dev server
npm run dev:admin             # apps/admin Vite dev server
npm run build                 # builds shared -> api -> miniapp -> admin, in that order
```

Per-workspace, run with `npm run <script> -w <workspace>` (e.g. `npm run build -w apps/api`), or `cd` into the workspace directory.

Database (apps/api):
```bash
docker compose -f apps/api/docker-compose.yml up -d   # local Postgres on port 5433
npm run prisma:generate -w apps/api
npm run prisma:migrate -w apps/api     # prisma migrate dev
npm run prisma:seed -w apps/api        # seeds regions, a few stores, products, prices
```

Tests: `npm test` (root) runs `packages/shared/test/*.test.ts` with Node's built-in test runner via `tsx --test` — Latin↔Cyrillic name rules and 100+ cross-script search queries. There is no lint tooling and no tests in the apps; don't invent commands for these — verify against each `package.json` if that changes.

Each app needs a `.env` (see `.env.example` in `apps/api`, `apps/miniapp`, `apps/admin`). The api's `.env.example` documents required vars: `DATABASE_URL`, `PORT`, `JWT_SECRET`, `TELEGRAM_BOT_TOKEN`, `ADMIN_EMAIL`/`ADMIN_PASSWORD`.

## Architecture

### Monorepo wiring

All three apps depend on `@arzonbor/shared` via the `*` workspace protocol — it is **not** prebuilt during dev (`main`/`types` in its `package.json` point straight at `src/index.ts`), so editing shared code is immediately visible to `tsx watch` / Vite without a rebuild step. `npm run build` at the root builds `shared` first specifically so the three consuming apps see compiled output when built for production.

`packages/shared/src` holds:
- `types.ts` — every DTO shape exchanged between api and the frontends (`RegionDto`/`RegionNode`, `StoreDto`, `ProductDto`/`ProductWithFromPriceDto`, `CartItemDto`, `AuthResponse`, `DashboardStatsDto`, etc.). When changing an API response shape, update the type here first — both frontends' `api.ts` import from it.
- `regions.ts` — the full Uzbekistan administrative region/district tree (`UZBEKISTAN_REGIONS`), plus `buildFlatRegions()` (used by `prisma/seed.ts` to seed the `Region` table) and `buildRegionTree()` (used by `GET /regions` to nest flat DB rows into a tree). This is the single source of truth for region/district names — don't duplicate region data elsewhere.
- `glossary.ts` + `translate.ts` — built-in Russian ↔ Uzbek grocery dictionary and brand list, and `translateProductName` (dictionary-only translation: brands are never translated, only written in the needed script; a word missing from the dictionary makes the result `null` instead of a guess). The owner's additions live in the `GlossaryTerm` / `Brand` tables (admin "Lug'at va brendlar" page) and win over the built-in lists. **When you change the built-in rules, dictionary or brand list, bump `NAMES_VERSION` in `script.ts`** — that is what makes the API rebuild every product's names (lazily, on the next search).
- Flavour cards: products sharing a `familyId` (`ProductFamily` table) show as one card; group only the same brand, exactly the same size, same type and about the same price (within ~25%). Every flavour stays its own product with its own prices.
- Search, flavour words (`searchFlavour.ts`, used by `GET /products/search`): a word that is only a product's flavour (its family's `variantLabel` or name words beyond the family name, "-li"/"-lik" words, the word before "ta'mli"/"ta'mi", after "со вкусом"/"с"; never "uchun"/"для", who it's for) doesn't make it a match unless another typed word names the product ("kartoshka" → potatoes, not Lay's; "Lays sarimsoqli" → Lay's with garlic). For fruit/vegetables, milk and meat, another section's product stays only when the word opens its name, or it is the dried/canned/spice or children's form. Runs on the loaded candidates only: no extra queries, no stored column.
- `script.ts` — Uzbek Latin ↔ Cyrillic conversion for product names (`buildProductNameForms`: Latin/Cyrillic forms, rough language, pack size, review reasons) plus the built-in exceptions list. `search.ts` folds every name into one loose Latin search key. Both the API name pipeline (`apps/api/src/names/pipeline.ts`) and the miniapp's Cyrillic UI (`apps/miniapp/src/i18n/cyrillic.ts`) use it.
- `tokens.ts` — shared design tokens (colors, radii, spacing, font). Both `miniapp` and `admin` have their own `tokens.css`, styled to match these values, rather than importing them directly (Vite CSS vs. TS token split — keep both in sync by hand when changing brand colors).

### API (`apps/api`)

Fastify app (`src/index.ts`) registers one route module per resource under `src/routes/` (`auth`, `regions`, `stores`, `products`, `prices`, `cart`, `stats`, `telegram`, `dictionary`), each exporting a `registerXRoutes(app)` function.

**Product names** (`src/names/pipeline.ts`): every product keeps the store's name untouched in `nameOriginal`; the pipeline fills `nameLatin` / `nameCyrillic` (Uzbek, translated from Russian where the dictionary allows), `nameRu`, `brand`, pack size, review flags and the search key. Rows with an old `namesVersion` (new imports, rule changes) are processed automatically before searches; `nameLocked` / `nameRuLocked` protect a person's corrections. `src/db.ts` exports a single shared `PrismaClient` instance (`prisma`) imported everywhere — don't instantiate a second client.

**Auth model**: two independent JWT "kinds" signed by the same secret (`src/auth/jwt.ts`):
- `{ kind: 'user', userId }` — Mini App end users, obtained via `POST /auth/telegram` (verifies Telegram WebApp `initData` HMAC per `src/auth/telegram.ts`) or `POST /auth/phone` (dev-only stub: any 6-digit OTP is accepted, no real SMS provider wired up).
- `{ kind: 'admin', email }` — back-office login via `POST /auth/admin`, checked against `ADMIN_EMAIL`/`ADMIN_PASSWORD` env vars (no admin table in the DB — MVP-only, plaintext env comparison per the comment in `.env.example`).

`src/auth/middleware.ts` provides `requireUser`/`requireAdmin` guards — call at the top of a route handler, they write the 401 response and return `null`/`false` themselves, so the handler should `if (!x) return;` and just keep going.

**Pricing abstraction** (`src/pricing/priceSource.ts`): `PriceSource` interface with `getPrices(productId)`. `DatabasePriceSource` (reads the `Price` table) is the only implementation. For speed, `GET /products/:id/prices` currently reads the `Price` table directly in one query (with store names); route it through the price source again when POS prices arrive. `PosPriceSource` is a deliberate stub (throws) for a planned direct POS-by-IP integration — `Store.priceSource` (`MANUAL`/`POS`) and `Store.posIp` already exist in the schema for this, but no POS protocol is implemented. When adding POS support, implement it behind this same interface and dispatch on `Store.priceSource`; don't special-case it in route handlers.

**Raw store files** (admin "Fayl yuklash", `auto: true`): `src/import/plan.ts` does the rows whose code is known, `src/import/autoPlan.ts` settles the new ones without a person: names in Uzbek (`storeName.ts` + `storeWords.ts`), sections from word rules and the catalogue itself (`sectionLearner.ts`, `kindData.ts`; unsure = `ANIQLANMAGAN`, never a guess), matching by brand + size + price (`autoMatch.ts`; another flavour = own product on the same card; a price 1.7x or more apart waits for a person). Produce and staples are compared by meaning: `PRODUCE_SYNONYMS` in `importData.ts` (ukrop = shivit, kinza = kashnich = oshko'k; only pairs that always mean one thing), till marks like "OV.", "FR.", "ZELEN", "MEVA" dropped, kg against piece/bunch never joined; a grade, origin or extra word apart, or an unbranded pair, goes to the review list (`kind: 'review'`). Sizes are compared in base units (`nameSizes`: "0,9 L" = "900 ml", "0,06 kg" = "60 g"; a litre against a kilo is only a review). A word written two ways (`MATCH_SPELLINGS`, or a one-letter slip on a non-brand word beside the same brand) and a card's name without its kind word ("Roziviy" / "Pamidor roziviy", when the word fits the card's section) go to the review list too, never straight to one card. A package said on one name only is no difference ("Coca-Cola 0,5 L" = "Coca-Cola, PET butilka 0,5 L"; `matchParts().packs`, `PACKAGE_NOUNS`); both names saying different packages (glass / can, "butilka" / "PET") go to the review list, never one card. A plain name matched as a flavour of a card that already has its plain product goes to the review list against that product, never a second plain card. A drink's size written with no unit ("Pepsi 1,5", "Coca-Cola 0,5 ж/б": a lone decimal 0.2–3.0 on a drink) is read as litres (`drinkSizes`); such a match joins straight away only when every word is the same and the price within 30%, otherwise it goes to the review list. Bare numbers on other goods ("Non 3500") are never sizes. A code a store listed twice whose price was dropped (ProductMerge 'instore') stands for the card it went into, followed through later merges (`src/import/mergedCodes.ts`): the file import and the prepared upload never open a new card for it. `apps/api/scripts/relink-candidates.ts` re-checks one store's lone cards with the same matcher (read-only). The page sends new rows in parts of 1000 (a Vercel request has 60 s); sending a part twice adds nothing.

**New stores**: a file that was cleaned and matched by hand goes in through the admin "Fayl yuklash" page as a prepared `.json` (`PreparedFileDto` in `types.ts`, written by `src/import/prepared.ts`): the store, linked prices, flavour cards, new products and master-base rows, in parts of 1000, safe to send again. `apps/api/scripts/prepare-store.ts` makes that file from a raw one, with lists to check by hand. Store files hold partners' names and prices and this repo is public: never commit them.

**Data model** (`prisma/schema.prisma`): `Region` (self-referential tree) → `Store` → `Price` ← `Product`; `User` → `CartItem` → `Product`. Notable constraints: `Price` is unique per `(productId, storeId)`; `CartItem` is unique per `(userId, productId)` (so "add to cart" is an upsert that sets quantity, not an increment).

### Frontends (`apps/miniapp`, `apps/admin`)

Both are plain Vite + React SPAs with hand-rolled state (no React Query/Redux) and a thin `src/api.ts` fetch wrapper: reads a bearer token from `localStorage` (different keys per app — `arzonbor_token` vs `arzonbor_admin_token`), attaches it as `Authorization: Bearer`, throws on non-2xx using the JSON body's `error` field. `VITE_API_URL` (default `http://localhost:4000`) points at the api.

**miniapp** (`apps/miniapp/src`): screen-based navigation via a hand-rolled `Screen` union in `App.tsx` (no router) — onboarding (`language` → `welcome` → `terms` → `location`) gated by `localStorage` flags, then a `main` state with bottom-tab navigation (`home`/`search`/`cart`/`orders`/`profile`) plus modal-style `login-phone`/`otp` screens layered on top. `state/AuthContext.tsx` and `state/CartContext.tsx` hold cross-screen state. `src/telegram.ts` wraps the Telegram WebApp JS SDK (loaded via `<script>` in `index.html`, not an npm package, so the runtime surface matches what Telegram actually ships) — `initTelegram()`, `useTelegramBackButton`, `useTelegramMainButton`, `requestTelegramLocation` for the native Telegram UI chrome and geolocation.

**admin** (`apps/admin/src`): standard `react-router-dom` routing (`App.tsx`) with a `ProtectedLayout` that redirects to `/login` when `AdminAuthContext`'s `isAuthenticated` is false. Pages under `src/pages/`: `Dashboard` (stats), `Stores`, `Catalog` (products), `PriceMatrix` (bulk price editing via `PUT /prices/matrix`).

Both apps' UI text is in Uzbek (Latin script) — match that when adding user-facing strings.

## Git workflow

- After each logically complete change (a route, a component, a schema migration,
  a bugfix), run `git add`, `git commit` with a short conventional message
  (e.g. `feat(api): add price matrix bulk update endpoint`), and
  `git push origin <current-branch>`.
- Do NOT ask for confirmation before committing/pushing — just do it.
- NEVER push directly to `main`. Work on a feature branch
  (e.g. `feat/<short-name>`, `fix/<short-name>`) cut from `main`, and open
  the PR **into `main`**; `main` only gets updated via PR, merged by hand.
  (`feat/telegram-bot` was the old working branch; it is fully merged into
  `main` and is no longer the PR target.)
- `main` is the production branch for all three Vercel projects
  (`arzonbor-api`, `arzonbor-miniapp`, `arzonbor-admin`).
  `arzonbor-api` builds from the repo root (root `vercel.json`);
  `arzonbor-miniapp` / `arzonbor-admin` must have Root Directory set to
  `apps/miniapp` / `apps/admin` so they use their own `vercel.json` — if they
  build from the root they pick up the API config and serve a bare "ok" page.
- Work branches under `tools/` (e.g. the photo helper's `tools/product-photos*`)
  never deploy to Vercel: each of the three `vercel.json` files has
  `git.deploymentEnabled: { "tools/**": false }`. On Dec 15 2026 that branch's
  automated commits built all three projects on every push and used up the
  free plan's 100 deployments a day, so merges into `main` didn't go live.
  Keep the rule in all three files.
- `arzonbor-miniapp` skips builds it doesn't need (`ignoreCommand` in
  `apps/miniapp/vercel.json` → `scripts/vercel-ignore-miniapp.mjs`): it builds
  only when `apps/miniapp/`, `packages/shared/` or the root package files
  change, and preview builds also skip photo-only changes. Each Mini App
  deployment carries every product photo (~145 MB); on Dec 23 2026 these
  filled the free plan's 10 GB Deployment Storage.
- NEVER run `git push --force` or rewrite history on any shared branch.
- If a migration (`prisma migrate dev`) is involved, commit the generated
  migration files together with the schema change in the same commit.
