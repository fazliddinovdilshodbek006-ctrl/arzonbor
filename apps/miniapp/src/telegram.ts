import { useEffect, useRef } from 'react';

/**
 * Minimal typing over the official Telegram WebApp JS SDK
 * (loaded via <script src="https://telegram.org/js/telegram-web-app.js">
 * in index.html — see README's platform notes). We talk to
 * window.Telegram.WebApp directly rather than a wrapper npm package so the
 * exact runtime surface is always what Telegram actually ships.
 */
interface TelegramThemeParams {
  bg_color?: string;
  text_color?: string;
  hint_color?: string;
  button_color?: string;
  button_text_color?: string;
}

interface TelegramWebAppUser {
  id: number;
  first_name: string;
  last_name?: string;
  language_code?: string;
}

interface TelegramLocationManager {
  init(callback?: () => void): void;
  isInited: boolean;
  isLocationAvailable: boolean;
  getLocation(callback: (location: { latitude: number; longitude: number } | null) => void): void;
}

interface TelegramWebApp {
  ready(): void;
  expand(): void;
  version?: string;
  /** android, ios, tdesktop, macos, weba, webk... */
  platform?: string;
  /** Bot API 8.0+: true when the Mini App covers the whole screen. */
  isFullscreen?: boolean;
  /** Bot API 8.0+: space taken by the phone's bars / Telegram's own buttons, in px. */
  safeAreaInset?: { top: number; bottom: number; left: number; right: number };
  contentSafeAreaInset?: { top: number; bottom: number; left: number; right: number };
  requestFullscreen?(): void;
  exitFullscreen?(): void;
  isVersionAtLeast?(version: string): boolean;
  onEvent?(event: string, cb: () => void): void;
  initData: string;
  initDataUnsafe: { user?: TelegramWebAppUser; start_param?: string };
  themeParams: TelegramThemeParams;
  colorScheme: 'light' | 'dark';
  BackButton: {
    show(): void;
    hide(): void;
    onClick(cb: () => void): void;
    offClick(cb: () => void): void;
  };
  MainButton: {
    show(): void;
    hide(): void;
    setText(text: string): void;
    onClick(cb: () => void): void;
    offClick(cb: () => void): void;
    enable(): void;
    disable(): void;
  };
  LocationManager?: TelegramLocationManager;
  openLink?(url: string): void;
  openTelegramLink?(url: string): void;
  requestContact?(callback: (shared: boolean, response?: { status?: string; response?: string }) => void): void;
  HapticFeedback?: { impactOccurred(style: string): void };
  /** Bot API 6.1+: colours of Telegram's own header and the area behind the page. */
  setHeaderColor?(color: string): void;
  setBackgroundColor?(color: string): void;
  /** Bot API 7.7+: stops a downward swipe in a list from closing the app. */
  disableVerticalSwipes?(): void;
  /** Bot API 6.9+: asks the shopper to let the bot write to them. */
  requestWriteAccess?(callback?: (allowed: boolean) => void): void;
}

declare global {
  interface Window {
    Telegram?: { WebApp: TelegramWebApp };
  }
}

export function getTelegramWebApp(): TelegramWebApp | null {
  return typeof window !== 'undefined' ? window.Telegram?.WebApp ?? null : null;
}

export function initTelegram(): void {
  const webApp = getTelegramWebApp();
  if (!webApp) return;
  webApp.ready();
  webApp.expand();
  goFullscreen(webApp);
  keepClearOfNavBar(webApp);
  // Scrolling a long list down used to pull the whole app closed.
  if (webApp.disableVerticalSwipes && (!webApp.isVersionAtLeast || webApp.isVersionAtLeast('7.7'))) {
    webApp.disableVerticalSwipes();
  }
  syncTelegramColors();
}

/**
 * Paints Telegram's own top bar and backdrop in the app's colours, so the
 * black (or blue) Telegram header no longer sits on top of a light page.
 * Call after the theme changes.
 */
export function syncTelegramColors(): void {
  const webApp = getTelegramWebApp();
  if (!webApp || (webApp.isVersionAtLeast && !webApp.isVersionAtLeast('6.1'))) return;
  const css = getComputedStyle(document.documentElement);
  const surface = css.getPropertyValue('--color-surface').trim();
  const page = css.getPropertyValue('--color-page-bg').trim();
  try {
    if (surface.startsWith('#')) webApp.setHeaderColor?.(surface);
    if (page.startsWith('#')) webApp.setBackgroundColor?.(page);
  } catch {
    // older clients refuse custom colours; Telegram's own then stay
  }
}

/** A light tap the phone can feel (adding to the cart, picking a store). Silent outside Telegram. */
export function haptic(style: 'light' | 'medium' = 'light'): void {
  try {
    getTelegramWebApp()?.HapticFeedback?.impactOccurred(style);
  } catch {
    // not supported
  }
}

/**
 * On phones the app covers the whole screen, as it did when opened with
 * the "Ochish" button. Telegram then draws its own back/close and menu
 * buttons over the top of the page and the phone's bars cover the edges;
 * telegram-web-app.js reports how much space they take in the
 * --tg-safe-area-* and --tg-content-safe-area-* variables, and --safe-top /
 * --safe-bottom in tokens.css keep the header and tab bar clear of them.
 * Computers keep the normal window. Clients older than Bot API 8.0 skip it.
 */
function goFullscreen(webApp: TelegramWebApp): void {
  if (!webApp.requestFullscreen) return;
  if (webApp.isVersionAtLeast && !webApp.isVersionAtLeast('8.0')) return;
  if (webApp.platform !== 'android' && webApp.platform !== 'ios') return;
  if (webApp.isFullscreen) return;
  try {
    webApp.requestFullscreen();
  } catch {
    // refused: the normal expanded window stays
  }
}

/**
 * Full screen on Android draws the page under the phone's navigation bar
 * (the ||| O < buttons). Telegram is meant to report that bar's height, but
 * on some Android phones it reports 0, so lists and the tab bar ended up
 * under the buttons (seen on two Samsung phones, Jan 1 2027). When that
 * happens, keep 40 px clear instead (48 px looked squeezed; the tab bar
 * labels may sit a little into the bar's empty top edge). Phones that
 * report a real height, iPhones and computers are left alone.
 */
function keepClearOfNavBar(webApp: TelegramWebApp): void {
  const update = () => {
    const reported = (webApp.safeAreaInset?.bottom ?? 0) + (webApp.contentSafeAreaInset?.bottom ?? 0);
    const needsFallback = webApp.platform === 'android' && webApp.isFullscreen === true && reported <= 0;
    document.documentElement.style.setProperty('--safe-bottom-fallback', needsFallback ? '40px' : '0px');
  };
  update();
  webApp.onEvent?.('fullscreenChanged', update);
  webApp.onEvent?.('safeAreaChanged', update);
  webApp.onEvent?.('contentSafeAreaChanged', update);
}

/**
 * True inside the Telegram app, where Telegram's own back arrow (top left)
 * takes the user back. Screens then hide their own back arrow, so there is
 * only one. In a plain browser telegram-web-app.js still loads, but with no
 * initData, so the app's own arrow stays there.
 */
export function usesTelegramBackButton(): boolean {
  const webApp = getTelegramWebApp();
  if (!webApp || !webApp.initData) return false;
  return !webApp.isVersionAtLeast || webApp.isVersionAtLeast('6.1');
}

export function getTelegramUser(): TelegramWebAppUser | null {
  return getTelegramWebApp()?.initDataUnsafe.user ?? null;
}

export function getTelegramInitData(): string | null {
  const data = getTelegramWebApp()?.initData;
  return data && data.length > 0 ? data : null;
}

/**
 * Telegram's Back Button keeps every click handler that was ever attached,
 * so a sheet opened on top of a screen would fire both "close sheet" and
 * "leave screen" at once. Keep our own stack instead: one handler is bound
 * to Telegram, and it only runs whatever was opened last.
 */
const backStack: { current: () => void }[] = [];
let backDispatcherBound = false;

function runTopBackHandler(): void {
  backStack[backStack.length - 1]?.current();
}

/** Shows the native Back Button while `active`; the most recently opened screen or sheet gets the click. */
export function useTelegramBackButton(onBack: () => void, active: boolean): void {
  const handlerRef = useRef({ current: onBack });
  handlerRef.current.current = onBack;

  useEffect(() => {
    const webApp = getTelegramWebApp();
    if (!webApp || !active) return;
    const entry = handlerRef.current;
    backStack.push(entry);
    if (!backDispatcherBound) {
      webApp.BackButton.onClick(runTopBackHandler);
      backDispatcherBound = true;
    }
    webApp.BackButton.show();
    return () => {
      const i = backStack.lastIndexOf(entry);
      if (i !== -1) backStack.splice(i, 1);
      if (backStack.length === 0) webApp.BackButton.hide();
    };
  }, [active]);
}

/** Opens an outside link (maps, taxi apps) without closing the Mini App. */
export function openExternalLink(url: string): void {
  const webApp = getTelegramWebApp();
  if (webApp?.openLink) {
    webApp.openLink(url);
    return;
  }
  window.open(url, '_blank', 'noopener');
}

interface MainButtonOptions {
  text: string;
  onClick: () => void;
  disabled?: boolean;
  active: boolean;
}

/** Shows the native Main Button while `active`, wiring text/click/disabled. */
export function useTelegramMainButton({ text, onClick, disabled, active }: MainButtonOptions): void {
  useEffect(() => {
    const webApp = getTelegramWebApp();
    if (!webApp || !active) return;
    webApp.MainButton.setText(text);
    disabled ? webApp.MainButton.disable() : webApp.MainButton.enable();
    webApp.MainButton.show();
    webApp.MainButton.onClick(onClick);
    return () => {
      webApp.MainButton.offClick(onClick);
      webApp.MainButton.hide();
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [active, text, disabled, onClick]);
}

export function requestTelegramLocation(): Promise<{ latitude: number; longitude: number } | null> {
  return new Promise((resolve) => {
    const webApp = getTelegramWebApp();
    const lm = webApp?.LocationManager;
    if (lm) {
      const run = () => lm.getLocation((loc) => resolve(lm.isLocationAvailable ? loc : null));
      if (lm.isInited) run();
      else lm.init(run);
      return;
    }
    // LocationManager was only added in Bot API 8.0 — older Telegram clients
    // (and any regular browser) don't have it. Fall back to the standard
    // browser Geolocation API, which Telegram's in-app webview also supports.
    if (!navigator.geolocation) {
      resolve(null);
      return;
    }
    navigator.geolocation.getCurrentPosition(
      (pos) => resolve({ latitude: pos.coords.latitude, longitude: pos.coords.longitude }),
      () => resolve(null),
      { timeout: 10000 },
    );
  });
}

export type ContactRequestResult =
  | { status: 'shared'; signed: string | null }
  | { status: 'cancelled' }
  | { status: 'unsupported' };

/**
 * Opens Telegram's native "Share your phone number" dialog. The number comes
 * from the user's own Telegram account, so it can't be someone else's.
 * `signed` is Telegram's signed response, which the server verifies.
 */
export function requestTelegramContact(): Promise<ContactRequestResult> {
  return new Promise((resolve) => {
    const webApp = getTelegramWebApp();
    if (!webApp?.requestContact || !webApp.initData) {
      resolve({ status: 'unsupported' });
      return;
    }
    webApp.requestContact((shared, response) => {
      if (!shared) resolve({ status: 'cancelled' });
      else resolve({ status: 'shared', signed: response?.response ?? null });
    });
  });
}

/**
 * Opens Telegram's own "send to a chat" picker with the text ready, so the
 * shopper can send a list to family. Outside Telegram it uses the phone's
 * share sheet, or copies the text as a last resort. Returns false only when
 * nothing worked.
 */
export async function shareText(text: string, link = 'https://t.me/Arzon_bor_bot'): Promise<boolean> {
  const webApp = getTelegramWebApp();
  const url = `https://t.me/share/url?url=${encodeURIComponent(link)}&text=${encodeURIComponent(text)}`;
  if (webApp?.openTelegramLink) {
    webApp.openTelegramLink(url);
    return true;
  }
  try {
    if (navigator.share) {
      await navigator.share({ text: `${text}\n${link}` });
      return true;
    }
    await navigator.clipboard.writeText(`${text}\n${link}`);
    return true;
  } catch {
    return false;
  }
}

/** Link that opens the Mini App straight on one product (used when sharing a card). */
export function productLink(productId: string): string {
  return `https://t.me/Arzon_bor_bot?startapp=p_${productId}`;
}

/**
 * The product a shared link or a bot message asked to open: `startapp=p_<id>`
 * from a t.me link, or `?product=<id>` from the bot's button. Read once.
 */
export function takeStartProductId(): string | null {
  const fromLink = getTelegramWebApp()?.initDataUnsafe.start_param;
  if (fromLink?.startsWith('p_')) return fromLink.slice(2);
  try {
    const fromUrl = new URLSearchParams(window.location.search).get('product');
    if (fromUrl) return fromUrl;
  } catch {
    // no URL search params
  }
  return null;
}

/** Asks Telegram to let the bot message the shopper (needed for price alerts). Resolves true when allowed or not needed. */
export function requestBotWriteAccess(): Promise<boolean> {
  const webApp = getTelegramWebApp();
  if (!webApp?.requestWriteAccess || (webApp.isVersionAtLeast && !webApp.isVersionAtLeast('6.9'))) return Promise.resolve(true);
  return new Promise((resolve) => {
    try {
      webApp.requestWriteAccess!((allowed) => resolve(allowed));
    } catch {
      resolve(true);
    }
  });
}

/** Opens a t.me link: inside Telegram without leaving the app, elsewhere in a new tab. */
export function openTelegramChat(url: string): void {
  const webApp = getTelegramWebApp();
  if (webApp?.openTelegramLink) {
    webApp.openTelegramLink(url);
    return;
  }
  window.open(url, '_blank', 'noopener');
}
