import { useEffect } from 'react';

/** Jumps the window back to the top whenever any of `deps` changes — there is no
 * router here, so screens swap via plain state, and the browser has no reason
 * to reset scroll position on its own. */
export function useScrollReset(deps: unknown[]): void {
  // eslint-disable-next-line react-hooks/exhaustive-deps
  useEffect(() => {
    window.scrollTo(0, 0);
    document.documentElement.scrollTop = 0;
    document.body.scrollTop = 0;
  }, deps);
}
