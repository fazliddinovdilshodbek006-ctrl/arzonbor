import { useEffect, useRef } from 'react';
import { load } from '@2gis/mapgl';
import type { Map as MapGLMap } from '@2gis/mapgl/types';
import type { StoreDto } from '@arzonbor/shared';

const API_KEY = import.meta.env.VITE_2GIS_MAP_API_KEY as string | undefined;
/** Tashkent — used only until we have a real user location to center on. */
const DEFAULT_CENTER: [number, number] = [69.2401, 41.2995];

export function StoreMap({ stores }: { stores: StoreDto[] }) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<MapGLMap | null>(null);

  useEffect(() => {
    if (!API_KEY || !containerRef.current) return;
    let cancelled = false;

    load().then((mapglAPI) => {
      if (cancelled || !containerRef.current) return;
      const withCoords = stores.filter((s) => s.lat != null && s.lng != null);
      const center = withCoords[0] ? ([withCoords[0].lng, withCoords[0].lat] as [number, number]) : DEFAULT_CENTER;

      const map = new mapglAPI.Map(containerRef.current, {
        center,
        zoom: 12,
        key: API_KEY,
      });
      mapRef.current = map;

      withCoords.forEach((s) => {
        new mapglAPI.Marker(map, { coordinates: [s.lng as number, s.lat as number] });
      });
    });

    return () => {
      cancelled = true;
      mapRef.current?.destroy();
      mapRef.current = null;
    };
  }, [stores]);

  if (!API_KEY) return null;

  return <div ref={containerRef} style={{ width: '100%', height: 220, borderRadius: 18, overflow: 'hidden' }} />;
}
