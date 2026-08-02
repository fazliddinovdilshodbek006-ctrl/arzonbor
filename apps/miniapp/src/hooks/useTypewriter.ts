import { useEffect, useState } from 'react';

const TYPE_MS_PER_CHAR = 90;
const HOLD_MS = 1200;
const DELETE_MS_PER_CHAR = 70;

/**
 * Cycles through `words`, typing each in letter-by-letter, holding, then
 * deleting it before moving to the next — used for the search field's empty
 * placeholder (README: "genuine type-then-delete typewriter effect").
 * Pass `active: false` to freeze it (e.g. once the user starts typing).
 */
export function useTypewriter(words: string[], active: boolean): string {
  const [wordIndex, setWordIndex] = useState(0);
  const [charCount, setCharCount] = useState(0);
  const [phase, setPhase] = useState<'typing' | 'deleting'>('typing');

  useEffect(() => {
    if (!active || words.length === 0) return;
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
  }, [active, words, wordIndex, charCount, phase]);

  if (!active || words.length === 0) return '';
  return words[wordIndex % words.length].slice(0, charCount);
}
