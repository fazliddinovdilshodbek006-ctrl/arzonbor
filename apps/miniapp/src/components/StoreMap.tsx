import { useEffect, useRef } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import type { StoreDto } from '@arzonbor/shared';

export interface StoreMapProps {
  stores: StoreDto[];
  /** [lng, lat] to center on when there are no stores/user to fit — the selected city/region. */
  center: [number, number];
  /** Map container height in px (measured by the parent). */
  height: number;
  radius?: number;
  /** The user's position, shown as a blue dot. */
  userCoords?: { lat: number; lng: number } | null;
  /** Store ids to highlight (e.g. the cheapest one for the current cart). */
  highlightStoreId?: string | null;
  onSelectStore?: (store: StoreDto) => void;
  /** Small inline map: tighter edges so both pins stay in view. */
  compact?: boolean;
}

function escapeHtml(text: string): string {
  return text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

function pinIcon(name: string, highlighted: boolean): L.DivIcon {
  const bg = highlighted ? '#F5B93C' : '#2F6B4F';
  const fg = highlighted ? '#4A3200' : '#fff';
  return L.divIcon({
    className: 'store-pin',
    iconSize: [0, 0],
    html: `
      <div style="position:absolute;left:0;top:0;transform:translate(-50%,-100%);display:flex;flex-direction:column;align-items:center;cursor:pointer;">
        <div style="background:${bg};color:${fg};font:800 12px/1.2 'Nunito',-apple-system,sans-serif;padding:7px 11px;border-radius:999px;white-space:nowrap;box-shadow:0 2px 8px rgba(0,0,0,0.25);border:2px solid #fff;">
          ${escapeHtml(name)}
        </div>
        <div style="width:0;height:0;border-left:6px solid transparent;border-right:6px solid transparent;border-top:7px solid ${bg};margin-top:-1px;"></div>
      </div>`,
  });
}

/**
 * Store map on OpenStreetMap tiles via Leaflet — free and needs no API key
 * (the earlier 2GIS MapGL map stopped working once its key was rejected).
 * Tapping a pin calls `onSelectStore`.
 */
export function StoreMap({ stores, center, height, radius = 18, userCoords, highlightStoreId, onSelectStore, compact = false }: StoreMapProps) {
  const containerRef = useRef<HTMLDivElement>(null);
  const mapRef = useRef<L.Map | null>(null);
  const layerRef = useRef<L.LayerGroup | null>(null);
  const onSelectRef = useRef(onSelectStore);
  onSelectRef.current = onSelectStore;

  // Create the map once.
  useEffect(() => {
    if (!containerRef.current) return;
    const map = L.map(containerRef.current, { zoomControl: true, attributionControl: true }).setView([center[1], center[0]], 13);
    L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
      maxZoom: 19,
      attribution: '&copy; OpenStreetMap',
    }).addTo(map);
    map.attributionControl.setPrefix(false);
    layerRef.current = L.layerGroup().addTo(map);
    mapRef.current = map;
    return () => {
      map.remove();
      mapRef.current = null;
      layerRef.current = null;
    };
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, []);

  // Keep tiles filling the box when the measured height changes.
  useEffect(() => {
    mapRef.current?.invalidateSize();
  }, [height]);

  // Pins + framing.
  useEffect(() => {
    const map = mapRef.current;
    const layer = layerRef.current;
    if (!map || !layer) return;
    // Inside a sheet that is still animating in, Leaflet may have read a stale size.
    map.invalidateSize();
    layer.clearLayers();

    const points: L.LatLngExpression[] = [];
    for (const s of stores) {
      if (s.lat == null || s.lng == null) continue;
      const marker = L.marker([s.lat, s.lng], { icon: pinIcon(s.name, s.id === highlightStoreId), keyboard: false });
      marker.on('click', () => onSelectRef.current?.(s));
      marker.addTo(layer);
      points.push([s.lat, s.lng]);
    }
    if (userCoords) {
      L.circleMarker([userCoords.lat, userCoords.lng], {
        radius: 8,
        color: '#fff',
        weight: 3,
        fillColor: '#2D7FF9',
        fillOpacity: 1,
      }).addTo(layer);
      points.push([userCoords.lat, userCoords.lng]);
    }

    // Pins sit above their point, so leave more room at the top than at the bottom.
    if (points.length >= 2) {
      map.fitBounds(L.latLngBounds(points), compact
        ? { paddingTopLeft: [28, 48], paddingBottomRight: [28, 18], maxZoom: 16 }
        : { paddingTopLeft: [56, 80], paddingBottomRight: [56, 40], maxZoom: 16 });
    }
    else if (points.length === 1) map.setView(points[0], 15);
    else map.setView([center[1], center[0]], 13);
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [stores, userCoords?.lat, userCoords?.lng, highlightStoreId, center[0], center[1]]);

  return <div ref={containerRef} style={{ width: '100%', height, borderRadius: radius, overflow: 'hidden', zIndex: 0, position: 'relative' }} />;
}
