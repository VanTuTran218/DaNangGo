import { getPool, sql } from '../../config/db';
import type { CreateRestaurantDto, UpdateRestaurantDto, OpeningHourInput } from './restaurants.validation';
import { createPlaceCommon } from '../places/places.service';

// ─── Kiểu dữ liệu trả về ─────────────────────────────────────────────────────

export interface RestaurantRow {
  place_id: number;
  name: string;
  description: string | null;
  address: string | null;
  district_id: number | null;
  district_name: string | null;
  latitude: number | null;
  longitude: number | null;
  phone: string | null;
  website: string | null;
  booking_url: string | null;
  partner_id: number | null;
  avg_rating: number;
  review_count: number;
  view_count: number;
  promo_label: string | null;
  status: string;
  created_at: Date;
  updated_at: Date | null;
  cuisine_id: number | null;
  cuisine_name: string | null;
  price_min: number | null;
  price_max: number | null;
  cover_image: string | null;
  open_hours?: string | null;
  opening_hours?: OpeningHourInput[];
}

const OPEN_HOURS_RE = /^([01]?\d|2[0-3]):([0-5]\d)\s*[-–]\s*([01]?\d|2[0-3]):([0-5]\d)$/;
const TIME_HHMM_RE = /^([01]?\d|2[0-3]):([0-5]\d)$/;

function parseOpenHoursRange(openHours?: string | null): { openTime: string; closeTime: string } | null {
  if (!openHours) return null;
  const match = String(openHours).trim().match(OPEN_HOURS_RE);
  if (!match) return null;
  const openTime = `${match[1].padStart(2, '0')}:${match[2]}`;
  const closeTime = `${match[3].padStart(2, '0')}:${match[4]}`;
  return { openTime, closeTime };
}

async function syncOpeningHoursListTx(
  transaction: sql.Transaction,
  place_id: number,
  items: OpeningHourInput[]
): Promise<void> {
  await transaction
    .request()
    .input('place_id', sql.Int, place_id)
    .query('DELETE FROM opening_hours WHERE place_id = @place_id');

  const seenDays = new Set<number>();
  for (const item of items) {
    const day = Number(item.day_of_week);
    if (!Number.isInteger(day) || day < 1 || day > 7 || seenDays.has(day)) continue;
    const openMatch = String(item.open_time ?? '').trim().match(TIME_HHMM_RE);
    const closeMatch = String(item.close_time ?? '').trim().match(TIME_HHMM_RE);
    if (!openMatch || !closeMatch) continue;

    seenDays.add(day);
    const openTime = `${openMatch[1].padStart(2, '0')}:${openMatch[2]}`;
    const closeTime = `${closeMatch[1].padStart(2, '0')}:${closeMatch[2]}`;

    await transaction
      .request()
      .input('place_id', sql.Int, place_id)
      .input('day_of_week', sql.TinyInt, day)
      .input('open_time', sql.VarChar(5), openTime)
      .input('close_time', sql.VarChar(5), closeTime)
      .query(`
        INSERT INTO opening_hours (place_id, day_of_week, open_time, close_time)
        VALUES (@place_id, @day_of_week, CAST(@open_time AS time), CAST(@close_time AS time))
      `);
  }
}

async function syncOpeningHoursTx(
  transaction: sql.Transaction,
  place_id: number,
  openTime: string,
  closeTime: string
): Promise<void> {
  const allDays: OpeningHourInput[] = Array.from({ length: 7 }, (_, i) => ({
    day_of_week: i + 1,
    open_time: openTime,
    close_time: closeTime,
  }));
  await syncOpeningHoursListTx(transaction, place_id, allDays);
}

// ─── 1. Kiểm tra sự tồn tại của FK ──────────────────────────────────────────

export const checkDistrictExists = async (district_id: number): Promise<boolean> => {
  const pool = getPool();
  const result = await pool
    .request()
    .input('district_id', sql.Int, district_id)
    .query('SELECT 1 AS found FROM districts WHERE district_id = @district_id');
  return (result.recordset[0] as { found?: number } | undefined)?.found === 1;
};

export const checkCuisineExists = async (cuisine_id: number): Promise<boolean> => {
  const pool = getPool();
  const result = await pool
    .request()
    .input('cuisine_id', sql.Int, cuisine_id)
    .query('SELECT 1 AS found FROM cuisines WHERE cuisine_id = @cuisine_id');
  return (result.recordset[0] as { found?: number } | undefined)?.found === 1;
};

// ─── 2. Tạo nhà hàng (Transaction 2 bảng) ───────────────────────────────────

export const createRestaurantTx = async (
  data: CreateRestaurantDto,
  partner_id: number | null
): Promise<RestaurantRow> => {
  const pool = getPool();
  const transaction = pool.transaction();
  await transaction.begin();

  try {
    // Bước 1: INSERT vào places bằng hàm dùng chung createPlaceCommon
    const place_id = await createPlaceCommon({
      place_type: 'RESTAURANT',
      name: data.name,
      description: data.description,
      address: data.address,
      district_id: data.district_id,
      latitude: data.latitude,
      longitude: data.longitude,
      phone: data.phone,
      website: data.website,
      booking_url: data.booking_url,
      partner_id: partner_id,
      promo_label: data.promo_label,
      status: (data.status as any) || 'ACTIVE',
    }, transaction);

    // Bước 2: INSERT vào restaurants
    await transaction
      .request()
      .input('place_id', sql.Int, place_id)
      .input('cuisine_id', sql.Int, data.cuisine_id ?? null)
      .input('price_min', sql.Decimal(18, 0), data.price_min ?? null)
      .input('price_max', sql.Decimal(18, 0), data.price_max ?? null)
      .query(`
        INSERT INTO restaurants (place_id, place_type, cuisine_id, price_min, price_max)
        VALUES (@place_id, 'RESTAURANT', @cuisine_id, @price_min, @price_max)
      `);

    // Bước 3: INSERT vào place_images nếu có
    if (data.images && Array.isArray(data.images) && data.images.length > 0) {
      for (let i = 0; i < data.images.length; i++) {
        const url = String(data.images[i]).trim();
        if (url) {
          await transaction
            .request()
            .input('place_id', sql.Int, place_id)
            .input('image_url', sql.NVarChar(500), url)
            .input('is_cover', sql.Bit, i === 0 ? 1 : 0)
            .query(`
              INSERT INTO place_images (place_id, image_url, is_cover)
              VALUES (@place_id, @image_url, @is_cover)
            `);
        }
      }
    }

    // Bước 4: INSERT vào opening_hours (ưu tiên lịch theo từng ngày, fallback 08:00 - 22:00 cả tuần)
    if (Array.isArray(data.opening_hours)) {
      await syncOpeningHoursListTx(transaction, place_id, data.opening_hours);
    } else {
      const parsedHours = parseOpenHoursRange(data.open_hours) ?? { openTime: '08:00', closeTime: '22:00' };
      await syncOpeningHoursTx(transaction, place_id, parsedHours.openTime, parsedHours.closeTime);
    }

    await transaction.commit();

    // Trả về bản ghi vừa tạo
    const created = await findRestaurantById(place_id);
    return created!;
  } catch (err) {
    await transaction.rollback();
    throw err;
  }
};

// ─── 3. Tìm nhà hàng theo ID ─────────────────────────────────────────────────

export const findRestaurantById = async (
  place_id: number
): Promise<RestaurantRow | null> => {
  const pool = getPool();
  const result = await pool
    .request()
    .input('place_id', sql.Int, place_id)
    .query(`
      SELECT
        p.place_id, p.name, p.description, p.address,
        p.district_id, d.name AS district_name,
        p.latitude, p.longitude, p.phone, p.website, p.booking_url,
        p.partner_id, p.avg_rating, p.review_count, p.view_count,
        p.promo_label, p.status, p.created_at, p.updated_at,
        r.cuisine_id, c.name AS cuisine_name,
        r.price_min, r.price_max,
        (SELECT TOP 1 image_url FROM place_images
         WHERE place_id = p.place_id AND is_cover = 1) AS cover_image,
        (SELECT TOP 1 CONVERT(varchar(5), open_time, 108) + ' - ' + CONVERT(varchar(5), close_time, 108)
         FROM opening_hours WHERE place_id = p.place_id ORDER BY day_of_week ASC) AS open_hours
      FROM places p
      JOIN restaurants r ON r.place_id = p.place_id
      LEFT JOIN districts d ON d.district_id = p.district_id
      LEFT JOIN cuisines c ON c.cuisine_id = r.cuisine_id
      WHERE p.place_id = @place_id AND p.place_type = 'RESTAURANT'
    `);

  const row = result.recordset[0] as RestaurantRow | undefined;
  if (!row) return null;

  const hoursRes = await pool
    .request()
    .input('place_id', sql.Int, place_id)
    .query<{ day_of_week: number; open_time: string; close_time: string }>(`
      SELECT
        day_of_week,
        CONVERT(varchar(5), open_time, 108) AS open_time,
        CONVERT(varchar(5), close_time, 108) AS close_time
      FROM opening_hours
      WHERE place_id = @place_id
      ORDER BY day_of_week ASC
    `);

  row.opening_hours = hoursRes.recordset.map((h) => ({
    day_of_week: Number(h.day_of_week),
    open_time: String(h.open_time),
    close_time: String(h.close_time),
  }));

  return row;
};

// ─── 4. Danh sách nhà hàng (có phân trang) ───────────────────────────────────

export const findAllRestaurants = async (
  offset: number,
  limit: number,
  district_id?: number,
  cuisine_id?: number,
  keyword?: string
): Promise<{ rows: RestaurantRow[]; total: number }> => {
  const pool = getPool();

  const baseWhere = `
    WHERE p.place_type = 'RESTAURANT'
      AND p.status != 'HIDDEN'
      ${district_id ? 'AND p.district_id = @district_id' : ''}
      ${cuisine_id ? 'AND r.cuisine_id = @cuisine_id' : ''}
      ${keyword ? 'AND p.name LIKE @keyword' : ''}
  `;

  const req = pool.request()
    .input('offset', sql.Int, offset)
    .input('limit', sql.Int, limit);

  if (district_id) req.input('district_id', sql.Int, district_id);
  if (cuisine_id) req.input('cuisine_id', sql.Int, cuisine_id);
  if (keyword) req.input('keyword', sql.NVarChar(200), `%${keyword}%`);

  const countResult = await req.query(`
    SELECT COUNT(*) AS total
    FROM places p
    JOIN restaurants r ON r.place_id = p.place_id
    ${baseWhere}
  `);
  const total = (countResult.recordset[0] as { total: number }).total;

  const dataReq = pool.request()
    .input('offset', sql.Int, offset)
    .input('limit', sql.Int, limit);

  if (district_id) dataReq.input('district_id', sql.Int, district_id);
  if (cuisine_id) dataReq.input('cuisine_id', sql.Int, cuisine_id);
  if (keyword) dataReq.input('keyword', sql.NVarChar(200), `%${keyword}%`);

  const dataResult = await dataReq.query(`
    SELECT
      p.place_id, p.name, p.description, p.address,
      p.district_id, d.name AS district_name,
      p.latitude, p.longitude, p.phone, p.website, p.booking_url,
      p.partner_id, p.avg_rating, p.review_count, p.view_count,
      p.promo_label, p.status, p.created_at, p.updated_at,
      r.cuisine_id, c.name AS cuisine_name,
      r.price_min, r.price_max,
      (SELECT TOP 1 image_url FROM place_images
       WHERE place_id = p.place_id AND is_cover = 1) AS cover_image
    FROM places p
    JOIN restaurants r ON r.place_id = p.place_id
    LEFT JOIN districts d ON d.district_id = p.district_id
    LEFT JOIN cuisines c ON c.cuisine_id = r.cuisine_id
    ${baseWhere}
    ORDER BY p.created_at DESC
    OFFSET @offset ROWS FETCH NEXT @limit ROWS ONLY
  `);

  return { rows: dataResult.recordset as RestaurantRow[], total };
};

// ─── 5. Cập nhật nhà hàng ────────────────────────────────────────────────────

export const updateRestaurantTx = async (
  place_id: number,
  data: UpdateRestaurantDto
): Promise<void> => {
  const pool = getPool();
  const transaction = pool.transaction();
  await transaction.begin();

  try {
    await transaction
      .request()
      .input('place_id', sql.Int, place_id)
      .input('name', sql.NVarChar(200), data.name ?? null)
      .input('description', sql.NVarChar(sql.MAX), data.description ?? null)
      .input('address', sql.NVarChar(255), data.address ?? null)
      .input('district_id', sql.Int, data.district_id ?? null)
      .input('latitude', sql.Decimal(9, 6), data.latitude ?? null)
      .input('longitude', sql.Decimal(9, 6), data.longitude ?? null)
      .input('phone', sql.VarChar(20), data.phone ?? null)
      .input('website', sql.VarChar(255), data.website ?? null)
      .input('booking_url', sql.NVarChar(500), data.booking_url ?? null)
      .input('promo_label', sql.NVarChar(50), data.promo_label ?? null)
      .input('partner_id', sql.Int, data.partner_id ?? null)
      .input('status', sql.VarChar(20), data.status ?? null)
      .query(`
        UPDATE places SET
          name        = COALESCE(@name, name),
          description = COALESCE(@description, description),
          address     = COALESCE(@address, address),
          district_id = COALESCE(@district_id, district_id),
          latitude    = COALESCE(@latitude, latitude),
          longitude   = COALESCE(@longitude, longitude),
          phone       = COALESCE(@phone, phone),
          website     = COALESCE(@website, website),
          booking_url = COALESCE(@booking_url, booking_url),
          promo_label = COALESCE(@promo_label, promo_label),
          partner_id  = COALESCE(@partner_id, partner_id),
          status      = COALESCE(@status, status),
          updated_at  = GETDATE()
        WHERE place_id = @place_id
      `);

    await transaction
      .request()
      .input('place_id', sql.Int, place_id)
      .input('cuisine_id', sql.Int, data.cuisine_id ?? null)
      .input('price_min', sql.Decimal(18, 0), data.price_min ?? null)
      .input('price_max', sql.Decimal(18, 0), data.price_max ?? null)
      .query(`
        UPDATE restaurants SET
          cuisine_id = COALESCE(@cuisine_id, cuisine_id),
          price_min  = COALESCE(@price_min, price_min),
          price_max  = COALESCE(@price_max, price_max)
        WHERE place_id = @place_id
      `);

    if (data.images && Array.isArray(data.images)) {
      await transaction
        .request()
        .input('place_id', sql.Int, place_id)
        .query('DELETE FROM place_images WHERE place_id = @place_id');

      for (let i = 0; i < data.images.length; i++) {
        const url = String(data.images[i]).trim();
        if (url) {
          await transaction
            .request()
            .input('place_id', sql.Int, place_id)
            .input('image_url', sql.NVarChar(500), url)
            .input('is_cover', sql.Bit, i === 0 ? 1 : 0)
            .query(`
              INSERT INTO place_images (place_id, image_url, is_cover)
              VALUES (@place_id, @image_url, @is_cover)
            `);
        }
      }
    }

    if (Array.isArray(data.opening_hours)) {
      await syncOpeningHoursListTx(transaction, place_id, data.opening_hours);
    } else {
      const parsedHours = parseOpenHoursRange(data.open_hours);
      if (parsedHours) {
        await syncOpeningHoursTx(transaction, place_id, parsedHours.openTime, parsedHours.closeTime);
      }
    }

    await transaction.commit();
  } catch (err) {
    await transaction.rollback();
    throw err;
  }
};

// ─── 6. Xóa mềm ─────────────────────────────────────────────────────────────

export const softDeleteRestaurant = async (place_id: number): Promise<void> => {
  const pool = getPool();
  await pool
    .request()
    .input('place_id', sql.Int, place_id)
    .query(`
      UPDATE places
      SET status = 'HIDDEN', updated_at = GETDATE()
      WHERE place_id = @place_id
    `);
};

// ─── 7. Tăng view_count (fire-and-forget) ───────────────────────────────────

export const incrementViewCount = (place_id: number): void => {
  const pool = getPool();
  pool
    .request()
    .input('place_id', sql.Int, place_id)
    .query('UPDATE places SET view_count = view_count + 1 WHERE place_id = @place_id')
    .catch((err) => console.error('Lỗi tăng view_count:', err));
};
