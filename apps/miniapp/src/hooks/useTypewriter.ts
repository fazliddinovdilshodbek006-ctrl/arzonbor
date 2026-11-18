import { useEffect, useState } from 'react';

const TYPE_MS_PER_CHAR = 90;
const HOLD_MS = 1200;
const DELETE_MS_PER_CHAR = 70;

function usePrefersReducedMotion(): boolean {
  const [reduced, setReduced] = useState(
    () => typeof window !== 'undefined' && window.matchMedia?.('(prefers-reduced-motion: reduce)').matches,
  );
  useEffect(() => {
    const mq = window.matchMedia('(prefers-reduced-motion: reduce)');
    const onChange = () => setReduced(mq.matches);
    mq.addEventListener('change', onChange);
    return () => mq.removeEventListener('change', onChange);
  }, []);
  return reduced;
}

/**
 * Cycles through `words`, typing each in letter-by-letter, holding, then
 * deleting it before moving to the next — used for the search field's empty
 * placeholder (README: "genuine type-then-delete typewriter effect"). This
 * is purely a visual example hint: it is never the input's real value, so it
 * must never be submitted as a query and screen readers get a plain static
 * `placeholder`/`aria-label` string instead (wired up by the caller).
 * Pass `active: false` to freeze it (e.g. once the user starts typing).
 * Respects `prefers-reduced-motion`: shows the first example, statically.
 */
export function useTypewriter(words: string[], active: boolean): string {
  const [wordIndex, setWordIndex] = useState(0);
  const [charCount, setCharCount] = useState(0);
  const [phase, setPhase] = useState<'typing' | 'deleting'>('typing');
  const reducedMotion = usePrefersReducedMotion();

  useEffect(() => {
    if (!active || reducedMotion || words.length === 0) return;
    const word = words[wordIndex % words.length];

    if (phase === 'typing') {
      if (charCount < word.length) {
        const timer = setTimeout(() => setCharCount((c) => c + 1), TYPE_MS_PER_CHAR);
        return () => clearTimeout(timer);
      }
      const timer = setTimeout(() => setPhase('deleting'), HOLD_MS);
      return () => clearTimeout(timer);
    }

    // deleting
    if (charCount > 0) {
      const timer = setTimeout(() => setCharCount((c) => c - 1), DELETE_MS_PER_CHAR);
      return () => clearTimeout(timer);
    }
    setWordIndex((i) => (i + 1) % words.length);
    setPhase('typing');
  }, [active, reducedMotion, words, wordIndex, charCount, phase]);

  if (!active || words.length === 0) return '';
  if (reducedMotion) return words[0];
  return words[wordIndex % words.length].slice(0, charCount);
}
