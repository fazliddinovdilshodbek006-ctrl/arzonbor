import { lazy, Suspense } from 'react';
import type { StoreMapProps } from './StoreMap.js';

// The map library (Leaflet) is big and only needed on the stores screens, so
// it is downloaded the first time a map is shown, not when the app opens.
const StoreMapImpl = lazy(() => import('./StoreMap.js').then((m) => ({ default: m.StoreMap })));

export function StoreMap(props: StoreMapProps) {
  return (
    <Suspense
      fallback={<div className="skeleton" style={{ width: '100%', height: props.height, borderRadius: props.radius ?? 18 }} />}
    >
      <StoreMapImpl {...props} />
    </Suspense>
  );
}
