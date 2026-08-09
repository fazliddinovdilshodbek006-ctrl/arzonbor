import { useEffect, useRef } from 'react';
import { load } from '@2gis/mapgl';
import type { HtmlMarker, Map as MapGLMap } from '@2gis/mapgl/types';
import type { StoreDto } from '@arzonbor/shared';

const API_KEY = import.meta.env.VITE_2GIS_MAP_API_KEY as string | undefined;

interface StoreMapProps {
  stores: StoreDto[];
  /** [lng, lat] to center on — the selected city/region, not a hardcoded default. */
  center: [number, number];
  /** Map container height in px. Must be a measured pixel value (not a
   * percentage/flex-fill) — the map library's own internal layout relies on
   * `height: 100%` chains, which only resolve reliably against a container
   * with a genuinely definite (not flex-computed) height. */
  height: number;
  radius?: number;
}

function pinHtml(name: string): string {
  const safeName = name.replace(/</g, '&lt;').replace(/>/g, '&gt;');
  return `
    <div style="display:flex;flex-direction:column;align-items:center;transform:translateY(-100%);">
      <div style="background:#149E6B;color:#fff;font:800 11px/1.2 'Nunito',-apple-system,sans-serif;padding:6px 10px;border-radius:999px;white-space:nowrap;box-shadow:0 2px 8px rgba(0,0,0,0.25);border:2px solid #fff;">
        ${safeName}
      </div>
      <div style="width:0;height:0;border-left:6px solid transparent;border-right:6px solid transparent;border-top:7px solid #149E6B;margin-top:-1px;"></div>
    </div>
  `;
}

export function StoreMap({ stores, center, height, radius = 18 }: StoreMapProps) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<MapGLMap | null>(null);
  const markersRef = useRef<HtmlMarker[]>([]);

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

      markersRef.current = stores
        .filter((s) => s.lat != null && s.lng != null)
        .map(
          (s) =>
            new mapglAPI.HtmlMarker(map, {
              coordinates: [s.lng as number, s.lat as number],
              html: pinHtml(s.name),
              anchor: [0, 0],
            }),
        );
    });

    return () => {
      cancelled = true;
      markersRef.current.forEach((m) => m.destroy());
      markersRef.current = [];
      mapRef.current?.destroy();
      mapRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [stores, center[0], center[1]]);

  if (!API_KEY) return null;

  return <div ref={containerRef} style={{ width: '100%', height, borderRadius: radius, overflow: 'hidden' }} />;
}
