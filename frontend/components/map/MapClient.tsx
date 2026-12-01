'use client';

import { useEffect, useState } from 'react';
import { Circle, CircleMarker, MapContainer, Marker, Polyline, TileLayer, Tooltip, useMap, useMapEvents } from 'react-leaflet';
import L from 'leaflet';
import { DANANG_CENTER, type Coordinates, type DrivingRoute, type MapLayer, type MapPlace } from '@/lib/map-navigation';

export interface MapClientProps {
  locations: MapPlace[];
  selectedId: number | null;
  onSelect: (id: number) => void;
  zoomLevel: number;
  onZoomChange?: (zoom: number) => void;
  radius?: number;
  userPosition?: Coordinates | null;
  mapLayer?: MapLayer;
  route?: DrivingRoute | null;
  routeOrigin?: Coordinates;
  routeDestination?: MapPlace | null;
  resetViewSignal?: number;
  interactivePick?: boolean;
  onLocationPick?: (lat: number, lng: number) => void;
}

function MapResizeHandler() {
  const map = useMap();
  useEffect(() => {
    const resize = () => map.invalidateSize({ pan: false });
    const timer = window.setTimeout(resize, 200);
    // Cập nhật cả khi sidebar, breakpoint hoặc kích thước khung thay đổi.
    const observer = new ResizeObserver(resize);
    observer.observe(map.getContainer());
    return () => {
      window.clearTimeout(timer);
      observer.disconnect();
    };
  }, [map]);
  return null;
}

function MapCamera({
  selectedId,
  locations,
  userPosition,
  zoomLevel,
  onZoomChange,
  route,
  resetViewSignal,
  interactivePick,
  onLocationPick,
}: MapClientProps) {
  const map = useMapEvents({
    zoomend: () => onZoomChange?.(map.getZoom()),
    click: (e) => {
      if (interactivePick && onLocationPick) {
        onLocationPick(
          Number(e.latlng.lat.toFixed(6)),
          Number(e.latlng.lng.toFixed(6)),
        );
      }
    },
  });
  const selected = locations.find(location => location.id === selectedId);
  const lat = selected?.lat;
  const lng = selected?.lng;

  useEffect(() => {
    if (map.getZoom() !== zoomLevel) map.setZoom(zoomLevel);
  }, [map, zoomLevel]);

  useEffect(() => {
    if (
      lat !== undefined &&
      lng !== undefined &&
      Number.isFinite(lat) &&
      Number.isFinite(lng) &&
      lat >= -90 &&
      lat <= 90 &&
      lng >= -180 &&
      lng <= 180
    ) {
      map.flyTo([lat, lng], Math.max(map.getZoom(), 15), { duration: 0.7 });
    }
  }, [map, lat, lng]);

  useEffect(() => {
    if (userPosition) map.flyTo(userPosition, 15, { duration: 1 });
  }, [map, userPosition]);

  useEffect(() => {
    if (!resetViewSignal) return;
    map.flyTo(userPosition ?? DANANG_CENTER, 13, { duration: 0.9 });
  }, [map, resetViewSignal, userPosition]);

  useEffect(() => {
    if (!route) return;
    const fitRoute = () => {
      map.stop();
      map.fitBounds(L.latLngBounds(route.coordinates), {
        paddingTopLeft: [35, 180], paddingBottomRight: [60, 70], maxZoom: 16,
      });
    };
    fitRoute();
    map.on('resize', fitRoute);
    return () => { map.off('resize', fitRoute); };
  }, [map, route]);
  return null;
}

function BaseLayer({ layer }: { layer: MapLayer }) {
  const [failed, setFailed] = useState(false);
  const [attempt, setAttempt] = useState(0);
  const [useFallback, setUseFallback] = useState(false);
  // CARTO yêu cầu khóa cho raster tiles; khi thiếu khóa dùng đường phố Esri.
  const cartoKey = process.env.NEXT_PUBLIC_CARTO_API_KEY?.trim();
  const useCarto = layer === 'street' && Boolean(cartoKey) && !useFallback;
  return (
    <>
      <TileLayer
        key={`${layer}-${useCarto}-${attempt}`}
        url={useCarto
          ? `https://{s}.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}{r}.png?key=${encodeURIComponent(cartoKey!)}`
          : `https://server.arcgisonline.com/ArcGIS/rest/services/${layer === 'street' ? 'World_Street_Map' : 'World_Imagery'}/MapServer/tile/{z}/{y}/{x}`}
        subdomains={['a', 'b', 'c', 'd']}
        attribution={useCarto
          ? '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a> &copy; <a href="https://carto.com/attributions">CARTO</a>'
          : 'Tiles &copy; Esri &mdash; Source: Esri, Maxar, Earthstar Geographics, and the GIS User Community'}
        maxZoom={19}
        maxNativeZoom={useCarto ? 19 : 18}
        eventHandlers={{ tileerror: () => { if (useCarto) setUseFallback(true); else setFailed(true); } }}
      />
      {failed && (
        <div role="status" className="absolute bottom-12 left-3 right-16 z-[1000] rounded-xl border border-[#E87B39]/40 bg-[#06151C]/92 backdrop-blur-xl px-3.5 py-2.5 text-xs text-[#FFFDF5] shadow-xl sm:right-auto sm:max-w-72">
          Một số ô bản đồ chưa tải được. Kiểm tra kết nối hoặc đổi lớp bản đồ.
          <button type="button" className="ml-2 font-bold text-[#E6D9B7] underline hover:text-[#FFFDF5]" onClick={() => { setFailed(false); setAttempt(value => value + 1); }}>Tải lại</button>
        </div>
      )}
    </>
  );
}

function createPlaceIcon(place: MapPlace, selected: boolean) {
  const colors = {
    luutru: 'bg-sky-500',
    amthuc: 'bg-orange-500',
    diemdulich: 'bg-emerald-500',
    cafe: 'bg-pink-500',
  };
  const emoji = { luutru: '🏨', amthuc: '🍜', diemdulich: '🗺️', cafe: '☕' };
  const element = document.createElement('div');
  element.className = `relative flex flex-col items-center transition-transform duration-200 ${selected ? 'scale-125' : 'hover:scale-110'}`;
  const pin = document.createElement('div');
  pin.className = `w-8 h-8 rounded-full ${colors[place.category]} border-2 ${selected ? 'border-[#E6D9B7] ring-4 ring-[#E87B39]/35' : 'border-[#FFFDF5]/95'} shadow-[0_6px_18px_rgba(2,10,15,0.55)] flex items-center justify-center text-xs`;
  pin.textContent = emoji[place.category];
  element.append(pin);
  if (selected) {
    const label = document.createElement('div');
    label.className = 'absolute top-9 left-1/2 -translate-x-1/2 bg-[#06151C]/95 text-[#FFFDF5] border border-[#E6D9B7]/45 text-[10px] font-semibold px-2.5 py-0.5 rounded-full shadow-[0_10px_24px_rgba(2,10,15,0.55)] whitespace-nowrap';
    label.textContent = place.name;
    element.append(label);
  }
  return L.divIcon({ html: element, className: 'custom-leaflet-icon', iconSize: [32, 32], iconAnchor: [16, 16] });
}

export default function MapClient(props: MapClientProps) {
  const {
    locations,
    selectedId,
    onSelect,
    zoomLevel,
    radius,
    userPosition,
    mapLayer = 'street',
    route,
    routeOrigin,
    routeDestination,
    interactivePick = false,
    onLocationPick,
  } = props;
  const initialSelected = locations.find((l) => l.id === selectedId);
  const initialCenter: Coordinates =
    initialSelected && Number.isFinite(initialSelected.lat) && Number.isFinite(initialSelected.lng)
      ? [initialSelected.lat, initialSelected.lng]
      : userPosition ?? DANANG_CENTER;
  const center = userPosition ?? DANANG_CENTER;
  const userIcon = L.divIcon({
    html: '<span class="map-user-dot"></span>', className: 'user-location-icon', iconSize: [18, 18], iconAnchor: [9, 9],
  });
  return (
    <MapContainer
      center={initialCenter}
      zoom={zoomLevel}
      minZoom={3}
      maxZoom={19}
      style={{
        width: '100%',
        height: '100%',
        zIndex: 0,
        cursor: interactivePick ? 'crosshair' : undefined,
      }}
      zoomControl={false}
    >
      <BaseLayer key={mapLayer} layer={mapLayer} />
      <MapResizeHandler />
      <MapCamera {...props} />
      {radius && (
        <Circle
          center={center}
          radius={radius * 1000}
          pathOptions={{
            color: '#2DD4BF',
            fillColor: '#0D9488',
            weight: 1.5,
            fillOpacity: 0.08,
            dashArray: '6 6',
            interactive: false,
          }}
        />
      )}
      {!userPosition && radius && (
        <CircleMarker
          center={DANANG_CENTER}
          radius={5.5}
          pathOptions={{ color: '#FFFDF5', fillColor: '#E87B39', fillOpacity: 1, weight: 2 }}
        >
          <Tooltip>Trung tâm Đà Nẵng</Tooltip>
        </CircleMarker>
      )}
      {route && (
        <>
          <Polyline positions={route.coordinates} color="#2DD4BF" weight={9} opacity={0.3} />
          <Polyline positions={route.coordinates} color="#E87B39" weight={4.5} opacity={0.95} />
          {routeOrigin && (
            <CircleMarker
              center={routeOrigin}
              radius={6}
              pathOptions={{ color: '#FFFDF5', fillColor: '#2DD4BF', fillOpacity: 1, weight: 2 }}
            >
              <Tooltip>Điểm xuất phát</Tooltip>
            </CircleMarker>
          )}
        </>
      )}
      {userPosition && <Marker position={userPosition} icon={userIcon} title="Vị trí của bạn" zIndexOffset={1000}><Tooltip>Vị trí của bạn</Tooltip></Marker>}
      {locations.map(place => (
        <Marker
          key={place.id}
          position={[place.lat, place.lng]}
          title={place.name}
          alt={place.name}
          draggable={Boolean(interactivePick && onLocationPick && selectedId === place.id)}
          icon={createPlaceIcon(place, selectedId === place.id || routeDestination?.id === place.id)}
          zIndexOffset={selectedId === place.id ? 500 : 0}
          eventHandlers={{
            click: () => onSelect(place.id),
            dragend: (e) => {
              if (interactivePick && onLocationPick) {
                const pos = (e.target as L.Marker).getLatLng();
                onLocationPick(
                  Number(pos.lat.toFixed(6)),
                  Number(pos.lng.toFixed(6)),
                );
              }
            },
          }}
        />
      ))}
      {routeDestination && !locations.some(place => place.id === routeDestination.id) && (
        <Marker position={[routeDestination.lat, routeDestination.lng]} title={routeDestination.name} icon={createPlaceIcon(routeDestination, true)}><Tooltip>Điểm đến: {routeDestination.name}</Tooltip></Marker>
      )}
    </MapContainer>
  );
}
