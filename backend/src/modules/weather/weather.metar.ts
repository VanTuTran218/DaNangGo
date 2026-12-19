import { getVietnamToday } from './weather.timezone';
import type { NormalizedWeatherResponse } from './weather.types';
import type { WeatherFetcher } from './weather.service';

export const VVDN_STATION = {
  icaoId: 'VVDN',
  name: 'Trạm Sân bay Đà Nẵng (VVDN)',
  latitude: 16.044,
  longitude: 108.199,
  maxRadiusKm: 15,
} as const;

const METAR_TIMEOUT_MS = Number(process.env.WEATHER_METAR_TIMEOUT_MS || 3000);
const METAR_CACHE_TTL_MS = Number(process.env.WEATHER_METAR_CACHE_TTL_MS || 5 * 60 * 1000);
const METAR_FORCE_MIN_MS = Number(process.env.WEATHER_FORCE_REFRESH_MIN_MS || 15 * 1000);
const METAR_MAX_AGE_MS = 90 * 60 * 1000; // Chỉ dùng quan trắc sân bay trong vòng 90 phút gần nhất
const METAR_USER_AGENT =
  process.env.WEATHER_METNO_USER_AGENT || 'DaNangGo/1.0 (+https://dananggo.me; contact@dananggo.me)';

export interface MetarCloudLayer {
  cover?: string | null;
  base?: number | null;
}

export interface RawMetarRecord {
  icaoId?: string;
  reportTime?: string;
  obsTime?: number;
  temp?: number | null;
  dewp?: number | null;
  wdir?: number | string | null;
  wspd?: number | null;
  wgst?: number | null;
  visib?: number | string | null;
  wxString?: string | null;
  rawOb?: string | null;
  cover?: string | null;
  clouds?: MetarCloudLayer[] | null;
}

export interface ParsedMetarObservation {
  icaoId: string;
  reportTimeIso: string;
  localTimeIso: string;
  obsMs: number;
  temperature: number | null;
  dewpoint: number | null;
  humidity: number | null;
  windSpeedKmh: number | null;
  windGustsKmh: number | null;
  weatherCode: number | null;
  hasPrecipitation: boolean;
  rawOb: string | null;
}

interface MetarCacheEntry {
  observation: ParsedMetarObservation | null;
  storedAtMs: number;
}

let metarCache: MetarCacheEntry | null = null;
let inFlightMetar: Promise<ParsedMetarObservation | null> | null = null;

export function clearMetarCache(): void {
  metarCache = null;
  inFlightMetar = null;
}

function round1(val: number): number {
  return Math.round(val * 10) / 10;
}

function toFinite(val: unknown): number | null {
  return typeof val === 'number' && Number.isFinite(val) ? val : null;
}

export function distanceKm(lat1: number, lon1: number, lat2: number, lon2: number): number {
  const toRad = (deg: number) => (deg * Math.PI) / 180;
  const R = 6371;
  const dLat = toRad(lat2 - lat1);
  const dLon = toRad(lon2 - lon1);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLon / 2) ** 2;
  return 2 * R * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

export function isWithinVvdnRadius(lat: number, lon: number): boolean {
  return distanceKm(lat, lon, VVDN_STATION.latitude, VVDN_STATION.longitude) <= VVDN_STATION.maxRadiusKm;
}

function computeRelativeHumidity(tempC: number | null, dewpC: number | null): number | null {
  if (tempC === null || dewpC === null) return null;
  const num = Math.exp((17.625 * dewpC) / (243.04 + dewpC));
  const den = Math.exp((17.625 * tempC) / (243.04 + tempC));
  if (!Number.isFinite(num) || !Number.isFinite(den) || den <= 0) return null;
  return Math.max(1, Math.min(100, Math.round((100 * num) / den)));
}

function computeApparentTemp(
  tempC: number | null,
  humidityPct: number | null,
  windKmh: number | null,
): number | null {
  if (tempC === null) return null;
  const rh = humidityPct ?? 72;
  const wsMs = windKmh !== null ? windKmh / 3.6 : 1.5;
  const vaporPressure = (rh / 100) * 6.105 * Math.exp((17.27 * tempC) / (237.7 + tempC));
  return round1(tempC + 0.33 * vaporPressure - 0.7 * wsMs - 4.0);
}

function utcMsToVietnamLocalIso(ms: number): string {
  const vn = new Date(ms + 7 * 60 * 60 * 1000);
  const yyyy = vn.getUTCFullYear();
  const mm = String(vn.getUTCMonth() + 1).padStart(2, '0');
  const dd = String(vn.getUTCDate()).padStart(2, '0');
  const hh = String(vn.getUTCHours()).padStart(2, '0');
  const min = String(vn.getUTCMinutes()).padStart(2, '0');
  return `${yyyy}-${mm}-${dd}T${hh}:${min}`;
}

function parseVisibilityMiles(visib: number | string | null | undefined): number | null {
  if (typeof visib === 'number' && Number.isFinite(visib)) return visib;
  if (typeof visib === 'string') {
    const cleaned = visib.replace('+', '').trim();
    const num = Number(cleaned);
    if (Number.isFinite(num)) return num;
  }
  return null;
}

function resolveSkyCover(raw: RawMetarRecord): string {
  const rank: Record<string, number> = {
    CAVOK: 0,
    CLR: 0,
    SKC: 0,
    NSC: 0,
    NCD: 0,
    FEW: 1,
    SCT: 2,
    BKN: 3,
    OVC: 4,
    OVX: 4,
  };

  let bestCode = typeof raw.cover === 'string' ? raw.cover.trim().toUpperCase() : '';
  let bestRank = bestCode in rank ? rank[bestCode] : -1;

  if (Array.isArray(raw.clouds)) {
    for (const layer of raw.clouds) {
      const code = typeof layer?.cover === 'string' ? layer.cover.trim().toUpperCase() : '';
      if (code in rank && rank[code] > bestRank) {
        bestCode = code;
        bestRank = rank[code];
      }
    }
  }

  if (bestRank < 0 && typeof raw.rawOb === 'string') {
    if (/\bCAVOK\b|\bSKC\b|\bCLR\b|\bNSC\b/.test(raw.rawOb)) return 'CAVOK';
    if (/\bOVC\d{3}\b/.test(raw.rawOb)) return 'OVC';
    if (/\bBKN\d{3}\b/.test(raw.rawOb)) return 'BKN';
    if (/\bSCT\d{3}\b/.test(raw.rawOb)) return 'SCT';
    if (/\bFEW\d{3}\b/.test(raw.rawOb)) return 'FEW';
  }

  return bestCode;
}

export function mapMetarToWmoCode(raw: RawMetarRecord): {
  weatherCode: number | null;
  hasPrecipitation: boolean;
} {
  const wx = typeof raw.wxString === 'string' ? raw.wxString.trim().toUpperCase() : '';
  const tokens = wx ? wx.split(/\s+/).filter(Boolean) : [];
  const activeTokens = tokens.filter((t) => !t.startsWith('VC'));

  // 1. Giông bão (Thunderstorm)
  const tsToken = activeTokens.find((t) => t.includes('TS'));
  if (tsToken) {
    if (tsToken.includes('GR') || tsToken.includes('GS')) {
      return { weatherCode: 96, hasPrecipitation: true };
    }
    return { weatherCode: 95, hasPrecipitation: true };
  }

  // 2. Mưa rào (Showers)
  const shraToken = activeTokens.find((t) => t.includes('SH') && t.includes('RA'));
  if (shraToken) {
    if (shraToken.startsWith('+')) return { weatherCode: 82, hasPrecipitation: true };
    if (shraToken.startsWith('-')) return { weatherCode: 80, hasPrecipitation: true };
    return { weatherCode: 81, hasPrecipitation: true };
  }

  // 3. Mưa (Rain)
  const raToken = activeTokens.find((t) => t.includes('RA'));
  if (raToken) {
    if (raToken.startsWith('+')) return { weatherCode: 65, hasPrecipitation: true };
    if (raToken.startsWith('-')) return { weatherCode: 61, hasPrecipitation: true };
    return { weatherCode: 63, hasPrecipitation: true };
  }

  // 4. Mưa phùn (Drizzle)
  const dzToken = activeTokens.find((t) => t.includes('DZ'));
  if (dzToken) {
    if (dzToken.startsWith('+')) return { weatherCode: 55, hasPrecipitation: true };
    if (dzToken.startsWith('-')) return { weatherCode: 51, hasPrecipitation: true };
    return { weatherCode: 53, hasPrecipitation: true };
  }

  // 5. Sương mù (Fog / Mist với tầm nhìn kém)
  if (activeTokens.some((t) => t.includes('FG'))) {
    return { weatherCode: 45, hasPrecipitation: false };
  }
  const visibMiles = parseVisibilityMiles(raw.visib);
  if (activeTokens.some((t) => t.includes('BR') || t.includes('HZ')) && visibMiles !== null && visibMiles < 3) {
    return { weatherCode: 45, hasPrecipitation: false };
  }

  // 6. Không mưa — phân loại theo độ che phủ mây quan trắc thực tế tại sân bay
  const cover = resolveSkyCover(raw);
  if (cover === 'CAVOK' || cover === 'CLR' || cover === 'SKC' || cover === 'NSC' || cover === 'NCD') {
    return { weatherCode: 0, hasPrecipitation: false };
  }
  if (cover === 'FEW') return { weatherCode: 1, hasPrecipitation: false };
  if (cover === 'SCT') return { weatherCode: 2, hasPrecipitation: false };
  if (cover === 'BKN' || cover === 'OVC' || cover === 'OVX') {
    return { weatherCode: 3, hasPrecipitation: false };
  }

  return { weatherCode: null, hasPrecipitation: false };
}

export function parseMetarRecord(raw: RawMetarRecord, now: Date): ParsedMetarObservation | null {
  let obsMs = Number.NaN;
  if (typeof raw.reportTime === 'string') {
    obsMs = Date.parse(raw.reportTime);
  }
  if (!Number.isFinite(obsMs) && typeof raw.obsTime === 'number' && Number.isFinite(raw.obsTime)) {
    obsMs = raw.obsTime * 1000;
  }
  if (!Number.isFinite(obsMs)) return null;

  // Bỏ qua bản tin quá cũ (> 90 phút) hoặc lệch tương lai bất thường
  if (Math.abs(now.getTime() - obsMs) > METAR_MAX_AGE_MS) {
    return null;
  }

  const temperature = toFinite(raw.temp);
  const dewpoint = toFinite(raw.dewp);
  const humidity = computeRelativeHumidity(temperature, dewpoint);
  const wspdKt = toFinite(raw.wspd);
  const wgstKt = toFinite(raw.wgst);
  const windSpeedKmh = wspdKt !== null ? round1(wspdKt * 1.852) : null;
  const windGustsKmh = wgstKt !== null ? round1(wgstKt * 1.852) : null;
  const { weatherCode, hasPrecipitation } = mapMetarToWmoCode(raw);

  if (temperature === null && weatherCode === null) return null;

  return {
    icaoId: raw.icaoId || VVDN_STATION.icaoId,
    reportTimeIso: new Date(obsMs).toISOString(),
    localTimeIso: utcMsToVietnamLocalIso(obsMs),
    obsMs,
    temperature,
    dewpoint,
    humidity,
    windSpeedKmh,
    windGustsKmh,
    weatherCode,
    hasPrecipitation,
    rawOb: typeof raw.rawOb === 'string' ? raw.rawOb : null,
  };
}

export function buildVvdnMetarUrl(): string {
  return (
    process.env.WEATHER_METAR_URL ||
    `https://aviationweather.gov/api/data/metar?ids=${VVDN_STATION.icaoId}&format=json`
  );
}

export async function fetchVvdnMetarObservation(options: {
  fetcher: WeatherFetcher;
  now: Date;
  forceRefresh?: boolean;
}): Promise<ParsedMetarObservation | null> {
  const nowMs = options.now.getTime();
  const ttl = options.forceRefresh ? METAR_FORCE_MIN_MS : METAR_CACHE_TTL_MS;

  if (metarCache && nowMs - metarCache.storedAtMs <= ttl) {
    if (metarCache.observation && Math.abs(nowMs - metarCache.observation.obsMs) > METAR_MAX_AGE_MS) {
      return null;
    }
    return metarCache.observation;
  }

  if (inFlightMetar) {
    return inFlightMetar;
  }

  const run = (async (): Promise<ParsedMetarObservation | null> => {
    try {
      const response = await options.fetcher(buildVvdnMetarUrl(), {
        method: 'GET',
        signal: AbortSignal.timeout(METAR_TIMEOUT_MS),
        headers: {
          Accept: 'application/json',
          'User-Agent': METAR_USER_AGENT,
        },
      });
      if (!response.ok) return null;
      const body = (await response.json()) as unknown;
      const first: RawMetarRecord | null = Array.isArray(body)
        ? ((body[0] as RawMetarRecord | undefined) ?? null)
        : body && typeof body === 'object'
          ? (body as RawMetarRecord)
          : null;
      if (!first) return null;
      const parsed = parseMetarRecord(first, options.now);
      metarCache = { observation: parsed, storedAtMs: nowMs };
      return parsed;
    } catch {
      return null;
    } finally {
      inFlightMetar = null;
    }
  })();

  inFlightMetar = run;
  return run;
}

/**
 * Hiệu chỉnh dữ liệu thời tiết hiện tại bằng quan trắc thực tế từ Trạm khí tượng Sân bay Quốc tế Đà Nẵng (VVDN),
 * giúp tránh tình trạng mô hình dự báo (Open-Meteo) báo "mưa phùn ảo" 0.03mm khi ngoài trời đang nắng ráo.
 */
export function applyMetarObservation(
  base: NormalizedWeatherResponse,
  obs: ParsedMetarObservation,
  describeWmoCode: (code: number | null, isDay?: boolean | null) => string,
  now: Date,
): NormalizedWeatherResponse {
  if (!base.current) return base;

  const vnDate = new Date(now.getTime() + 7 * 60 * 60 * 1000);
  const currentHourVN = vnDate.getUTCHours();
  const todayVN = getVietnamToday(now);

  const isDay =
    base.current.isDay !== undefined && base.current.isDay !== null
      ? base.current.isDay
      : currentHourVN >= 6 && currentHourVN < 18;

  const temperature = obs.temperature ?? base.current.temperature;
  const humidity = obs.humidity ?? base.current.humidity;
  const windSpeed = obs.windSpeedKmh ?? base.current.windSpeed;
  const windGusts = obs.windGustsKmh ?? base.current.windGusts;
  const weatherCode = obs.weatherCode ?? base.current.weatherCode;
  const apparentTemperature =
    obs.temperature !== null
      ? computeApparentTemp(temperature, humidity, windSpeed)
      : base.current.apparentTemperature;

  let precipitation = base.current.precipitation;
  let precipitationProbability = base.current.precipitationProbability;

  if (!obs.hasPrecipitation) {
    // Quan trắc thực tế khẳng định hiện tại KHÔNG mưa
    precipitation = 0;
    if (precipitationProbability !== null) {
      if (weatherCode !== null && weatherCode <= 1) {
        precipitationProbability = Math.min(precipitationProbability, 25);
      } else if (weatherCode !== null && weatherCode <= 3) {
        precipitationProbability = Math.min(precipitationProbability, 35);
      }
    }
  } else {
    // Quan trắc thực tế đang có mưa/giông -> đảm bảo xác suất phản ánh thực tế
    const minProb = weatherCode !== null && weatherCode >= 95 ? 85 : 70;
    precipitationProbability =
      precipitationProbability !== null ? Math.max(precipitationProbability, minProb) : minProb;
  }

  const updatedCurrent = {
    ...base.current,
    time: obs.localTimeIso,
    isDay,
    temperature,
    apparentTemperature,
    humidity,
    windSpeed,
    windGusts,
    weatherCode,
    description: describeWmoCode(weatherCode, isDay),
    precipitation,
    precipitationProbability,
  };

  // Đồng bộ khung giờ "Bây giờ" trong dự báo theo giờ để khớp 100% với trạng thái thực tế
  const updatedHourly = base.hourly.map((slot) => {
    if (slot.date !== todayVN || slot.hour !== currentHourVN) return slot;
    return {
      ...slot,
      isDay,
      temperature: temperature ?? slot.temperature,
      weatherCode: weatherCode ?? slot.weatherCode,
      description: describeWmoCode(weatherCode ?? slot.weatherCode, isDay),
      precipitation: !obs.hasPrecipitation ? 0 : slot.precipitation,
      precipitationProbability:
        precipitationProbability !== null ? precipitationProbability : slot.precipitationProbability,
      windSpeed: windSpeed ?? slot.windSpeed,
    };
  });

  const baseSourceName = base.source.name.includes('VVDN')
    ? base.source.name
    : `${VVDN_STATION.name} + ${base.source.name}`;
  const baseAttribution = base.source.attribution.includes('VVDN')
    ? base.source.attribution
    : `Quan trắc thực tế METAR VVDN (NOAA) & ${base.source.attribution}`;

  return {
    ...base,
    providerUpdatedAt: obs.reportTimeIso,
    source: {
      ...base.source,
      name: baseSourceName,
      attribution: baseAttribution,
    },
    current: updatedCurrent,
    hourly: updatedHourly,
  };
}
