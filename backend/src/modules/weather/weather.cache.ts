import { getPool, sql } from '../../config/db';
import type { NormalizedWeatherResponse } from './weather.types';

export interface WeatherCacheRecord {
  data: NormalizedWeatherResponse;
  storedAtMs: number;
}

let schemaEnsured = false;

/**
 * Tự động tạo bảng dbo.weather_cache nếu chưa tồn tại để lưu đệm thời tiết bền vững qua các lần restart/cold-start.
 */
export async function ensureWeatherCacheSchema(): Promise<void> {
  if (schemaEnsured) return;
  try {
    const pool = getPool();
    await pool.request().query(`
      IF OBJECT_ID('dbo.weather_cache', 'U') IS NULL
      BEGIN
        CREATE TABLE dbo.weather_cache (
          cache_key NVARCHAR(120) NOT NULL PRIMARY KEY,
          provider_name NVARCHAR(80) NOT NULL,
          payload_json NVARCHAR(MAX) NOT NULL,
          stored_at_ms BIGINT NOT NULL,
          updated_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME()
        );
      END
    `);
    schemaEnsured = true;
  } catch (err) {
    console.warn('[WeatherCache] Không thể khởi tạo bảng weather_cache:', (err as Error)?.message);
  }
}

export async function readDbWeatherCache(cacheKey: string): Promise<WeatherCacheRecord | null> {
  try {
    const pool = getPool();
    if (!schemaEnsured) {
      await ensureWeatherCacheSchema();
    }
    const res = await pool
      .request()
      .input('cacheKey', sql.NVarChar(120), cacheKey)
      .query<{ payload_json: string; stored_at_ms: number | string }>(`
        SELECT TOP 1 payload_json, stored_at_ms
        FROM dbo.weather_cache
        WHERE cache_key = @cacheKey
      `);
    const row = res.recordset[0];
    if (!row) return null;
    const storedAtMs = Number(row.stored_at_ms);
    if (!Number.isFinite(storedAtMs)) return null;
    const data = JSON.parse(row.payload_json) as NormalizedWeatherResponse;
    if (!data || (!data.current && !data.daily?.length)) return null;
    return { data, storedAtMs };
  } catch {
    // DB chưa sẵn sàng hoặc lỗi kết nối tạm -> bỏ qua, dùng RAM cache & live API
    return null;
  }
}

export async function writeDbWeatherCache(
  cacheKey: string,
  data: NormalizedWeatherResponse,
  storedAtMs: number
): Promise<void> {
  try {
    const pool = getPool();
    if (!schemaEnsured) {
      await ensureWeatherCacheSchema();
    }
    const payloadJson = JSON.stringify(data);
    const providerName = (data.source?.name || 'Unknown').slice(0, 80);
    await pool
      .request()
      .input('cacheKey', sql.NVarChar(120), cacheKey)
      .input('providerName', sql.NVarChar(80), providerName)
      .input('payloadJson', sql.NVarChar(sql.MAX), payloadJson)
      .input('storedAtMs', sql.BigInt, storedAtMs)
      .query(`
        MERGE dbo.weather_cache AS target
        USING (SELECT @cacheKey AS cache_key) AS source
        ON target.cache_key = source.cache_key
        WHEN MATCHED THEN
          UPDATE SET
            provider_name = @providerName,
            payload_json = @payloadJson,
            stored_at_ms = @storedAtMs,
            updated_at = SYSUTCDATETIME()
        WHEN NOT MATCHED THEN
          INSERT (cache_key, provider_name, payload_json, stored_at_ms, updated_at)
          VALUES (@cacheKey, @providerName, @payloadJson, @storedAtMs, SYSUTCDATETIME());
      `);
  } catch {
    // Không làm gián đoạn luồng trả dữ liệu thời tiết nếu ghi cache DB thất bại
  }
}
