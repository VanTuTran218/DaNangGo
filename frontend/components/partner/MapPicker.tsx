'use client';

import { useEffect, useState } from 'react';
import MapWrapper from '@/components/map/MapWrapper';
import {
  MapPin,
  Navigation,
  Crosshair,
  Loader2,
  CheckCircle2,
  AlertCircle,
  RotateCcw,
} from 'lucide-react';

interface MapPickerProps {
  lat: number;
  lng: number;
  placeName?: string;
  category?: 'luutru' | 'amthuc' | 'diemdulich' | 'cafe';
  onLatChange: (lat: number) => void;
  onLngChange: (lng: number) => void;
}

const DEFAULT_DANANG_LAT = 16.0544;
const DEFAULT_DANANG_LNG = 108.2022;

function roundCoord(value: number): number {
  return Number(value.toFixed(6));
}

function parseCoord(raw: string): number | null {
  const normalized = raw.trim().replace(',', '.');
  if (!normalized || normalized === '-' || normalized === '.' || normalized === '-.') {
    return null;
  }
  const num = Number(normalized);
  return Number.isFinite(num) ? num : null;
}

export default function MapPicker({
  lat,
  lng,
  placeName,
  category = 'amthuc',
  onLatChange,
  onLngChange,
}: MapPickerProps) {
  const safeLat = Number.isFinite(lat) && lat >= -90 && lat <= 90 ? lat : DEFAULT_DANANG_LAT;
  const safeLng = Number.isFinite(lng) && lng >= -180 && lng <= 180 ? lng : DEFAULT_DANANG_LNG;

  const [latText, setLatText] = useState(String(safeLat));
  const [lngText, setLngText] = useState(String(safeLng));
  const [locating, setLocating] = useState(false);
  const [gpsNotice, setGpsNotice] = useState<{ type: 'success' | 'error'; text: string } | null>(
    null,
  );
  const [inputError, setInputError] = useState<{ lat?: string; lng?: string }>({});

  useEffect(() => {
    const parsed = parseCoord(latText);
    if (parsed === null || Math.abs(parsed - safeLat) > 1e-7) {
      setLatText(String(safeLat));
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [safeLat]);

  useEffect(() => {
    const parsed = parseCoord(lngText);
    if (parsed === null || Math.abs(parsed - safeLng) > 1e-7) {
      setLngText(String(safeLng));
    }
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [safeLng]);

  const applyCoordinates = (nextLat: number, nextLng: number) => {
    const rLat = roundCoord(nextLat);
    const rLng = roundCoord(nextLng);
    setLatText(String(rLat));
    setLngText(String(rLng));
    setInputError({});
    onLatChange(rLat);
    onLngChange(rLng);
  };

  const handleLatInputChange = (value: string) => {
    // Hỗ trợ dán trực tiếp cặp tọa độ từ Google Maps dạng "16.0544, 108.2022"
    if (value.includes(',') && value.split(',').length === 2) {
      const [partA, partB] = value.split(',');
      const parsedA = parseCoord(partA);
      const parsedB = parseCoord(partB);
      if (
        parsedA !== null &&
        parsedB !== null &&
        parsedA >= -90 &&
        parsedA <= 90 &&
        parsedB >= -180 &&
        parsedB <= 180
      ) {
        applyCoordinates(parsedA, parsedB);
        setGpsNotice({
          type: 'success',
          text: `Đã nhận tọa độ (${roundCoord(parsedA)}, ${roundCoord(parsedB)})`,
        });
        return;
      }
    }

    setLatText(value);
    const parsed = parseCoord(value);
    if (parsed === null) {
      if (value.trim() !== '') {
        setInputError((prev) => ({ ...prev, lat: 'Vĩ độ không hợp lệ' }));
      } else {
        setInputError((prev) => ({ ...prev, lat: undefined }));
      }
      return;
    }
    if (parsed < -90 || parsed > 90) {
      setInputError((prev) => ({ ...prev, lat: 'Vĩ độ phải nằm trong khoảng -90 đến 90' }));
      return;
    }
    setInputError((prev) => ({ ...prev, lat: undefined }));
    onLatChange(roundCoord(parsed));
  };

  const handleLngInputChange = (value: string) => {
    setLngText(value);
    const parsed = parseCoord(value);
    if (parsed === null) {
      if (value.trim() !== '') {
        setInputError((prev) => ({ ...prev, lng: 'Kinh độ không hợp lệ' }));
      } else {
        setInputError((prev) => ({ ...prev, lng: undefined }));
      }
      return;
    }
    if (parsed < -180 || parsed > 180) {
      setInputError((prev) => ({ ...prev, lng: 'Kinh độ phải nằm trong khoảng -180 đến 180' }));
      return;
    }
    setInputError((prev) => ({ ...prev, lng: undefined }));
    onLngChange(roundCoord(parsed));
  };

  const handleLatBlur = () => {
    const parsed = parseCoord(latText);
    if (parsed !== null && parsed >= -90 && parsed <= 90) {
      const rLat = roundCoord(parsed);
      setLatText(String(rLat));
      onLatChange(rLat);
      setInputError((prev) => ({ ...prev, lat: undefined }));
    } else {
      setLatText(String(safeLat));
      setInputError((prev) => ({ ...prev, lat: undefined }));
    }
  };

  const handleLngBlur = () => {
    const parsed = parseCoord(lngText);
    if (parsed !== null && parsed >= -180 && parsed <= 180) {
      const rLng = roundCoord(parsed);
      setLngText(String(rLng));
      onLngChange(rLng);
      setInputError((prev) => ({ ...prev, lng: undefined }));
    } else {
      setLngText(String(safeLng));
      setInputError((prev) => ({ ...prev, lng: undefined }));
    }
  };

  const handleGetCurrentLocation = () => {
    setGpsNotice(null);
    if (typeof navigator === 'undefined' || !navigator.geolocation) {
      setGpsNotice({
        type: 'error',
        text: 'Trình duyệt của bạn không hỗ trợ định vị GPS. Hãy nhấp trực tiếp trên bản đồ để chọn vị trí.',
      });
      return;
    }

    setLocating(true);
    navigator.geolocation.getCurrentPosition(
      (position) => {
        const nextLat = roundCoord(position.coords.latitude);
        const nextLng = roundCoord(position.coords.longitude);
        const accuracy = Math.round(position.coords.accuracy);
        applyCoordinates(nextLat, nextLng);
        setLocating(false);
        setGpsNotice({
          type: 'success',
          text: `Đã lấy vị trí hiện tại (${nextLat}, ${nextLng})${Number.isFinite(accuracy) && accuracy > 0 ? ` — sai số ~${accuracy}m` : ''}`,
        });
      },
      (err) => {
        setLocating(false);
        let text = 'Không thể lấy vị trí hiện tại. Bạn có thể nhấp trực tiếp trên bản đồ để ghim vị trí.';
        if (err.code === err.PERMISSION_DENIED) {
          text = 'Bạn chưa cấp quyền vị trí cho trình duyệt. Vui lòng cho phép truy cập vị trí rồi thử lại.';
        } else if (err.code === err.POSITION_UNAVAILABLE) {
          text = 'Thiết bị không xác định được vị trí GPS lúc này. Hãy kiểm tra dịch vụ định vị hoặc ghim tay trên bản đồ.';
        } else if (err.code === err.TIMEOUT) {
          text = 'Hết thời gian chờ tín hiệu GPS. Vui lòng thử lại hoặc nhấp trực tiếp trên bản đồ.';
        }
        setGpsNotice({ type: 'error', text });
      },
      {
        enableHighAccuracy: true,
        timeout: 12000,
        maximumAge: 0,
      },
    );
  };

  return (
    <div className="space-y-4">
      {/* Thanh thao tác nhanh lấy GPS hiện tại */}
      <div className="flex flex-wrap items-center justify-between gap-2.5 p-3 rounded-2xl bg-teal-50/70 border border-teal-200/70">
        <div className="flex items-center gap-2 text-xs text-teal-900">
          <MapPin className="w-4 h-4 text-teal-600 shrink-0" />
          <span>
            Bấm <strong>Lấy vị trí hiện tại</strong> hoặc <strong>nhấp / kéo ghim</strong> trực tiếp trên bản đồ.
          </span>
        </div>

        <div className="flex items-center gap-2">
          <button
            type="button"
            onClick={handleGetCurrentLocation}
            disabled={locating}
            className="inline-flex items-center gap-1.5 px-3.5 py-2 rounded-xl bg-teal-600 hover:bg-teal-700 disabled:opacity-60 text-white text-xs font-bold shadow-xs transition-all cursor-pointer active:scale-[0.98]"
          >
            {locating ? (
              <>
                <Loader2 className="w-3.5 h-3.5 animate-spin" />
                <span>Đang định vị...</span>
              </>
            ) : (
              <>
                <Crosshair className="w-3.5 h-3.5" />
                <span>Lấy vị trí hiện tại</span>
              </>
            )}
          </button>

          <button
            type="button"
            onClick={() => {
              applyCoordinates(DEFAULT_DANANG_LAT, DEFAULT_DANANG_LNG);
              setGpsNotice(null);
            }}
            title="Đưa ghim về trung tâm Đà Nẵng"
            className="inline-flex items-center gap-1 px-2.5 py-2 rounded-xl bg-white hover:bg-slate-50 border border-slate-200 text-slate-600 text-xs font-semibold transition-colors cursor-pointer"
          >
            <RotateCcw className="w-3.5 h-3.5" />
            <span className="hidden sm:inline">Đà Nẵng</span>
          </button>
        </div>
      </div>

      {/* Thông báo trạng thái GPS */}
      {gpsNotice && (
        <div
          role="status"
          className={`flex items-start gap-2 px-3.5 py-2.5 rounded-xl text-xs font-medium border ${
            gpsNotice.type === 'success'
              ? 'bg-emerald-50 border-emerald-200 text-emerald-800'
              : 'bg-amber-50 border-amber-200 text-amber-800'
          }`}
        >
          {gpsNotice.type === 'success' ? (
            <CheckCircle2 className="w-4 h-4 text-emerald-600 shrink-0 mt-0.5" />
          ) : (
            <AlertCircle className="w-4 h-4 text-amber-600 shrink-0 mt-0.5" />
          )}
          <span>{gpsNotice.text}</span>
        </div>
      )}

      {/* Ô nhập tọa độ (hỗ trợ cả dấu chấm, dấu phẩy và dán trực tiếp từ Google Maps) */}
      <div className="grid grid-cols-1 sm:grid-cols-2 gap-4">
        <div>
          <label className="block text-xs font-bold text-slate-700 mb-1.5 flex items-center gap-1.5">
            <Navigation className="w-3.5 h-3.5 text-teal-600" />
            Vĩ độ (Latitude)
          </label>
          <input
            type="text"
            inputMode="decimal"
            value={latText}
            onChange={(e) => handleLatInputChange(e.target.value)}
            onBlur={handleLatBlur}
            placeholder="16.054400"
            className={`w-full px-4 py-2.5 text-xs sm:text-sm bg-slate-50 border rounded-xl focus:bg-white focus:outline-none focus:ring-2 transition-all font-mono ${
              inputError.lat
                ? 'border-rose-400 focus:ring-rose-400/25 focus:border-rose-500'
                : 'border-slate-300 focus:ring-teal-500/30 focus:border-teal-500'
            }`}
          />
          {inputError.lat && (
            <p className="text-[11px] text-rose-500 font-medium mt-1">{inputError.lat}</p>
          )}
        </div>

        <div>
          <label className="block text-xs font-bold text-slate-700 mb-1.5 flex items-center gap-1.5">
            <Navigation className="w-3.5 h-3.5 text-teal-600" />
            Kinh độ (Longitude)
          </label>
          <input
            type="text"
            inputMode="decimal"
            value={lngText}
            onChange={(e) => handleLngInputChange(e.target.value)}
            onBlur={handleLngBlur}
            placeholder="108.202200"
            className={`w-full px-4 py-2.5 text-xs sm:text-sm bg-slate-50 border rounded-xl focus:bg-white focus:outline-none focus:ring-2 transition-all font-mono ${
              inputError.lng
                ? 'border-rose-400 focus:ring-rose-400/25 focus:border-rose-500'
                : 'border-slate-300 focus:ring-teal-500/30 focus:border-teal-500'
            }`}
          />
          {inputError.lng && (
            <p className="text-[11px] text-rose-500 font-medium mt-1">{inputError.lng}</p>
          )}
        </div>
      </div>

      {/* Bản đồ Leaflet tương tác (nhấp chọn điểm hoặc kéo thả ghim) */}
      <div className="h-72 rounded-2xl overflow-hidden border border-slate-200/90 shadow-xs relative">
        <MapWrapper
          locations={[
            {
              id: 1,
              name: placeName?.trim() || 'Vị trí cơ sở',
              lat: safeLat,
              lng: safeLng,
              category,
            },
          ]}
          selectedId={1}
          onSelect={() => {}}
          zoomLevel={15}
          interactivePick={true}
          onLocationPick={(pickedLat, pickedLng) => {
            applyCoordinates(pickedLat, pickedLng);
            setGpsNotice({
              type: 'success',
              text: `Đã cập nhật ghim tại (${pickedLat}, ${pickedLng})`,
            });
          }}
        />
        <div className="absolute top-3 left-3 z-[1000] bg-white/92 backdrop-blur-xs px-3 py-1.5 rounded-xl border border-slate-200 shadow-sm text-[11px] font-bold text-slate-700 flex items-center gap-1.5 pointer-events-none">
          <MapPin className="w-3.5 h-3.5 text-teal-600" />
          <span>Nhấp bản đồ hoặc kéo ghim để đổi vị trí</span>
        </div>
      </div>
    </div>
  );
}
