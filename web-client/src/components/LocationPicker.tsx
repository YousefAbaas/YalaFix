import React, { useEffect, useRef } from 'react';
import L from 'leaflet';
import 'leaflet/dist/leaflet.css';
import { LocateFixed, Minus, Plus } from 'lucide-react';
import { useI18n } from '../i18n';

export interface LatLngPoint {
  lat: number;
  lng: number;
}

const FALLBACK_CENTER: LatLngPoint = { lat: 34.7324, lng: 36.7137 }; // Homs

// Static pin icon created once and reused across updates (no user input in HTML).
let cachedPinIcon: L.DivIcon | null = null;
function getPinIcon(): L.DivIcon {
  if (!cachedPinIcon) {
    cachedPinIcon = L.divIcon({
      className: '',
      html: `<svg width="40" height="48" viewBox="0 0 24 28" fill="none" xmlns="http://www.w3.org/2000/svg" style="filter: drop-shadow(0 3px 4px rgba(0,0,0,0.35));">
        <path d="M12 0C6.477 0 2 4.477 2 10C2 17.5 12 28 12 28C12 28 22 17.5 22 10C22 4.477 17.523 0 12 0Z" fill="#EA4335"/>
        <circle cx="12" cy="10" r="4" fill="#FFFFFF"/>
      </svg>`,
      iconSize: [40, 48],
      iconAnchor: [20, 48],
    });
  }
  return cachedPinIcon;
}

export const LocationPicker: React.FC<{
  value: LatLngPoint | null;
  onChange: (point: LatLngPoint) => void;
  onLocate?: () => void;
  locating?: boolean;
  height?: number;
}> = ({ value, onChange, onLocate, locating = false, height = 280 }) => {
  const { t, isRtl } = useI18n();
  const containerRef = useRef<HTMLDivElement | null>(null);
  const mapRef = useRef<L.Map | null>(null);
  const markerRef = useRef<L.Marker | null>(null);
  const onChangeRef = useRef(onChange);
  const initialValueRef = useRef(value);
  useEffect(() => {
    onChangeRef.current = onChange;
  });

  useEffect(() => {
    if (!containerRef.current || mapRef.current) return;

    const initialValue = initialValueRef.current;
    const initialCenter = initialValue ?? FALLBACK_CENTER;
    const map = L.map(containerRef.current, {
      center: [initialCenter.lat, initialCenter.lng],
      zoom: initialValue ? 16 : 13,
      minZoom: 3,
      maxZoom: 19,
      zoomControl: false,
      attributionControl: true,
    });

    L.tileLayer('https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png', {
      subdomains: 'abcd',
      attribution: '© OpenStreetMap contributors © CARTO',
      maxZoom: 19,
    }).addTo(map);

    map.on('click', (e: L.LeafletMouseEvent) => {
      onChangeRef.current({ lat: e.latlng.lat, lng: e.latlng.lng });
    });

    mapRef.current = map;

    return () => {
      map.remove();
      mapRef.current = null;
      markerRef.current = null;
    };
  }, []);

  useEffect(() => {
    const map = mapRef.current;
    if (!map) return;

    if (!value) {
      if (markerRef.current) {
        markerRef.current.remove();
        markerRef.current = null;
      }
      return;
    }

    if (markerRef.current) {
      markerRef.current.setLatLng([value.lat, value.lng]);
    } else {
      markerRef.current = L.marker([value.lat, value.lng], { icon: getPinIcon() }).addTo(map);
    }

    const prefersReduced =
      typeof window !== 'undefined' &&
      window.matchMedia?.('(prefers-reduced-motion: reduce)').matches;
    const currentZoom = map.getZoom();
    if (currentZoom < 16) {
      map.setView([value.lat, value.lng], 16, { animate: !prefersReduced });
    } else {
      map.panTo([value.lat, value.lng], { animate: !prefersReduced });
    }
  }, [value]);

  const zoom = (delta: number) => {
    const map = mapRef.current;
    if (!map) return;
    map.setZoom(Math.min(19, Math.max(3, map.getZoom() + delta)));
  };

  return (
    <div
      className="relative w-full overflow-hidden rounded-[16px] border border-[#E2E8F0]"
      style={{ height }}
      aria-label={t('location')}
    >
      <div ref={containerRef} className="h-full w-full" />
      <div className="pointer-events-auto absolute end-2.5 top-2.5 z-[400] flex flex-col gap-2">
        <button
          type="button"
          onClick={() => zoom(1)}
          aria-label={t('zoomIn')}
          className="flex h-11 w-11 items-center justify-center rounded-full bg-white text-[#475569] shadow-md transition-colors hover:bg-slate-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#254A9B]"
        >
          <Plus size={20} aria-hidden="true" />
        </button>
        <button
          type="button"
          onClick={() => zoom(-1)}
          aria-label={t('zoomOut')}
          className="flex h-11 w-11 items-center justify-center rounded-full bg-white text-[#475569] shadow-md transition-colors hover:bg-slate-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#254A9B]"
        >
          <Minus size={20} aria-hidden="true" />
        </button>
        {onLocate && (
          <button
            type="button"
            disabled={locating}
            onClick={onLocate}
            aria-label={t('useCurrentLocation')}
            className="flex h-11 w-11 items-center justify-center rounded-full bg-white text-[#475569] shadow-md transition-colors hover:bg-slate-50 focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#254A9B] disabled:opacity-60"
          >
            <LocateFixed
              size={20}
              className={locating ? 'animate-pulse text-[#254A9B]' : undefined}
              aria-hidden="true"
            />
          </button>
        )}
      </div>
      <span className="sr-only" aria-live="polite">
        {value
          ? isRtl
            ? `تم تحديد الموقع عند خط العرض ${value.lat.toFixed(4)} وخط الطول ${value.lng.toFixed(4)}`
            : `Location selected at latitude ${value.lat.toFixed(4)}, longitude ${value.lng.toFixed(4)}`
          : ''}
      </span>
    </div>
  );
};
