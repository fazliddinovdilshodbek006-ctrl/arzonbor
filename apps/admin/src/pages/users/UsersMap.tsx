import { useEffect, useRef } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';

interface Props {
  users: { lat: number; lng: number; count: number }[];
  stores: { id: string; name: string; lat: number | null; lng: number | null }[];
  height?: number;
}

const esc = (t: string) => t.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

/** Where users opened the app from (rounded to ~100 m) in blue, stores in green. */
export default function UsersMap({ users, stores, height = 320 }: Props) {
  const box = useRef<HTMLDivElement>(null);
  useEffect(() => {
    if (!box.current) return;
    const map = L.map(box.current, { zoomControl: true, attributionControl: true });
    L.tileLayer('https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png', {
      maxZoom: 18,
      attribution: '© OpenStreetMap',
    }).addTo(map);
    const pts: L.LatLngExpression[] = [];
    for (const s of stores) {
      if (s.lat == null || s.lng == null) continue;
      pts.push([s.lat, s.lng]);
      L.circleMarker([s.lat, s.lng], { radius: 7, color: '#0F7C55', weight: 2, fillColor: '#149E6B', fillOpacity: 0.9 })
        .bindTooltip(esc(s.name))
        .addTo(map);
    }
    for (const u of users) {
      pts.push([u.lat, u.lng]);
      L.circleMarker([u.lat, u.lng], {
        radius: Math.min(14, 5 + u.count * 1.5),
        color: '#2563EB',
        weight: 1,
        fillColor: '#3B82F6',
        fillOpacity: 0.45,
      })
        .bindTooltip(u.count > 1 ? `${u.count} ta foydalanuvchi` : '1 ta foydalanuvchi')
        .addTo(map);
    }
    if (pts.length) map.fitBounds(L.latLngBounds(pts), { padding: [24, 24], maxZoom: 15 });
    else map.setView([41.0, 71.67], 12); // Namangan
    return () => {
      map.remove();
    };
  }, [users, stores]);
  return <div ref={box} style={{ height, borderRadius: 14, overflow: 'hidden' }} />;
}
