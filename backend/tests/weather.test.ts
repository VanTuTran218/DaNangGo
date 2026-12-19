import test from 'node:test';
import assert from 'node:assert/strict';
import { randomUUID } from 'node:crypto';
import { connectDB, closeDB } from '../src/config/db';
import {
  clearWeatherCache,
  getWeatherForecast,
  type WeatherFetcher,
} from '../src/modules/weather/weather.service';
import {
  addDaysVN,
  getVietnamToday,
  parseWeatherDateQuery,
} from '../src/modules/weather/weather.timezone';
import { processUserMessage } from '../src/modules/chat/chat.service';
import { normalize } from '../src/modules/ai/ai.rules';

test('weather intent nhận câu hỏi trú mưa và tìm mái che', async () => {
  const { isWeatherQuestion } = await import('../src/modules/chat/chat.weather');
  assert.equal(isWeatherQuestion('Trời mưa ở Đà Nẵng thì đi đâu?'), true);
  assert.equal(isWeatherQuestion('Tìm nơi có mái che khi trời mưa.'), true);
  assert.equal(isWeatherQuestion('Ngày mai có nắng không?'), true);
  assert.equal(isWeatherQuestion('Mùa nào đi Đà Nẵng đẹp nhất?'), true);
});

function buildOpenMeteoPayload(baseDate: string, opts?: {
  nullCurrentTemp?: boolean;
  rainy?: boolean;
  hot?: boolean;
}) {
  const days = Array.from({ length: 7 }, (_, i) => addDaysVN(baseDate, i));
  const hourlyTimes: string[] = [];
  const hourlyTemp: (number | null)[] = [];
  const hourlyCode: (number | null)[] = [];
  const hourlyProb: (number | null)[] = [];
  const hourlyPrecip: (number | null)[] = [];
  const hourlyWind: (number | null)[] = [];

  for (const d of days) {
    for (let h = 0; h < 24; h++) {
      const hh = String(h).padStart(2, '0');
      hourlyTimes.push(`${d}T${hh}:00`);
      const temp = opts?.hot ? 37 : opts?.rainy ? 25 : 29;
      hourlyTemp.push(h === 12 && opts?.nullCurrentTemp ? null : temp);
      hourlyCode.push(opts?.rainy ? 63 : 2);
      hourlyProb.push(opts?.rainy ? 85 : 15);
      hourlyPrecip.push(opts?.rainy ? 6.4 : 0);
      hourlyWind.push(opts?.rainy ? 28 : 14);
    }
  }

  return {
    latitude: 16.0544,
    longitude: 108.2022,
    generationtime_ms: 1.5,
    timezone: 'Asia/Ho_Chi_Minh',
    current: {
      time: `${baseDate}T10:00`,
      temperature_2m: opts?.nullCurrentTemp ? null : opts?.hot ? 36.5 : 28.4,
      apparent_temperature: opts?.nullCurrentTemp ? null : 31.2,
      relative_humidity_2m: 78,
      weather_code: opts?.rainy ? 63 : 2,
      precipitation: opts?.rainy ? 3.2 : 0,
      wind_speed_10m: opts?.rainy ? 26 : 12,
      wind_gusts_10m: opts?.rainy ? 40 : 20,
    },
    hourly: {
      time: hourlyTimes,
      temperature_2m: hourlyTemp,
      weather_code: hourlyCode,
      precipitation_probability: hourlyProb,
      precipitation: hourlyPrecip,
      wind_speed_10m: hourlyWind,
    },
    daily: {
      time: days,
      weather_code: days.map(() => (opts?.rainy ? 63 : 2)),
      temperature_2m_max: days.map(() => (opts?.hot ? 38 : opts?.rainy ? 27 : 31)),
      temperature_2m_min: days.map(() => (opts?.hot ? 28 : opts?.rainy ? 23 : 25)),
      precipitation_probability_max: days.map(() => (opts?.rainy ? 85 : 20)),
      precipitation_sum: days.map(() => (opts?.rainy ? 24.5 : 0.4)),
      wind_speed_10m_max: days.map(() => (opts?.rainy ? 30 : 16)),
    },
  };
}

function makeMockFetcher(
  payloadFactory: (url: string) => { status?: number; body?: unknown; error?: Error }
): WeatherFetcher {
  return async (url: string) => {
    const res = payloadFactory(url);
    if (res.error) throw res.error;
    const status = res.status ?? 200;
    return new Response(JSON.stringify(res.body ?? {}), {
      status,
      headers: { 'Content-Type': 'application/json' },
    });
  };
}

test('timezone helper handles Vietnam midnight boundary (UTC+7)', () => {
  // 2026-11-13 17:30 UTC === 2026-11-14 00:30 Asia/Ho_Chi_Minh
  const lateUtc = new Date('2026-11-13T17:30:00.000Z');
  assert.equal(getVietnamToday(lateUtc), '2026-11-14');

  // 2026-11-13 16:30 UTC === 2026-11-13 23:30 Asia/Ho_Chi_Minh
  const beforeMidnightUtc = new Date('2026-11-13T16:30:00.000Z');
  assert.equal(getVietnamToday(beforeMidnightUtc), '2026-11-13');

  const weekend = parseWeatherDateQuery(normalize('Thời tiết cuối tuần như thế nào?'), new Date('2026-11-12T03:00:00.000Z')); // Thursday
  assert.ok(weekend.label?.startsWith('cuối tuần'));
  assert.deepEqual(weekend.dates, ['2026-11-14', '2026-11-15']);
});

test('weather service normalizes fields, preserves null, and distinguishes UNAVAILABLE alerts', async () => {
  clearWeatherCache();
  const now = new Date('2026-11-13T11:17:00.000Z');
  const today = getVietnamToday(now);

  const fetcher = makeMockFetcher((url) => {
    const params = new URL(url).searchParams;
    assert.ok(params.get('current')?.split(',').includes('is_day'));
    assert.ok(params.get('hourly')?.split(',').includes('is_day'));
    const payload = buildOpenMeteoPayload(today, { nullCurrentTemp: true });
    return {
      body: {
        ...payload,
        current: { ...payload.current, time: `${today}T18:15`, weather_code: 0, is_day: 0 },
        hourly: { ...payload.hourly, is_day: [0, 1, null] },
      },
    };
  });

  const data = await getWeatherForecast({ days: 5 }, { now, fetcher });
  assert.equal(data.timezone, 'Asia/Ho_Chi_Minh');
  assert.equal(data.location.scope, 'CITY');
  assert.equal(data.current?.temperature, null);
  assert.equal(data.current?.isDay, false);
  assert.deepEqual(data.hourly.slice(0, 4).map((hour) => hour.isDay), [false, true, null, null]);
  assert.equal(data.stale, false);
  assert.ok(data.daily.length >= 5);
  assert.equal(data.alerts.state, 'UNAVAILABLE');
  assert.equal(data.marineAvailable, false);
  assert.match(data.source.attribution, /Open-Meteo/);
});

test('weather service resolves specific place coordinates and uses cache + stale cache fallback', async () => {
  clearWeatherCache();
  await connectDB();

  let calls = 0;
  let shouldFail = false;
  const t0 = new Date('2026-11-13T03:00:00.000Z');
  const today = getVietnamToday(t0);

  const fetcher = makeMockFetcher((url) => {
    calls += 1;
    if (shouldFail) return { status: 429, body: { error: true, reason: 'Rate limit' } };
    assert.match(url, /latitude=15\.998/);
    return { body: buildOpenMeteoPayload(today) };
  });

  const first = await getWeatherForecast({ place: 'Bà Nà Hills', days: 3 }, { now: t0, fetcher });
  assert.equal(first.location.scope, 'PLACE');
  assert.equal(first.stale, false);
  assert.equal(calls, 1);

  // Cache hit within TTL
  const tWithinTtl = new Date(t0.getTime() + 60_000);
  const second = await getWeatherForecast({ place: 'Bà Nà Hills', days: 3 }, { now: tWithinTtl, fetcher });
  assert.equal(second.stale, false);
  assert.equal(calls, 1);

  // After TTL (>12m) and all providers return 429 -> stale cache returned with staleReason
  shouldFail = true;
  const tAfterTtl = new Date(t0.getTime() + 15 * 60_000);
  const stale = await getWeatherForecast({ place: 'Bà Nà Hills', days: 3 }, { now: tAfterTtl, fetcher });
  assert.equal(stale.stale, true);
  assert.ok(stale.staleReason && stale.staleReason.includes('đã lưu tạm'));
  // 1 initial Open-Meteo + 1 Open-Meteo retry (429) + 1 MET Norway fallback (429)
  assert.equal(calls, 3);
});

test('weather service falls back to MET Norway on Open-Meteo 429 and uses circuit breaker + singleflight', async () => {
  clearWeatherCache();
  const t0 = new Date('2026-11-13T03:00:00.000Z'); // 10:00 VN
  const today = getVietnamToday(t0);

  const buildMetNoSample = () => ({
    properties: {
      meta: { updated_at: '2026-11-13T02:30:00Z' },
      timeseries: Array.from({ length: 48 }, (_, idx) => {
        const ts = new Date(t0.getTime() + idx * 3600_000).toISOString();
        return {
          time: ts,
          data: {
            instant: {
              details: {
                air_temperature: 28.5,
                relative_humidity: 74,
                wind_speed: 4.5, // m/s -> 16.2 km/h
              },
            },
            next_1_hours: {
              summary: { symbol_code: idx % 2 === 0 ? 'partlycloudy_day' : 'lightrainshowers_day' },
              details: { precipitation_amount: idx % 2 === 0 ? 0 : 0.8 },
            },
          },
        };
      }),
    },
  });

  let openMeteoCalls = 0;
  let metNoCalls = 0;

  const fetcher: WeatherFetcher = async (url, init) => {
    if (url.includes('open-meteo.com')) {
      openMeteoCalls += 1;
      return new Response(JSON.stringify({ error: true, reason: 'Rate limit' }), { status: 429 });
    }
    if (url.includes('api.met.no')) {
      metNoCalls += 1;
      const ua = (init?.headers as Record<string, string> | undefined)?.['User-Agent'] ?? '';
      assert.ok(ua.includes('DaNangGo'));
      return new Response(JSON.stringify(buildMetNoSample()), {
        status: 200,
        headers: { 'Content-Type': 'application/json' },
      });
    }
    throw new Error(`Unexpected URL: ${url}`);
  };

  // Singleflight: 4 concurrent requests for Đà Nẵng should only trigger 1 Open-Meteo + 1 MET Norway call
  const results = await Promise.all([
    getWeatherForecast({ days: 7 }, { now: t0, fetcher }),
    getWeatherForecast({ days: 5 }, { now: t0, fetcher }),
    getWeatherForecast({ days: 3 }, { now: t0, fetcher }),
    getWeatherForecast({ days: 7 }, { now: t0, fetcher }),
  ]);

  assert.equal(openMeteoCalls, 1);
  assert.equal(metNoCalls, 1);

  const main = results[0];
  assert.equal(main.stale, false);
  assert.equal(main.source.name, 'MET Norway (Yr.no)');
  assert.equal(main.current?.temperature, 28.5);
  assert.equal(main.current?.windSpeed, 16.2);
  assert.equal(main.current?.humidity, 74);
  assert.ok(main.current?.apparentTemperature !== null);
  assert.equal(main.daily[0]?.date, today);
  assert.ok(main.hourly.length >= 24);
  assert.equal(results[2].forecastRange.days, 3);

  // Circuit breaker: a different coordinate (Bà Nà Hills) 2 minutes later skips Open-Meteo while in 429 cooldown
  const t2 = new Date(t0.getTime() + 2 * 60_000);
  const bana = await getWeatherForecast({ lat: 15.998, lon: 107.996, days: 3 }, { now: t2, fetcher });
  assert.equal(openMeteoCalls, 1); // Did NOT hammer Open-Meteo again during cooldown
  assert.equal(metNoCalls, 2);
  assert.equal(bana.source.name, 'MET Norway (Yr.no)');
});

test('weather service throws AuthError when provider fails and no cache exists', async () => {
  clearWeatherCache();
  const fetcher = makeMockFetcher(() => ({ status: 502, body: { error: true } }));
  await assert.rejects(
    () => getWeatherForecast({ days: 3 }, { now: new Date('2026-11-13T03:00:00.000Z'), fetcher }),
    (err: unknown) => err instanceof Error && err.message.length > 0
  );
});

test('Gô handles all 10 weather acceptance prompts and edge cases via processUserMessage', async () => {
  await connectDB();
  clearWeatherCache();

  const now = new Date('2026-11-12T03:00:00.000Z'); // 2026-11-12 (Thursday) 10:00 VN
  const today = getVietnamToday(now);

  const rainyFetcher = makeMockFetcher(() => ({
    body: buildOpenMeteoPayload(today, { rainy: true }),
  }));
  const hotFetcher = makeMockFetcher(() => ({
    body: buildOpenMeteoPayload(today, { hot: true }),
  }));
  const failingFetcher = makeMockFetcher(() => ({
    error: new Error('ETIMEDOUT'),
  }));

  const guestId = `test-weather-${randomUUID()}`;

  // 1. “Hôm nay Đà Nẵng có mưa không?”
  const r1 = await processUserMessage(
    { guestId, message: 'Hôm nay Đà Nẵng có mưa không?' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r1.message.intent, 'WEATHER');
  assert.match(r1.message.content, /Open-Meteo/);
  assert.match(r1.message.content, /Đà Nẵng/);

  // 2. “Ngày mai có phù hợp để đi biển không?”
  const r2 = await processUserMessage(
    { guestId, message: 'Ngày mai có phù hợp để đi biển không?' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r2.message.intent, 'WEATHER');
  assert.match(r2.message.content, /gió|mưa/);
  assert.match(r2.message.content, /sóng|thủy triều|biển/i);

  // 3. “Tháng nào đi Đà Nẵng đẹp nhất?”
  const r3 = await processUserMessage(
    { guestId, message: 'Tháng nào đi Đà Nẵng đẹp nhất?' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r3.message.intent, 'WEATHER');
  assert.match(r3.message.content, /tắm biển|tham quan|nghỉ dưỡng/);

  // 4. “Mùa mưa nên tham quan ở đâu?”
  const r4 = await processUserMessage(
    { guestId, message: 'Mùa mưa nên tham quan ở đâu?' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r4.message.intent, 'WEATHER');
  assert.match(r4.message.content, /trong nhà|bảo tàng|chợ|tham khảo/i);

  // 5. “Có nên đi Bà Nà Hills khi trời mưa không?”
  const r5 = await processUserMessage(
    { guestId, sessionId: r1.sessionId, message: 'Có nên đi Bà Nà Hills khi trời mưa không?' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r5.message.intent, 'WEATHER');
  assert.match(r5.message.content, /Bà Nà Hills/);

  // 6. “Thời tiết cuối tuần như thế nào?”
  const r6 = await processUserMessage(
    { guestId, message: 'Thời tiết cuối tuần như thế nào?' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r6.message.intent, 'WEATHER');
  assert.match(r6.message.content, /14\/11|15\/11|2026-11-14|2026-11-15/);

  // 7a. “Tôi nên mang theo những gì?” (no prior context -> asks or gives conditional advice)
  const r7NoCtx = await processUserMessage(
    { guestId: `test-noctx-${randomUUID()}`, message: 'Tôi nên mang theo những gì?' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r7NoCtx.message.intent, 'WEATHER');
  assert.match(r7NoCtx.message.content, /ngày nào|khu vực nào|áo mưa/i);

  // 7b. “Tôi nên mang theo những gì?” (uses Bà Nà Hills context from r5 in same session)
  const r7WithCtx = await processUserMessage(
    { guestId, sessionId: r5.sessionId, message: 'Tôi nên mang theo những gì?' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r7WithCtx.message.intent, 'WEATHER');
  assert.match(r7WithCtx.message.content, /Bà Nà Hills/);

  // 8. “Trời quá nóng thì nên đi đâu?”
  clearWeatherCache();
  const r8 = await processUserMessage(
    { guestId, message: 'Trời quá nóng thì nên đi đâu?' },
    undefined,
    { weatherFetcher: hotFetcher, now }
  );
  assert.equal(r8.message.intent, 'WEATHER');
  assert.match(r8.message.content, /trong nhà|sáng sớm|chiều muộn/i);

  // 9. “Có cảnh báo thời tiết nguy hiểm không?”
  const r9 = await processUserMessage(
    { guestId, message: 'Có cảnh báo thời tiết nguy hiểm không?' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r9.message.intent, 'WEATHER');
  assert.match(r9.message.content, /không cung cấp|cảnh báo|không đồng nghĩa/i);

  // 10. “Hãy thay đổi lịch trình theo thời tiết.” (create a 2-day plan first, then change by weather)
  const planGuestId = `test-plan-${randomUUID()}`;
  const planTurn = await processUserMessage(
    {
      guestId: planGuestId,
      message: 'Lập lịch trình 2 ngày 1 đêm Đà Nẵng cho 2 người lớn tổng ngân sách 4 triệu cho cả nhóm, muốn đi biển Mỹ Khê, tham quan và ăn hải sản',
    },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.ok(planTurn.message.travelPlan, `Expected an itinerary draft in session, got: ${planTurn.message.content}`);

  const r10 = await processUserMessage(
    {
      guestId: planGuestId,
      sessionId: planTurn.sessionId,
      message: 'Hãy thay đổi lịch trình theo thời tiết.',
    },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.equal(r10.message.intent, 'MODIFY_ITINERARY');
  if (r10.message.quickReplies?.includes("Áp dụng phương án cứu lịch")) {
    assert.equal(r10.message.travelPlan, undefined);
    const applied = await processUserMessage({
      guestId: planGuestId,
      sessionId: planTurn.sessionId,
      message: "Áp dụng phương án cứu lịch",
    }, undefined, { weatherFetcher: rainyFetcher, now });
    assert.ok(applied.message.travelPlan, applied.message.content);
  } else {
    assert.ok(r10.message.travelPlan);
  }

  // Edge case: Provider failure/timeout falls back gracefully
  clearWeatherCache();
  const rErr = await processUserMessage(
    { guestId, message: 'Hôm nay Đà Nẵng có mưa không?' },
    undefined,
    { weatherFetcher: failingFetcher, now }
  );
  assert.equal(rErr.message.intent, 'WEATHER');
  assert.match(rErr.message.content, /chưa lấy được dữ liệu thời tiết|không khả dụng/i);

  // Edge case: Multi-need (weather + food) answers both
  clearWeatherCache();
  const rMulti = await processUserMessage(
    { guestId, message: 'Hôm nay Đà Nẵng có mưa không, gợi ý cho mình quán ăn ngon' },
    undefined,
    { weatherFetcher: rainyFetcher, now }
  );
  assert.match(rMulti.message.content, /Open-Meteo/);
  assert.ok(
    (rMulti.message.places && rMulti.message.places.length > 0) ||
      (rMulti.message.recommendationGroups && rMulti.message.recommendationGroups.length > 0) ||
      rMulti.message.content.includes('quán') ||
      rMulti.message.content.includes('ăn')
  );
});

test('weather service matches 15-min current time to hourly slot, supports force refresh, and syncs stale midnight cache to daytime hour', async () => {
  clearWeatherCache();
  const midnightUtc = new Date('2026-12-18T17:57:00.000Z'); // 00:57 19/12 VN
  const todayVN = getVietnamToday(midnightUtc);
  let calls = 0;
  let shouldFail = false;

  const fetcher = makeMockFetcher(() => {
    calls += 1;
    if (shouldFail) return { status: 503, body: { error: true } };
    const payload = buildOpenMeteoPayload(todayVN);
    return {
      body: {
        ...payload,
        current: {
          ...payload.current,
          time: `${todayVN}T00:45`,
          temperature_2m: 24,
          is_day: 0,
          weather_code: 1,
        },
        hourly: {
          ...payload.hourly,
          is_day: payload.hourly.time.map((t) => {
            const h = Number(t.slice(11, 13));
            return h >= 6 && h < 18 ? 1 : 0;
          }),
          temperature_2m: payload.hourly.time.map((t) => (Number(t.slice(11, 13)) === 8 ? 26.5 : 24)),
          weather_code: payload.hourly.time.map((t) => (Number(t.slice(11, 13)) === 8 ? 51 : 1)),
          precipitation_probability: payload.hourly.time.map((t) => (Number(t.slice(11, 13)) === 0 ? 5 : 65)),
          uv_index: payload.hourly.time.map((t) => (Number(t.slice(11, 13)) === 8 ? 4.2 : 0)),
        },
        daily: {
          ...payload.daily,
          sunrise: payload.daily.time.map((d) => `${d}T06:08`),
          sunset: payload.daily.time.map((d) => `${d}T17:19`),
          uv_index_max: payload.daily.time.map(() => 6.5),
        },
      },
    };
  });

  // 1) 15-minute current time (00:45) matches 00:00 hourly slot for precipitationProbability & uvIndex
  const initial = await getWeatherForecast({ days: 7 }, { now: midnightUtc, fetcher });
  assert.equal(initial.current?.precipitationProbability, 5);
  assert.equal(initial.current?.isDay, false);
  assert.equal(initial.daily[0]?.sunrise, `${todayVN}T06:08`);
  assert.equal(initial.daily[0]?.sunset, `${todayVN}T17:19`);
  assert.equal(calls, 1);

  // 2) Force refresh after 30s bypasses 5-minute TTL
  const t30s = new Date(midnightUtc.getTime() + 30_000);
  await getWeatherForecast({ days: 7, refresh: true }, { now: t30s, fetcher });
  assert.equal(calls, 2);

  // 3) At 08:31 AM VN when upstream fails, stale midnight cache syncs `current` to 08:00 daytime slot (NOT midnight moon!)
  shouldFail = true;
  const morningUtc = new Date('2026-12-19T01:31:00.000Z'); // 08:31 19/12 VN
  const staleMorning = await getWeatherForecast({ days: 7 }, { now: morningUtc, fetcher });
  assert.equal(staleMorning.stale, true);
  assert.equal(staleMorning.current?.isDay, true);
  assert.equal(staleMorning.current?.temperature, 26.5);
  assert.equal(staleMorning.current?.weatherCode, 51);
  assert.equal(staleMorning.current?.precipitationProbability, 65);
  assert.equal(staleMorning.current?.uvIndex, 4.2);
});

test('weather service sanitizes phantom Open-Meteo drizzle and fuses real VVDN METAR observation for central Da Nang', async () => {
  clearWeatherCache();
  const morningUtc = new Date('2026-12-19T01:45:00.000Z'); // 08:45 19/12 VN
  const todayVN = getVietnamToday(morningUtc);

  // 1) Ghost-drizzle sanitization when METAR is disabled (e.g. Bà Nà Hills or METAR unavailable)
  const ghostFetcher = makeMockFetcher(() => {
    const payload = buildOpenMeteoPayload(todayVN);
    return {
      body: {
        ...payload,
        current: {
          ...payload.current,
          time: `${todayVN}T08:45`,
          temperature_2m: 26,
          precipitation: 0.03,
          rain: 0,
          cloud_cover: 68,
          is_day: 1,
          weather_code: 51,
        },
        hourly: {
          ...payload.hourly,
          is_day: payload.hourly.time.map((t) => {
            const h = Number(t.slice(11, 13));
            return h >= 6 && h < 18 ? 1 : 0;
          }),
          precipitation_probability: payload.hourly.time.map((t) => {
            const h = Number(t.slice(11, 13));
            return h === 8 ? 20 : h === 12 ? 84 : 15;
          }),
          precipitation: payload.hourly.time.map((t) => {
            const h = Number(t.slice(11, 13));
            return h === 8 ? 0.03 : h === 12 ? 0.3 : 0;
          }),
          rain: payload.hourly.time.map((t) => (Number(t.slice(11, 13)) === 12 ? 0.2 : 0)),
          cloud_cover: payload.hourly.time.map(() => 65),
          weather_code: payload.hourly.time.map((t) => {
            const h = Number(t.slice(11, 13));
            return h === 8 || h === 12 ? 51 : 1;
          }),
        },
      },
    };
  });

  const sanitized = await getWeatherForecast(
    { lat: 15.9977, lon: 107.9881, place: 'Bà Nà Hills', days: 3 },
    { now: morningUtc, fetcher: ghostFetcher, enableMetarObservation: true }
  );
  // 08:45 phantom drizzle (0.03mm, rain 0, prob 20%, cloud 68%) -> sanitized to code 2 ("Nắng nhẹ") & 0 mm
  assert.equal(sanitized.current?.weatherCode, 2);
  assert.equal(sanitized.current?.description, 'Nắng nhẹ');
  assert.equal(sanitized.current?.precipitation, 0);
  // 12:00 legitimate drizzle (0.3mm, rain 0.2, prob 84%) -> preserved as code 51
  const noonSlot = sanitized.hourly.find((h) => h.date === todayVN && h.hour === 12);
  assert.equal(noonSlot?.weatherCode, 51);
  // Bà Nà Hills (>15km from VVDN) did NOT use VVDN METAR
  assert.equal(sanitized.source.name, 'Open-Meteo');

  // 2) Live VVDN METAR fusion for central Da Nang (Cầu Rồng ~3.5km from VVDN)
  clearWeatherCache();
  let metarCalls = 0;
  const fusedFetcher: WeatherFetcher = async (url) => {
    if (url.includes('aviationweather.gov')) {
      metarCalls += 1;
      return new Response(
        JSON.stringify([
          {
            icaoId: 'VVDN',
            reportTime: '2026-12-19T01:30:00.000Z',
            temp: 27,
            dewp: 22,
            wdir: 0,
            wspd: 0,
            visib: '6+',
            rawOb: 'METAR VVDN 190130Z 00000KT 9999 FEW015 27/22 Q1017 NOSIG',
            cover: 'FEW',
            clouds: [{ cover: 'FEW', base: 1500 }],
          },
        ]),
        { status: 200, headers: { 'Content-Type': 'application/json' } }
      );
    }
    const payload = buildOpenMeteoPayload(todayVN);
    return new Response(
      JSON.stringify({
        ...payload,
        current: {
          ...payload.current,
          time: `${todayVN}T08:45`,
          temperature_2m: 26,
          precipitation: 0.03,
          rain: 0,
          cloud_cover: 68,
          is_day: 1,
          weather_code: 51,
        },
        hourly: {
          ...payload.hourly,
          is_day: payload.hourly.time.map((t) => (Number(t.slice(11, 13)) >= 6 && Number(t.slice(11, 13)) < 18 ? 1 : 0)),
          precipitation_probability: payload.hourly.time.map(() => 60),
        },
      }),
      { status: 200, headers: { 'Content-Type': 'application/json' } }
    );
  };

  const dragonBridge = await getWeatherForecast(
    { lat: 16.0611, lon: 108.2272, place: 'Cầu Rồng', days: 3 },
    { now: morningUtc, fetcher: fusedFetcher, enableMetarObservation: true }
  );
  assert.equal(metarCalls, 1);
  assert.equal(dragonBridge.current?.temperature, 27);
  assert.equal(dragonBridge.current?.humidity, 74);
  assert.equal(dragonBridge.current?.windSpeed, 0);
  assert.equal(dragonBridge.current?.weatherCode, 1);
  assert.equal(dragonBridge.current?.description, 'Nắng ít mây');
  assert.equal(dragonBridge.current?.precipitation, 0);
  assert.ok((dragonBridge.current?.precipitationProbability ?? 100) <= 25);
  assert.match(dragonBridge.source.name, /VVDN/);
  assert.match(dragonBridge.source.name, /Open-Meteo/);

  // Current hour ("Bây giờ" = 08:00) is synced with live METAR observation
  const nowHour = dragonBridge.hourly.find((h) => h.date === todayVN && h.hour === 8);
  assert.equal(nowHour?.weatherCode, 1);
  assert.equal(nowHour?.temperature, 27);
  assert.equal(nowHour?.precipitation, 0);
});

test.after(async () => {
  await closeDB();
});
