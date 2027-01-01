import { createContext, useContext, useState, type ReactNode } from 'react';
import { requestTelegramLocation } from '../telegram.js';
import { track, trackLocation } from '../track.js';

let deniedTracked = false;

export interface Coords {
  lat: number;
  lng: number;
}

type Status = 'idle' | 'checking' | 'granted' | 'unavailable';

interface LocationContextValue {
  coords: Coords | null;
  status: Status;
  refresh: () => Promise<Coords | null>;
}

const STORAGE_KEY = 'arzonbor_location';
const LocationContext = createContext<LocationContextValue | null>(null);

function readStored(): Coords | null {
  try {
    const raw = localStorage.getItem(STORAGE_KEY);
    return raw ? (JSON.parse(raw) as Coords) : null;
  } catch {
    return null;
  }
}

export function LocationProvider({ children }: { children: ReactNode }) {
  const [coords, setCoords] = useState<Coords | null>(readStored);
  const [status, setStatus] = useState<Status>('idle');

  const refresh = async (): Promise<Coords | null> => {
    setStatus('checking');
    const location = await requestTelegramLocation();
    if (location) {
      const next = { lat: location.latitude, lng: location.longitude };
      setCoords(next);
      localStorage.setItem(STORAGE_KEY, JSON.stringify(next));
      setStatus('granted');
      trackLocation(next.lat, next.lng);
      return next;
    }
    setStatus('unavailable');
    if (!deniedTracked) {
      deniedTracked = true;
      track('location_denied');
    }
    return null;
  };

  return <LocationContext.Provider value={{ coords, status, refresh }}>{children}</LocationContext.Provider>;
}

export function useLocation(): LocationContextValue {
  const ctx = useContext(LocationContext);
  if (!ctx) throw new Error('useLocation must be used within a LocationProvider');
  return ctx;
}

/** Great-circle distance in kilometers between two coordinates. */
export function distanceKm(a: Coords, b: Coords): number {
  const R = 6371;
  const dLat = ((b.lat - a.lat) * Math.PI) / 180;
  const dLng = ((b.lng - a.lng) * Math.PI) / 180;
  const lat1 = (a.lat * Math.PI) / 180;
  const lat2 = (b.lat * Math.PI) / 180;
  const h = Math.sin(dLat / 2) ** 2 + Math.cos(lat1) * Math.cos(lat2) * Math.sin(dLng / 2) ** 2;
  return 2 * R * Math.asin(Math.sqrt(h));
}
