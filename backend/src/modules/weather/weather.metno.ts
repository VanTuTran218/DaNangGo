import {
  VIETNAM_TIMEZONE,
  formatDayLabelVN,
  hourToPeriod,
} from './weather.timezone';
import type {
  NormalizedWeatherResponse,
  WeatherCurrent,
  WeatherDailyItem,
  WeatherHourlyItem,
  WeatherLocationInfo,
  WeatherSourceInfo,
} from './weather.types';

export const MET_NORWAY_SOURCE: WeatherSourceInfo = {
  name: 'MET Norway (Yr.no)',
  url: 'https://www.yr.no/',
  license: 'CC BY 4.0',
  attribution: 'Weather data by MET Norway / Yr.no (CC BY 4.0)',
};

const MET_NORWAY_USER_AGENT =
  process.env.WEATHER_METNO_USER_AGENT || 'DaNangGo/1.0 (+https://dananggo.me; contact@dananggo.me)';

export interface MetNoTimeseriesEntry {
  time: string;
  data?: {
    instant?: {
      details?: {
        air_temperature?: number;
        relative_humidity?: number;
        wind_speed?: number;
        wind_speed_of_gust?: number;
      };
    };
    next_1_hours?: {
      summary?: { symbol_code?: string };
      details?: {
        precipitation_amount?: number;
        probability_of_precipitation?: number;
      };
    };
    next_6_hours?: {
      summary?: { symbol_code?: string };
      details?: {
        precipitation_amount?: number;
        air_temperature_max?: number;
        air_temperature_min?: number;
        probability_of_precipitation?: number;
      };
    };
    next_12_hours?: {
      summary?: { symbol_code?: string };
      details?: {
        probability_of_precipitation?: number;
      };
    };
  };
}

export interface MetNoPayload {
  properties?: {
    meta?: {
      updated_at?: string;
    };
    timeseries?: MetNoTimeseriesEntry[];
  };
}

export function buildMetNorwayUrl(lat: number, lon: number): string {
  const baseUrl =
    process.env.WEATHER_METNO_BASE_URL ||
    'https://api.met.no/weatherapi/locationforecast/2.0/compact';
  const url = new URL(baseUrl);
  // MET Norway recommends max 4 decimals
  url.searchParams.set('lat', lat.toFixed(4));
  url.searchParams.set('lon', lon.toFixed(4));
  return url.toString();
}

export function getMetNorwayHeaders(): Record<string, string> {
  return {
    Accept: 'application/json',
    'User-Agent': MET_NORWAY_USER_AGENT,
  };
}

/**
 * Map MET Norway symbol_code (e.g. "partlycloudy_day", "heavyrainshowersandthunder_night")
 * to standard WMO weather interpretation code (0-99) and isDay flag.
 */
export function mapMetNoSymbolToWmo(symbolCode?: string | null): {
  weatherCode: number | null;
  isDay: boolean | null;
} {
  if (!symbolCode) return { weatherCode: null, isDay: null };

  let isDay: boolean | null = null;
  let base = symbolCode;
  if (symbolCode.endsWith('_day')) {
    isDay = true;
    base = symbolCode.slice(0, -4);
  } else if (symbolCode.endsWith('_night')) {
    isDay = false;
    base = symbolCode.slice(0, -6);
  } else if (symbolCode.endsWith('_polartwilight')) {
    isDay = true;
    base = symbolCode.slice(0, -14);
  }

  if (base.includes('thunder')) {
    if (base.includes('heavy')) return { weatherCode: 99, isDay };
    return { weatherCode: 95, isDay };
  }
  if (base === 'clearsky') return { weatherCode: 0, isDay };
  if (base === 'fair') return { weatherCode: 1, isDay };
  if (base === 'partlycloudy') return { weatherCode: 2, isDay };
  if (base === 'cloudy') return { weatherCode: 3, isDay };
  if (base === 'fog') return { weatherCode: 45, isDay };

  if (base.includes('snow')) {
    if (base.includes('heavy')) return { weatherCode: 75, isDay };
    if (base.includes('light')) return { weatherCode: 71, isDay };
    return { weatherCode: 73, isDay };
  }
  if (base.includes('sleet')) {
    if (base.includes('heavy')) return { weatherCode: 67, isDay };
    return { weatherCode: 66, isDay };
  }
  if (base.includes('rainshowers')) {
    if (base.includes('heavy')) return { weatherCode: 82, isDay };
    if (base.includes('light')) return { weatherCode: 80, isDay };
    return { weatherCode: 81, isDay };
  }
  if (base.includes('rain')) {
    if (base.includes('heavy')) return { weatherCode: 65, isDay };
    if (base.includes('light')) return { weatherCode: 61, isDay };
    return { weatherCode: 63, isDay };
  }

  return { weatherCode: 2, isDay };
}

function round1(val: number): number {
  return Math.round(val * 10) / 10;
}

/**
 * Australian/Steadman Apparent Temperature (feels-like) from T (°C), RH (%), windSpeed (m/s).
 */
function computeApparentTemp(
  tempC: number | null,
  humidityPct: number | null,
  windMs: number | null
): number | null {
  if (tempC === null) return null;
  const rh = humidityPct ?? 70;
  const ws = windMs ?? 2;
  const vaporPressure = (rh / 100) * 6.105 * Math.exp((17.27 * tempC) / (237.7 + tempC));
  return round1(tempC + 0.33 * vaporPressure - 0.7 * ws - 4.0);
}

/**
 * Estimate rain probability (0-100%) when compact endpoint omits probability_of_precipitation.
 */
function estimatePrecipProb(
  explicitProb: number | undefined,
  precipMm: number | null,
  weatherCode: number | null
): number | null {
  if (typeof explicitProb === 'number' && Number.isFinite(explicitProb)) {
    return Math.round(explicitProb);
  }
  if (precipMm !== null) {
    if (precipMm >= 5) return 90;
    if (precipMm >= 1.5) return 75;
    if (precipMm >= 0.3) return 55;
    if (precipMm > 0) return 35;
  }
  if (weatherCode !== null) {
    if (weatherCode >= 95) return 85;
    if ((weatherCode >= 61 && weatherCode <= 67) || (weatherCode >= 80 && weatherCode <= 82)) {
      return 70;
    }
    if (weatherCode >= 51 && weatherCode <= 57) return 50;
    if (weatherCode === 3) return 20;
    if (weatherCode === 2) return 10;
    if (weatherCode <= 1) return 5;
  }
  return null;
}

/**
 * Convert a UTC ISO timestamp to Vietnam local date/hour ("YYYY-MM-DD", 0..23, "YYYY-MM-DDTHH:00").
 */
function utcIsoToVietnamParts(iso: string): {
  date: string;
  hour: number;
  localIso: string;
} | null {
  const d = new Date(iso);
  if (Number.isNaN(d.getTime())) return null;
  const vnDate = new Date(d.getTime() + 7 * 60 * 60 * 1000);
  const yyyy = vnDate.getUTCFullYear();
  const mm = String(vnDate.getUTCMonth() + 1).padStart(2, '0');
  const dd = String(vnDate.getUTCDate()).padStart(2, '0');
  const hh = vnDate.getUTCHours();
  const hhStr = String(hh).padStart(2, '0');
  const date = `${yyyy}-${mm}-${dd}`;
  return { date, hour: hh, localIso: `${date}T${hhStr}:00` };
}

function toFinite(val: unknown): number | null {
  return typeof val === 'number' && Number.isFinite(val) ? val : null;
}

export function normalizeMetNorwayPayload(
  raw: MetNoPayload,
  location: WeatherLocationInfo,
  describeWmoCode: (code: number | null, isDay?: boolean | null) => string,
  options: {
    requestedDate: string | null;
    startDate: string;
    endDate: string;
    days: number;
    fetchedAt: string;
    now: Date;
  }
): NormalizedWeatherResponse {
  const series = raw.properties?.timeseries ?? [];
  const updatedAt = raw.properties?.meta?.updated_at ?? null;

  const hourly: WeatherHourlyItem[] = [];
  const dailyBuckets = new Map<
    string,
    {
      temps: number[];
      codes: number[];
      precipSum: number;
      precipProbs: number[];
      windMax: number[];
    }
  >();

  let current: WeatherCurrent | null = null;
  const nowMs = options.now.getTime();
  let closestDiffMs = Number.POSITIVE_INFINITY;

  for (const entry of series) {
    const parts = utcIsoToVietnamParts(entry.time);
    if (!parts) continue;
    if (parts.date < options.startDate || parts.date > options.endDate) continue;

    const instant = entry.data?.instant?.details;
    const next1h = entry.data?.next_1_hours;
    const next6h = entry.data?.next_6_hours;
    const next12h = entry.data?.next_12_hours;

    const symbol =
      next1h?.summary?.symbol_code ??
      next6h?.summary?.symbol_code ??
      next12h?.summary?.symbol_code ??
      null;
    const { weatherCode, isDay: symbolIsDay } = mapMetNoSymbolToWmo(symbol);
    const isDay = symbolIsDay ?? (parts.hour >= 6 && parts.hour < 18);

    const temp = toFinite(instant?.air_temperature);
    const humidity = toFinite(instant?.relative_humidity);
    const windMs = toFinite(instant?.wind_speed);
    const gustMs = toFinite(instant?.wind_speed_of_gust);
    const windKmh = windMs !== null ? round1(windMs * 3.6) : null;
    const gustKmh = gustMs !== null ? round1(gustMs * 3.6) : null;

    const precip1h = toFinite(next1h?.details?.precipitation_amount);
    const precip6h = toFinite(next6h?.details?.precipitation_amount);
    const precip = precip1h ?? (precip6h !== null ? round1(precip6h / 6) : 0);

    const precipProb = estimatePrecipProb(
      next1h?.details?.probability_of_precipitation ??
        next6h?.details?.probability_of_precipitation ??
        next12h?.details?.probability_of_precipitation,
      precip1h ?? precip6h,
      weatherCode
    );

    hourly.push({
      time: parts.localIso,
      date: parts.date,
      hour: parts.hour,
      hourLabel: `${String(parts.hour).padStart(2, '0')}:00`,
      period: hourToPeriod(parts.hour),
      isDay,
      temperature: temp !== null ? round1(temp) : null,
      weatherCode,
      description: describeWmoCode(weatherCode, isDay),
      precipitationProbability: precipProb,
      precipitation: precip,
      windSpeed: windKmh,
    });

    // Pick closest entry to `now` as `current`
    const entryMs = new Date(entry.time).getTime();
    const diff = Math.abs(entryMs - nowMs);
    if (diff < closestDiffMs) {
      closestDiffMs = diff;
      current = {
        time: parts.localIso,
        isDay,
        temperature: temp !== null ? round1(temp) : null,
        apparentTemperature: computeApparentTemp(temp, humidity, windMs),
        weatherCode,
        description: describeWmoCode(weatherCode, isDay),
        precipitationProbability: precipProb,
        precipitation: precip,
        windSpeed: windKmh,
        windGusts: gustKmh,
        humidity: humidity !== null ? Math.round(humidity) : null,
      };
    }

    // Aggregate into daily bucket
    let bucket = dailyBuckets.get(parts.date);
    if (!bucket) {
      bucket = { temps: [], codes: [], precipSum: 0, precipProbs: [], windMax: [] };
      dailyBuckets.set(parts.date, bucket);
    }
    if (temp !== null) bucket.temps.push(temp);
    if (typeof next6h?.details?.air_temperature_max === 'number') {
      bucket.temps.push(next6h.details.air_temperature_max);
    }
    if (typeof next6h?.details?.air_temperature_min === 'number') {
      bucket.temps.push(next6h.details.air_temperature_min);
    }
    if (weatherCode !== null) bucket.codes.push(weatherCode);
    if (precip1h !== null) {
      bucket.precipSum += precip1h;
    } else if (precip6h !== null) {
      bucket.precipSum += precip6h;
    }
    if (precipProb !== null) bucket.precipProbs.push(precipProb);
    if (windKmh !== null) bucket.windMax.push(windKmh);
  }

  const daily: WeatherDailyItem[] = Array.from(dailyBuckets.entries())
    .sort(([a], [b]) => a.localeCompare(b))
    .slice(0, options.days)
    .map(([dateStr, bucket]) => {
      // Pick the most significant weather code for the day (highest severity WMO code)
      const weatherCode =
        bucket.codes.length > 0 ? Math.max(...bucket.codes) : null;
      return {
        date: dateStr,
        dayLabel: formatDayLabelVN(dateStr, options.now),
        weatherCode,
        description: describeWmoCode(weatherCode),
        tempMin: bucket.temps.length > 0 ? round1(Math.min(...bucket.temps)) : null,
        tempMax: bucket.temps.length > 0 ? round1(Math.max(...bucket.temps)) : null,
        precipitationProbabilityMax:
          bucket.precipProbs.length > 0 ? Math.max(...bucket.precipProbs) : null,
        precipitationSum: round1(bucket.precipSum),
        windSpeedMax: bucket.windMax.length > 0 ? round1(Math.max(...bucket.windMax)) : null,
      };
    });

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
    providerUpdatedAt: updatedAt,
    stale: false,
    staleReason: null,
    source: { ...MET_NORWAY_SOURCE },
    current,
    hourly,
    daily,
    alerts: {
      state: 'UNAVAILABLE',
      scope: 'Việt Nam / Đà Nẵng',
      message:
        'Nguồn MET Norway không cung cấp dữ liệu cảnh báo thiên tai chính thức tại Việt Nam. Vui lòng theo dõi Trung tâm Dự báo Khí tượng Thủy văn Quốc gia (nchmf.gov.vn) để cập nhật cảnh báo bão, lũ, giông lốc.',
      source: 'MET Norway / Yr.no (không hỗ trợ cảnh báo chính thức tại Việt Nam)',
      items: [],
    },
    marineAvailable: false,
  };
}
