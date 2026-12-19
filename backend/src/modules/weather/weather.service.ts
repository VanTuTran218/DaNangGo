import { getPool, sql } from '../../config/db';
import { AuthError } from '../auth/auth.errors';
import {
  ensureWeatherCacheSchema,
  readDbWeatherCache,
  writeDbWeatherCache,
  type WeatherCacheRecord,
} from './weather.cache';
import {
  buildMetNorwayUrl,
  getMetNorwayHeaders,
  normalizeMetNorwayPayload,
  type MetNoPayload,
} from './weather.metno';
import {
  applyMetarObservation,
  clearMetarCache,
  fetchVvdnMetarObservation,
  isWithinVvdnRadius,
} from './weather.metar';
import {
  VIETNAM_TIMEZONE,
  addDaysVN,
  diffDaysVN,
  formatDayLabelVN,
  getVietnamToday,
  hourToPeriod,
} from './weather.timezone';
import {
  DANANG_BOUNDS,
  DEFAULT_FORECAST_DAYS,
  MAX_FORECAST_DAYS,
  type WeatherQueryInput,
} from './weather.validation';
import type {
  NormalizedWeatherResponse,
  WeatherCurrent,
  WeatherDailyItem,
  WeatherHourlyItem,
  WeatherLocationInfo,
  WeatherPlacePreset,
} from './weather.types';

export type WeatherFetcher = (url: string, init?: RequestInit) => Promise<Response>;

const OPEN_METEO_SOURCE = {
  name: 'Open-Meteo',
  url: 'https://open-meteo.com/',
  license: 'CC BY 4.0',
  attribution: 'Weather data by Open-Meteo.com (CC BY 4.0)',
} as const;

const CACHE_TTL_MS = Number(process.env.WEATHER_CACHE_TTL_MS || 5 * 60 * 1000); // 5 phút
const FORCE_REFRESH_MIN_INTERVAL_MS = Number(process.env.WEATHER_FORCE_REFRESH_MIN_MS || 15 * 1000); // Chống spam 15 giây
const STALE_MAX_MS = Number(process.env.WEATHER_STALE_MAX_MS || 24 * 60 * 60 * 1000); // 24 giờ
const REQUEST_TIMEOUT_MS = Number(process.env.WEATHER_TIMEOUT_MS || 6000); // 6 giây
const RATE_LIMIT_COOLDOWN_MS = Number(process.env.WEATHER_RATE_LIMIT_COOLDOWN_MS || 3 * 60 * 1000); // 3 phút
const MAX_RATE_LIMIT_COOLDOWN_MS = 15 * 60 * 1000; // Tối đa 15 phút

const weatherCache = new Map<string, WeatherCacheRecord>();
const inFlightRequests = new Map<string, Promise<NormalizedWeatherResponse>>();
let openMeteoCooldownUntilMs = 0;
let metNoCooldownUntilMs = 0;

export function clearWeatherCache(): void {
  weatherCache.clear();
  inFlightRequests.clear();
  openMeteoCooldownUntilMs = 0;
  metNoCooldownUntilMs = 0;
  clearMetarCache();
}

/**
 * Làm tròn tọa độ theo lưới ~2.2km (0.02°) cho cache key để các điểm gần nhau trong trung tâm Đà Nẵng
 * dùng chung bản tin chuẩn xác mà vẫn tách biệt vi khí hậu như Bà Nà Hills / bán đảo Sơn Trà.
 */
function quantizeCoord(coord: number): string {
  return (Math.round(coord * 50) / 50).toFixed(2);
}

function parseRetryAfterMs(response: Response): number {
  const raw = response.headers?.get?.('retry-after');
  if (!raw) return RATE_LIMIT_COOLDOWN_MS;
  const seconds = Number(raw);
  if (Number.isFinite(seconds) && seconds > 0) {
    return Math.min(MAX_RATE_LIMIT_COOLDOWN_MS, Math.max(RATE_LIMIT_COOLDOWN_MS, seconds * 1000));
  }
  const dateMs = Date.parse(raw);
  if (Number.isFinite(dateMs)) {
    const delta = dateMs - Date.now();
    if (delta > 0) {
      return Math.min(MAX_RATE_LIMIT_COOLDOWN_MS, Math.max(RATE_LIMIT_COOLDOWN_MS, delta));
    }
  }
  return RATE_LIMIT_COOLDOWN_MS;
}

function getVietnamHourFromDate(now: Date): number {
  const vnDate = new Date(now.getTime() + 7 * 60 * 60 * 1000);
  return vnDate.getUTCHours();
}

function syncCurrentToNowIfStale(
  base: NormalizedWeatherResponse,
  now: Date,
  isStale: boolean,
): WeatherCurrent | null {
  if (!base.current) return null;
  if (!isStale) return base.current;

  const todayVN = getVietnamToday(now);
  const currentHourVN = getVietnamHourFromDate(now);
  const curDate = base.current.time.slice(0, 10);
  const curHour = Number(base.current.time.slice(11, 13));

  // Nếu dữ liệu current trong cache cũ thuộc ngày khác hoặc lệch >= 1 giờ so với giờ hiện tại ở VN -> đồng bộ từ dự báo theo giờ
  if (curDate === todayVN && Number.isFinite(curHour) && Math.abs(curHour - currentHourVN) < 1) {
    return base.current;
  }

  const matchedHour = base.hourly.find((h) => h.date === todayVN && h.hour === currentHourVN);
  if (!matchedHour) {
    return base.current;
  }

  const syncedIsDay = matchedHour.isDay ?? (matchedHour.hour >= 6 && matchedHour.hour < 18);
  const syncedCode = matchedHour.weatherCode ?? base.current.weatherCode;

  return {
    ...base.current,
    time: matchedHour.time,
    isDay: syncedIsDay,
    temperature: matchedHour.temperature ?? base.current.temperature,
    apparentTemperature:
      matchedHour.temperature !== null ? matchedHour.temperature : base.current.apparentTemperature,
    weatherCode: syncedCode,
    description: matchedHour.description || describeWmoCode(syncedCode, syncedIsDay),
    precipitationProbability:
      matchedHour.precipitationProbability ?? base.current.precipitationProbability,
    precipitation: matchedHour.precipitation ?? base.current.precipitation,
    windSpeed: matchedHour.windSpeed ?? base.current.windSpeed,
    uvIndex: matchedHour.uvIndex ?? base.current.uvIndex ?? null,
  };
}

function projectWeatherForRequest(
  base: NormalizedWeatherResponse,
  location: WeatherLocationInfo,
  options: {
    requestedDate: string | null;
    startDate: string;
    endDate: string;
    days: number;
    now: Date;
    stale?: boolean;
    staleReason?: string | null;
  }
): NormalizedWeatherResponse {
  const effectiveStale = options.stale ?? base.stale;
  const dailyFiltered = base.daily.filter(
    (d) => d.date >= options.startDate && d.date <= options.endDate
  );
  const dailySource =
    dailyFiltered.length > 0 ? dailyFiltered.slice(0, options.days) : base.daily.slice(0, options.days);
  const daily = dailySource.map((d) => ({
    ...d,
    dayLabel: formatDayLabelVN(d.date, options.now),
  }));
  const hourly = base.hourly.filter(
    (h) => h.date >= options.startDate && h.date <= options.endDate
  );
  const current = syncCurrentToNowIfStale(base, options.now, effectiveStale);
  return {
    ...base,
    location,
    requestedDate: options.requestedDate,
    forecastRange: {
      startDate: options.startDate,
      endDate: options.endDate,
      days: options.days,
    },
    current,
    daily,
    hourly: hourly.length > 0 ? hourly : base.hourly,
    stale: effectiveStale,
    staleReason: options.staleReason !== undefined ? options.staleReason : base.staleReason,
  };
}

export function getCityDefaultConfig() {
  return {
    name: process.env.WEATHER_CITY_NAME || 'Đà Nẵng (Trung tâm thành phố)',
    areaLabel: 'Đà Nẵng — Cấp thành phố',
    latitude: Number(process.env.WEATHER_CITY_LAT || 16.0544),
    longitude: Number(process.env.WEATHER_CITY_LON || 108.2022),
  };
}

const WMO_DESCRIPTION_VI: Record<number, string> = {
  0: 'Trời quang',
  1: 'Ít mây',
  2: 'Có mây rải rác',
  3: 'Nhiều mây',
  45: 'Có sương mù',
  48: 'Sương mù dày',
  51: 'Mưa phùn nhẹ',
  53: 'Mưa phùn vừa',
  55: 'Mưa phùn dày',
  56: 'Mưa phùn lạnh nhẹ',
  57: 'Mưa phùn lạnh dày',
  61: 'Mưa nhỏ',
  63: 'Mưa vừa',
  65: 'Mưa to',
  66: 'Mưa lạnh nhẹ',
  67: 'Mưa lạnh to',
  71: 'Tuyết nhẹ',
  73: 'Tuyết vừa',
  75: 'Tuyết dày',
  77: 'Hạt băng',
  80: 'Mưa rào nhẹ',
  81: 'Mưa rào vừa',
  82: 'Mưa rào rất to',
  85: 'Mưa tuyết nhẹ',
  86: 'Mưa tuyết to',
  95: 'Có giông',
  96: 'Giông kèm mưa đá nhẹ',
  99: 'Giông kèm mưa đá lớn',
};

export function describeWmoCode(code: number | null, isDay?: boolean | null): string {
  if (code === null || !Number.isFinite(code)) return 'Chưa có mô tả thời tiết';
  if (isDay === true) {
    if (code === 0) return 'Trời nắng';
    if (code === 1) return 'Nắng ít mây';
    if (code === 2) return 'Nắng nhẹ';
  }
  return WMO_DESCRIPTION_VI[code] ?? 'Thời tiết biến đổi';
}

/**
 * Các mô hình dự báo số trị (Open-Meteo/ECMWF/GFS) tại vùng ven biển nhiệt đới như Đà Nẵng
 * thường phát sinh nhiễu "mưa phùn ảo" 0.01–0.1mm dù xác suất mưa thấp và lượng mưa thực bằng 0.
 * Khi mã là 51/53 nhưng lượng mưa < 0.15mm, rain < 0.1mm và xác suất < 40%, quy đổi lại theo độ che phủ mây.
 */
function sanitizeGhostDrizzleCode(
  code: number | null,
  opts: {
    precipitation: number | null;
    rain: number | null;
    precipitationProbability: number | null;
    cloudCover: number | null;
  },
): number | null {
  if (code !== 51 && code !== 53) return code;
  if (opts.cloudCover === null) return code;
  const precip = opts.precipitation ?? 0;
  const rain = opts.rain ?? 0;
  const prob = opts.precipitationProbability;
  const isTinyTrace = precip < 0.15 && rain < 0.1;
  const isLowProb = prob === null || prob < 40;
  if (!isTinyTrace || !isLowProb) return code;
  if (opts.cloudCover < 20) return 0;
  if (opts.cloudCover < 50) return 1;
  if (opts.cloudCover < 80) return 2;
  return 3;
}

function toNullableNumber(value: unknown): number | null {
  if (typeof value === 'number' && Number.isFinite(value)) return value;
  return null;
}

function isWithinBounds(lat: number, lon: number): boolean {
  return (
    lat >= DANANG_BOUNDS.minLat &&
    lat <= DANANG_BOUNDS.maxLat &&
    lon >= DANANG_BOUNDS.minLon &&
    lon <= DANANG_BOUNDS.maxLon
  );
}

interface PlaceCoordRow {
  place_id: number;
  name: string;
  address: string | null;
  latitude: number | null;
  longitude: number | null;
}

async function resolvePlaceLocation(input: {
  placeId?: number;
  place?: string;
  lat?: number;
  lon?: number;
}): Promise<WeatherLocationInfo> {
  const city = getCityDefaultConfig();

  if (input.lat !== undefined && input.lon !== undefined) {
    return {
      name: input.place || `Tọa độ (${input.lat.toFixed(4)}, ${input.lon.toFixed(4)})`,
      areaLabel: input.place ? `${input.place} (Tọa độ chỉ định)` : 'Khu vực Đà Nẵng (Tọa độ chỉ định)',
      scope: 'PLACE',
      placeId: null,
      latitude: Number(input.lat.toFixed(4)),
      longitude: Number(input.lon.toFixed(4)),
      resolvedFrom: 'COORDINATES',
    };
  }

  if (input.placeId !== undefined || input.place) {
    try {
      const pool = getPool();
      const req = pool.request();
      let row: PlaceCoordRow | undefined;

      if (input.placeId !== undefined) {
        const res = await req
          .input('placeId', sql.Int, input.placeId)
          .query<PlaceCoordRow>(`
            SELECT TOP 1 place_id, name, address, CAST(latitude AS FLOAT) AS latitude, CAST(longitude AS FLOAT) AS longitude
            FROM dbo.places
            WHERE place_id = @placeId AND status = 'ACTIVE'
          `);
        row = res.recordset[0];
      } else if (input.place) {
        const cleanPlace = input.place.trim();
        const res = await req
          .input('kw', sql.NVarChar(150), `%${cleanPlace}%`)
          .query<PlaceCoordRow>(`
            SELECT TOP 1 place_id, name, address, CAST(latitude AS FLOAT) AS latitude, CAST(longitude AS FLOAT) AS longitude
            FROM dbo.places
            WHERE status = 'ACTIVE' AND (name LIKE @kw OR address LIKE @kw)
            ORDER BY
              CASE WHEN latitude IS NOT NULL AND longitude IS NOT NULL THEN 0 ELSE 1 END,
              CASE WHEN name LIKE @kw THEN 0 ELSE 1 END,
              CASE WHEN place_type = 'ATTRACTION' THEN 0 ELSE 1 END,
              avg_rating DESC
          `);
        row = res.recordset[0];
      }

      if (row && row.latitude !== null && row.longitude !== null && isWithinBounds(row.latitude, row.longitude)) {
        return {
          name: row.name,
          areaLabel: `${row.name} (Tọa độ đã xác minh trong danh mục)`,
          scope: 'PLACE',
          placeId: row.place_id,
          latitude: Number(row.latitude.toFixed(4)),
          longitude: Number(row.longitude.toFixed(4)),
          resolvedFrom: 'CATALOG',
        };
      }

      // Địa điểm có trong yêu cầu nhưng chưa có tọa độ trong danh mục -> fallback cấp thành phố & nói rõ phạm vi
      if (input.place) {
        return {
          name: city.name,
          areaLabel: `Đà Nẵng — Cấp thành phố (chưa có tọa độ riêng cho "${input.place}")`,
          scope: 'CITY',
          placeId: row?.place_id ?? null,
          latitude: city.latitude,
          longitude: city.longitude,
          resolvedFrom: 'CITY_DEFAULT',
        };
      }
    } catch {
      // Nếu DB chưa sẵn sàng (VD trong unit test không mock DB) -> fallback mốc thành phố
      if (input.place) {
        return {
          name: city.name,
          areaLabel: `Đà Nẵng — Cấp thành phố (chưa tra được tọa độ cho "${input.place}")`,
          scope: 'CITY',
          placeId: null,
          latitude: city.latitude,
          longitude: city.longitude,
          resolvedFrom: 'CITY_DEFAULT',
        };
      }
    }
  }

  return {
    name: city.name,
    areaLabel: city.areaLabel,
    scope: 'CITY',
    placeId: null,
    latitude: city.latitude,
    longitude: city.longitude,
    resolvedFrom: 'CITY_DEFAULT',
  };
}

interface OpenMeteoPayload {
  current?: {
    time?: string;
    temperature_2m?: number | null;
    apparent_temperature?: number | null;
    relative_humidity_2m?: number | null;
    precipitation?: number | null;
    rain?: number | null;
    cloud_cover?: number | null;
    is_day?: 0 | 1 | null;
    weather_code?: number | null;
    wind_speed_10m?: number | null;
    wind_gusts_10m?: number | null;
  };
  hourly?: {
    time?: string[];
    temperature_2m?: Array<number | null>;
    precipitation_probability?: Array<number | null>;
    precipitation?: Array<number | null>;
    rain?: Array<number | null>;
    cloud_cover?: Array<number | null>;
    is_day?: Array<0 | 1 | null>;
    weather_code?: Array<number | null>;
    wind_speed_10m?: Array<number | null>;
    uv_index?: Array<number | null>;
  };
  daily?: {
    time?: string[];
    weather_code?: Array<number | null>;
    temperature_2m_max?: Array<number | null>;
    temperature_2m_min?: Array<number | null>;
    precipitation_sum?: Array<number | null>;
    precipitation_probability_max?: Array<number | null>;
    wind_speed_10m_max?: Array<number | null>;
    uv_index_max?: Array<number | null>;
    sunrise?: Array<string | null>;
    sunset?: Array<string | null>;
  };
  updated_at?: string;
}

function buildOpenMeteoUrl(lat: number, lon: number, days: number): string {
  const baseUrl = process.env.WEATHER_API_BASE_URL || 'https://api.open-meteo.com/v1/forecast';
  const url = new URL(baseUrl);
  url.searchParams.set('latitude', String(lat));
  url.searchParams.set('longitude', String(lon));
  url.searchParams.set('timezone', VIETNAM_TIMEZONE);
  url.searchParams.set('forecast_days', String(days));
  url.searchParams.set(
    'current',
    'temperature_2m,apparent_temperature,relative_humidity_2m,precipitation,rain,cloud_cover,is_day,weather_code,wind_speed_10m,wind_gusts_10m'
  );
  url.searchParams.set(
    'hourly',
    'temperature_2m,precipitation_probability,precipitation,rain,cloud_cover,is_day,weather_code,wind_speed_10m,uv_index'
  );
  url.searchParams.set(
    'daily',
    'weather_code,temperature_2m_max,temperature_2m_min,precipitation_sum,precipitation_probability_max,wind_speed_10m_max,uv_index_max,sunrise,sunset'
  );
  if (process.env.WEATHER_API_KEY) {
    url.searchParams.set('apikey', process.env.WEATHER_API_KEY);
  }
  return url.toString();
}

function normalizeIsDay(value: 0 | 1 | null | undefined): boolean | null {
  if (value === 0) return false;
  if (value === 1) return true;
  return null;
}

function normalizeOpenMeteoPayload(
  raw: OpenMeteoPayload,
  location: WeatherLocationInfo,
  options: {
    requestedDate: string | null;
    startDate: string;
    endDate: string;
    days: number;
    fetchedAt: string;
    now: Date;
  }
): NormalizedWeatherResponse {
  const hourlyTimes = raw.hourly?.time ?? [];
  const hourly: WeatherHourlyItem[] = hourlyTimes.map((isoTime, idx) => {
    const [datePart = '', timePart = '00:00'] = isoTime.split('T');
    const hour = Number(timePart.slice(0, 2)) || 0;
    const isDay = normalizeIsDay(raw.hourly?.is_day?.[idx]);
    const rawWeatherCode = toNullableNumber(raw.hourly?.weather_code?.[idx]);
    const precipitationProbability = toNullableNumber(raw.hourly?.precipitation_probability?.[idx]);
    const rawPrecipitation = toNullableNumber(raw.hourly?.precipitation?.[idx]);
    const rain = toNullableNumber(raw.hourly?.rain?.[idx]);
    const cloudCover = toNullableNumber(raw.hourly?.cloud_cover?.[idx]);
    const weatherCode = sanitizeGhostDrizzleCode(rawWeatherCode, {
      precipitation: rawPrecipitation,
      rain,
      precipitationProbability,
      cloudCover,
    });
    const precipitation =
      rawWeatherCode !== weatherCode && rawPrecipitation !== null && rawPrecipitation < 0.15
        ? 0
        : rawPrecipitation;
    return {
      time: isoTime,
      date: datePart,
      hour,
      hourLabel: `${String(hour).padStart(2, '0')}:00`,
      period: hourToPeriod(hour),
      isDay,
      temperature: toNullableNumber(raw.hourly?.temperature_2m?.[idx]),
      weatherCode,
      description: describeWmoCode(weatherCode, isDay),
      precipitationProbability,
      precipitation,
      windSpeed: toNullableNumber(raw.hourly?.wind_speed_10m?.[idx]),
      uvIndex: toNullableNumber(raw.hourly?.uv_index?.[idx]),
    };
  });

  const dailyTimes = raw.daily?.time ?? [];
  const daily: WeatherDailyItem[] = dailyTimes.map((dateStr, idx) => {
    const weatherCode = toNullableNumber(raw.daily?.weather_code?.[idx]);
    return {
      date: dateStr,
      dayLabel: formatDayLabelVN(dateStr, options.now),
      weatherCode,
      description: describeWmoCode(weatherCode),
      tempMin: toNullableNumber(raw.daily?.temperature_2m_min?.[idx]),
      tempMax: toNullableNumber(raw.daily?.temperature_2m_max?.[idx]),
      precipitationProbabilityMax: toNullableNumber(raw.daily?.precipitation_probability_max?.[idx]),
      precipitationSum: toNullableNumber(raw.daily?.precipitation_sum?.[idx]),
      windSpeedMax: toNullableNumber(raw.daily?.wind_speed_10m_max?.[idx]),
      uvIndexMax: toNullableNumber(raw.daily?.uv_index_max?.[idx]),
      sunrise: typeof raw.daily?.sunrise?.[idx] === 'string' ? raw.daily.sunrise[idx] : null,
      sunset: typeof raw.daily?.sunset?.[idx] === 'string' ? raw.daily.sunset[idx] : null,
    };
  });

  let current: WeatherCurrent | null = null;
  if (raw.current && typeof raw.current.time === 'string') {
    const rawCode = toNullableNumber(raw.current.weather_code);
    const isDay = normalizeIsDay(raw.current.is_day);
    const [curDate = '', curTimePart = '00:00'] = raw.current.time.split('T');
    const curHour = Number(curTimePart.slice(0, 2));
    // Khớp theo ngày + giờ vì Open-Meteo trả current theo mốc 15 phút (VD 08:30) còn hourly theo mốc giờ tròn (08:00)
    const matchingHourly =
      hourly.find((h) => h.time === raw.current?.time) ??
      hourly.find((h) => h.date === curDate && h.hour === curHour) ??
      null;
    const rawPrecip = toNullableNumber(raw.current.precipitation);
    const rain = toNullableNumber(raw.current.rain);
    const cloudCover = toNullableNumber(raw.current.cloud_cover);
    const precipProb = matchingHourly?.precipitationProbability ?? null;
    const code = sanitizeGhostDrizzleCode(rawCode, {
      precipitation: rawPrecip,
      rain,
      precipitationProbability: precipProb,
      cloudCover,
    });
    const precipitation =
      rawCode !== code && rawPrecip !== null && rawPrecip < 0.15 ? 0 : rawPrecip;
    current = {
      time: raw.current.time,
      isDay,
      temperature: toNullableNumber(raw.current.temperature_2m),
      apparentTemperature: toNullableNumber(raw.current.apparent_temperature),
      weatherCode: code,
      description: describeWmoCode(code, isDay),
      precipitationProbability: precipProb,
      precipitation,
      windSpeed: toNullableNumber(raw.current.wind_speed_10m),
      windGusts: toNullableNumber(raw.current.wind_gusts_10m),
      humidity: toNullableNumber(raw.current.relative_humidity_2m),
      uvIndex: matchingHourly?.uvIndex ?? null,
    };
  }

  return {
    location,
    timezone: VIETNAM_TIMEZONE,
    requestedDate: options.requestedDate,
    forecastRange: {
      startDate: options.startDate,
      endDate: options.endDate,
      days: options.days,
    },
    fetchedAt: options.fetchedAt,
    providerUpdatedAt: typeof raw.updated_at === 'string' ? raw.updated_at : null,
    stale: false,
    staleReason: null,
    source: { ...OPEN_METEO_SOURCE },
    current,
    hourly,
    daily,
    alerts: {
      state: 'UNAVAILABLE',
      scope: 'Việt Nam / Đà Nẵng',
      message:
        'Nguồn Open-Meteo không cung cấp dữ liệu cảnh báo thiên tai chính thức tại Việt Nam. Vui lòng theo dõi Trung tâm Dự báo Khí tượng Thủy văn Quốc gia (nchmf.gov.vn) để cập nhật cảnh báo bão, lũ, giông lốc.',
      source: 'Open-Meteo (không hỗ trợ cảnh báo chính thức tại Việt Nam)',
      items: [],
    },
    marineAvailable: false,
  };
}

async function fetchFromOpenMeteo(
  location: WeatherLocationInfo,
  options: {
    fetcher: WeatherFetcher;
    requestedDate: string | null;
    startDate: string;
    endDate: string;
    days: number;
    now: Date;
  }
): Promise<NormalizedWeatherResponse> {
  const url = buildOpenMeteoUrl(location.latitude, location.longitude, options.days);
  const response = await options.fetcher(url, {
    method: 'GET',
    signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
    headers: { Accept: 'application/json' },
  });

  if (response.status === 429) {
    openMeteoCooldownUntilMs = options.now.getTime() + parseRetryAfterMs(response);
    throw new AuthError(429, 'Nguồn dự báo thời tiết đang bị giới hạn tần suất gọi. Vui lòng thử lại sau ít phút.');
  }
  if (!response.ok) {
    throw new AuthError(502, `Nguồn thời tiết phản hồi lỗi HTTP ${response.status}.`);
  }

  const raw = (await response.json()) as OpenMeteoPayload;
  if (!raw || (!raw.hourly && !raw.daily && !raw.current)) {
    throw new AuthError(502, 'Nguồn thời tiết trả về dữ liệu không đầy đủ.');
  }

  return normalizeOpenMeteoPayload(raw, location, {
    requestedDate: options.requestedDate,
    startDate: options.startDate,
    endDate: options.endDate,
    days: options.days,
    fetchedAt: options.now.toISOString(),
    now: options.now,
  });
}

async function fetchFromMetNorway(
  location: WeatherLocationInfo,
  options: {
    fetcher: WeatherFetcher;
    requestedDate: string | null;
    startDate: string;
    endDate: string;
    days: number;
    now: Date;
  }
): Promise<NormalizedWeatherResponse> {
  const url = buildMetNorwayUrl(location.latitude, location.longitude);
  const response = await options.fetcher(url, {
    method: 'GET',
    signal: AbortSignal.timeout(REQUEST_TIMEOUT_MS),
    headers: getMetNorwayHeaders(),
  });

  if (response.status === 429) {
    metNoCooldownUntilMs = options.now.getTime() + parseRetryAfterMs(response);
    throw new AuthError(429, 'Nguồn dự báo thời tiết dự phòng đang bị giới hạn tần suất gọi.');
  }
  if (!response.ok) {
    throw new AuthError(502, `Nguồn thời tiết dự phòng phản hồi lỗi HTTP ${response.status}.`);
  }

  const raw = (await response.json()) as MetNoPayload;
  if (!raw?.properties?.timeseries || raw.properties.timeseries.length === 0) {
    throw new AuthError(502, 'Nguồn thời tiết dự phòng trả về dữ liệu không đầy đủ.');
  }

  return normalizeMetNorwayPayload(raw, location, describeWmoCode, {
    requestedDate: options.requestedDate,
    startDate: options.startDate,
    endDate: options.endDate,
    days: options.days,
    fetchedAt: options.now.toISOString(),
    now: options.now,
  });
}

async function fetchLiveWeatherWithFallback(
  location: WeatherLocationInfo,
  options: {
    fetcher: WeatherFetcher;
    requestedDate: string | null;
    startDate: string;
    endDate: string;
    days: number;
    now: Date;
    enableFallback: boolean;
  }
): Promise<NormalizedWeatherResponse> {
  const nowMs = options.now.getTime();
  const openMeteoInCooldown = nowMs < openMeteoCooldownUntilMs;
  const metNoInCooldown = nowMs < metNoCooldownUntilMs;

  // Khi Open-Meteo đang bị giới hạn 429 -> ưu tiên gọi MET Norway ngay để phản hồi nhanh
  const providerOrder: Array<'open-meteo' | 'met-norway'> =
    options.enableFallback && openMeteoInCooldown && !metNoInCooldown
      ? ['met-norway', 'open-meteo']
      : options.enableFallback
        ? ['open-meteo', 'met-norway']
        : ['open-meteo'];

  let lastError: unknown = null;

  for (const provider of providerOrder) {
    try {
      if (provider === 'open-meteo') {
        return await fetchFromOpenMeteo(location, options);
      }
      return await fetchFromMetNorway(location, options);
    } catch (err) {
      lastError = err;
      if (provider === 'open-meteo' && options.enableFallback) {
        console.warn(
          '[Weather] Open-Meteo tạm lỗi, tự động chuyển sang MET Norway (Yr.no):',
          err instanceof Error ? err.message : String(err)
        );
      }
    }
  }

  throw lastError;
}

export async function getWeatherForecast(
  query: Partial<WeatherQueryInput> = {},
  options: {
    fetcher?: WeatherFetcher;
    now?: Date;
    enableFallback?: boolean;
    enableMetarObservation?: boolean;
  } = {}
): Promise<NormalizedWeatherResponse> {
  const now = options.now ?? new Date();
  const todayVN = getVietnamToday(now);
  const isCustomFetcher = Boolean(options.fetcher);
  const fetcher: WeatherFetcher = options.fetcher ?? ((url, init) => fetch(url, init));
  const enableFallback = options.enableFallback ?? true;
  const enableMetarObservation = options.enableMetarObservation ?? !isCustomFetcher;

  let days = query.days ?? DEFAULT_FORECAST_DAYS;
  const requestedDate: string | null = query.date ?? null;

  if (requestedDate) {
    const diff = diffDaysVN(todayVN, requestedDate);
    if (diff < 0) {
      throw new AuthError(400, `Ngày ${requestedDate} đã qua; chỉ hỗ trợ dự báo từ hôm nay (${todayVN}).`);
    }
    if (diff >= MAX_FORECAST_DAYS) {
      throw new AuthError(400, `Chỉ hỗ trợ dự báo tối đa ${MAX_FORECAST_DAYS} ngày kể từ hôm nay (${todayVN}).`);
    }
    days = Math.min(MAX_FORECAST_DAYS, Math.max(days, diff + 1));
  }

  const location = await resolvePlaceLocation({
    placeId: query.placeId,
    place: query.place,
    lat: query.lat,
    lon: query.lon,
  });

  const startDate = todayVN;
  const endDate = addDaysVN(todayVN, days - 1);
  // Luôn lấy tối thiểu 7 ngày vào cache để request 3 ngày / 5 ngày / 7 ngày dùng chung 1 lần gọi
  const fetchDays = Math.min(MAX_FORECAST_DAYS, Math.max(days, DEFAULT_FORECAST_DAYS));
  const fetchEndDate = addDaysVN(todayVN, fetchDays - 1);
  const cacheKey = `v2:${quantizeCoord(location.latitude)},${quantizeCoord(location.longitude)},${fetchDays}`;
  const nowMs = now.getTime();

  // 1. Kiểm tra L1 RAM cache
  let cached = weatherCache.get(cacheKey) ?? null;

  // 2. Nếu L1 trống (vd sau khi server restart/cold-start) -> đọc L2 SQL Server cache
  if (!cached && !isCustomFetcher) {
    const dbCached = await readDbWeatherCache(cacheKey);
    if (dbCached) {
      weatherCache.set(cacheKey, dbCached);
      cached = dbCached;
    }
  }

  const forceRefresh = Boolean(query.refresh);
  const effectiveTtlMs = forceRefresh ? FORCE_REFRESH_MIN_INTERVAL_MS : CACHE_TTL_MS;

  if (cached && nowMs - cached.storedAtMs <= effectiveTtlMs) {
    return projectWeatherForRequest(cached.data, location, {
      requestedDate,
      startDate,
      endDate,
      days,
      now,
      stale: false,
      staleReason: null,
    });
  }

  // 3. Gộp các request đồng thời cho cùng 1 khu vực (singleflight) để tránh burst gây 429
  const existingInFlight = inFlightRequests.get(cacheKey);
  if (existingInFlight) {
    try {
      const fresh = await existingInFlight;
      return projectWeatherForRequest(fresh, location, {
        requestedDate,
        startDate,
        endDate,
        days,
        now,
        stale: false,
        staleReason: null,
      });
    } catch (err) {
      if (cached && nowMs - cached.storedAtMs <= STALE_MAX_MS) {
        return projectWeatherForRequest(cached.data, location, {
          requestedDate,
          startDate,
          endDate,
          days,
          now,
          stale: true,
          staleReason: 'Nguồn thời tiết tạm thời gián đoạn; đang hiển thị dữ liệu đã lưu tạm.',
        });
      }
      throw err;
    }
  }

  const fetchPromise = (async () => {
    const metarPromise =
      enableMetarObservation && isWithinVvdnRadius(location.latitude, location.longitude)
        ? fetchVvdnMetarObservation({ fetcher, now, forceRefresh })
        : Promise.resolve(null);

    const [forecast, metarObs] = await Promise.all([
      fetchLiveWeatherWithFallback(location, {
        fetcher,
        requestedDate: null,
        startDate,
        endDate: fetchEndDate,
        days: fetchDays,
        now,
        enableFallback,
      }),
      metarPromise,
    ]);

    return metarObs
      ? applyMetarObservation(forecast, metarObs, describeWmoCode, now)
      : forecast;
  })();

  inFlightRequests.set(cacheKey, fetchPromise);

  try {
    const normalized = await fetchPromise;
    weatherCache.set(cacheKey, { data: normalized, storedAtMs: nowMs });
    if (!isCustomFetcher) {
      void writeDbWeatherCache(cacheKey, normalized, nowMs);
    }
    return projectWeatherForRequest(normalized, location, {
      requestedDate,
      startDate,
      endDate,
      days,
      now,
      stale: false,
      staleReason: null,
    });
  } catch (err) {
    // 4. Nếu tất cả nguồn đều tạm gián đoạn nhưng còn cache cũ (RAM hoặc DB) trong 24h -> trả stale cache
    if (cached && nowMs - cached.storedAtMs <= STALE_MAX_MS) {
      return projectWeatherForRequest(cached.data, location, {
        requestedDate,
        startDate,
        endDate,
        days,
        now,
        stale: true,
        staleReason:
          err instanceof Error && err.name === 'TimeoutError'
            ? 'Kết nối nguồn thời tiết quá thời gian chờ; đang hiển thị dữ liệu đã lưu tạm.'
            : 'Nguồn thời tiết tạm thời gián đoạn; đang hiển thị dữ liệu đã lưu tạm.',
      });
    }

    if (err instanceof AuthError) throw err;
    if (err instanceof Error && (err.name === 'TimeoutError' || err.name === 'AbortError')) {
      throw new AuthError(504, 'Kết nối tới nguồn dự báo thời tiết quá thời gian chờ. Vui lòng thử lại.');
    }
    throw new AuthError(503, 'Không thể kết nối tới nguồn dự báo thời tiết lúc này. Vui lòng thử lại sau.');
  } finally {
    if (inFlightRequests.get(cacheKey) === fetchPromise) {
      inFlightRequests.delete(cacheKey);
    }
  }
}

/**
 * Làm ấm bộ nhớ đệm thời tiết cho trung tâm Đà Nẵng và khởi tạo bảng cache SQL Server.
 * Giúp trang /thoi-tiet và Trợ lý AI phản hồi tức thì ngay cả sau khi server vừa khởi động.
 */
export async function warmUpWeatherCache(): Promise<void> {
  await ensureWeatherCacheSchema();
  try {
    await getWeatherForecast({ days: DEFAULT_FORECAST_DAYS });
  } catch (err) {
    console.warn('[Weather] Làm ấm cache thời tiết tạm bỏ qua:', (err as Error)?.message);
  }
}

export async function listWeatherPresets(): Promise<WeatherPlacePreset[]> {
  const city = getCityDefaultConfig();
  const presets: WeatherPlacePreset[] = [
    {
      placeId: null,
      name: city.name,
      areaLabel: city.areaLabel,
      scope: 'CITY',
      latitude: city.latitude,
      longitude: city.longitude,
    },
  ];

  try {
    const rows = await getPool().request().query<PlaceCoordRow>(`
      SELECT TOP 6 place_id, name, address, CAST(latitude AS FLOAT) AS latitude, CAST(longitude AS FLOAT) AS longitude
      FROM dbo.places
      WHERE status = 'ACTIVE'
        AND latitude IS NOT NULL
        AND longitude IS NOT NULL
        AND (
          name LIKE N'%Bà Nà%'
          OR name LIKE N'%Mỹ Khê%'
          OR name LIKE N'%Sơn Trà%'
          OR name LIKE N'%Ngũ Hành Sơn%'
          OR name LIKE N'%Cầu Rồng%'
        )
      ORDER BY avg_rating DESC, review_count DESC
    `);

    for (const row of rows.recordset) {
      if (row.latitude !== null && row.longitude !== null && isWithinBounds(row.latitude, row.longitude)) {
        presets.push({
          placeId: row.place_id,
          name: row.name,
          areaLabel: `${row.name} (Tọa độ đã xác minh)`,
          scope: 'PLACE',
          latitude: Number(row.latitude.toFixed(4)),
          longitude: Number(row.longitude.toFixed(4)),
        });
      }
    }
  } catch {
    // Trả tối thiểu mốc thành phố nếu DB không khả dụng
  }

  return presets;
}
