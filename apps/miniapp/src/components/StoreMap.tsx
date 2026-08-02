import { forwardRef, useEffect, useImperativeHandle, useRef } from 'react';
import { load } from '@2gis/mapgl';
import type { Map as MapGLMap } from '@2gis/mapgl/types';
import type { StoreDto } from '@arzonbor/shared';

const API_KEY = import.meta.env.VITE_2GIS_MAP_API_KEY as string | undefined;

export interface StoreMapHandle {
  flyTo: (coords: [number, number]) => void;
}

interface StoreMapProps {
  stores: StoreDto[];
  /** [lng, lat] to center on — the selected city/region, not a hardcoded default. */
  center: [number, number];
}

export const StoreMap = forwardRef<StoreMapHandle, StoreMapProps>(function StoreMap({ stores, center }, ref) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<MapGLMap | null>(null);

  useImperativeHandle(ref, () => ({
    flyTo: (coords) => {
      mapRef.current?.setCenter(coords);
      mapRef.current?.setZoom(15);
    },
  }));

  useEffect(() => {
    if (!API_KEY || !containerRef.current) return;
    let cancelled = false;

    load().then((mapglAPI) => {
      if (cancelled || !containerRef.current) return;

      const map = new mapglAPI.Map(containerRef.current, {
        center,
        zoom: 12,
        key: API_KEY,
      });
      mapRef.current = map;

      stores
        .filter((s) => s.lat != null && s.lng != null)
        .forEach((s) => {
          new mapglAPI.Marker(map, { coordinates: [s.lng as number, s.lat as number] });
        });
    });

    return () => {
      cancelled = true;
      mapRef.current?.destroy();
      mapRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [stores, center[0], center[1]]);

  if (!API_KEY) return null;

  return <div ref={containerRef} style={{ width: '100%', height: 220, borderRadius: 18, overflow: 'hidden' }} />;
});
