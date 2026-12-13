import { getPool, sql } from '../../config/db';
import {
  addDaysToDateString,
  calculateBookingEstimate,
  calculateNights,
  mapPlaceTypeToBookingType,
  type BookingType,
  type CreateBookingInput,
} from './bookings.validation';

export interface BookablePlaceRecord {
  place_id: number;
  name: string;
  place_type: string;
  status: string;
  partner_id: number | null;
  ticket_price: number | null;
  min_room_price: number | null;
}

export interface CreatedBookingRecord {
  id: string;
  bookingCode: string;
  placeId: string;
  placeName: string;
  bookingType: BookingType;
  status: 'PENDING';
  contactName: string;
  contactPhone: string;
  visitDate: string;
  checkOutDate: string | null;
  numGuests: number;
  totalPrice: number;
  note: string;
  createdAt: string;
}

export interface UserBookingRecord {
  id: string;
  bookingCode: string;
  placeId: string;
  placeName: string;
  bookingType: BookingType;
  status: string;
  contactName: string;
  contactPhone: string;
  visitDate: string;
  checkOutDate: string | null;
  numGuests: number;
  totalPrice: number;
  note: string;
  createdAt: string;
}

export async function getBookablePlaceById(placeId: number): Promise<BookablePlaceRecord | null> {
  const pool = getPool();
  const result = await pool
    .request()
    .input('placeId', sql.Int, placeId)
    .query<BookablePlaceRecord>(`
      SELECT
        p.place_id,
        p.name,
        p.place_type,
        p.status,
        p.partner_id,
        a.ticket_price,
        (
          SELECT MIN(rt.price_per_night)
          FROM dbo.room_types rt
          WHERE rt.place_id = p.place_id AND rt.status = 'ACTIVE'
        ) AS min_room_price
      FROM dbo.places p
      LEFT JOIN dbo.attractions a ON a.place_id = p.place_id
      WHERE p.place_id = @placeId
    `);
  return result.recordset[0] ?? null;
}

export async function getActiveRoomPrice(
  placeId: number,
  roomTypeId: number,
): Promise<number | null> {
  const pool = getPool();
  const result = await pool
    .request()
    .input('placeId', sql.Int, placeId)
    .input('roomTypeId', sql.Int, roomTypeId)
    .query<{ price_per_night: number }>(`
      SELECT price_per_night
      FROM dbo.room_types
      WHERE place_id = @placeId
        AND room_type_id = @roomTypeId
        AND status = 'ACTIVE'
    `);
  const price = result.recordset[0]?.price_per_night;
  return price !== undefined && price !== null ? Number(price) : null;
}

export async function createBookingTx(params: {
  userId: number;
  place: BookablePlaceRecord;
  input: CreateBookingInput;
  unitPrice: number;
}): Promise<CreatedBookingRecord> {
  const { userId, place, input } = params;
  const bookingType = mapPlaceTypeToBookingType(place.place_type);
  const checkOutDate =
    bookingType === 'STAY'
      ? input.checkOutDate || addDaysToDateString(input.visitDate, 1)
      : null;
  const nights = bookingType === 'STAY' ? calculateNights(input.visitDate, checkOutDate) : 1;

  const estimate = calculateBookingEstimate({
    bookingType,
    unitPrice: params.unitPrice,
    numGuests: input.numGuests,
    nights,
  });

  const transaction = new sql.Transaction(getPool());
  await transaction.begin();

  try {
    const inserted = await new sql.Request(transaction)
      .input('userId', sql.Int, userId)
      .input('placeId', sql.Int, place.place_id)
      .input('bookingType', sql.NVarChar(20), bookingType)
      .input('totalAmount', sql.Decimal(18, 2), estimate.totalAmount)
      .input('contactName', sql.NVarChar(100), input.contactName)
      .input('contactPhone', sql.NVarChar(20), input.contactPhone)
      .input('note', sql.NVarChar(500), input.note || null)
      .query<{ booking_id: number; created_at: Date }>(`
        INSERT INTO dbo.bookings (
          user_id, place_id, booking_type, status, total_amount,
          contact_name, contact_phone, note, created_at
        )
        OUTPUT INSERTED.booking_id, INSERTED.created_at
        VALUES (
          @userId, @placeId, @bookingType, 'PENDING', @totalAmount,
          @contactName, @contactPhone, @note, GETDATE()
        );
      `);

    const row = inserted.recordset[0];
    if (!row) {
      throw new Error('Không thể tạo đơn đặt chỗ.');
    }

    await new sql.Request(transaction)
      .input('bookingId', sql.Int, row.booking_id)
      .input('roomTypeId', sql.Int, bookingType === 'STAY' ? (input.roomTypeId ?? null) : null)
      .input('quantity', sql.Int, estimate.quantity)
      .input('unitPrice', sql.Decimal(18, 2), estimate.unitPrice)
      .input('checkIn', sql.Date, bookingType === 'STAY' ? input.visitDate : null)
      .input('checkOut', sql.Date, checkOutDate)
      .input('visitDate', sql.Date, input.visitDate)
      .input('partySize', sql.Int, input.numGuests)
      .query(`
        INSERT INTO dbo.booking_items (
          booking_id, room_type_id, menu_item_id, quantity, unit_price,
          check_in, check_out, visit_date, party_size
        )
        VALUES (
          @bookingId, @roomTypeId, NULL, @quantity, @unitPrice,
          @checkIn, @checkOut, @visitDate, @partySize
        );
      `);

    await new sql.Request(transaction)
      .input('bookingId', sql.Int, row.booking_id)
      .input('changedBy', sql.Int, userId)
      .query(`
        INSERT INTO dbo.booking_status_logs (booking_id, old_status, new_status, changed_by, changed_at)
        VALUES (@bookingId, NULL, 'PENDING', @changedBy, GETDATE());
      `);

    await transaction.commit();

    return {
      id: String(row.booking_id),
      bookingCode: `DNG-${String(row.booking_id).padStart(6, '0')}`,
      placeId: String(place.place_id),
      placeName: place.name,
      bookingType,
      status: 'PENDING',
      contactName: input.contactName,
      contactPhone: input.contactPhone,
      visitDate: input.visitDate,
      checkOutDate,
      numGuests: input.numGuests,
      totalPrice: estimate.totalAmount,
      note: input.note || '',
      createdAt: new Date(row.created_at).toISOString(),
    };
  } catch (error) {
    try {
      await transaction.rollback();
    } catch {}
    throw error;
  }
}

export async function listBookingsByUserId(userId: number): Promise<UserBookingRecord[]> {
  const pool = getPool();
  const result = await pool
    .request()
    .input('userId', sql.Int, userId)
    .query<{
      booking_id: number;
      place_id: number;
      place_name: string;
      booking_type: BookingType;
      status: string;
      contact_name: string;
      contact_phone: string;
      total_amount: number;
      note: string | null;
      created_at: Date;
      visit_date: Date | null;
      check_out: Date | null;
      num_guests: number | null;
    }>(`
      SELECT
        b.booking_id,
        b.place_id,
        p.name AS place_name,
        b.booking_type,
        b.status,
        b.contact_name,
        b.contact_phone,
        b.total_amount,
        b.note,
        b.created_at,
        (
          SELECT TOP (1) COALESCE(bi.check_in, bi.visit_date)
          FROM dbo.booking_items bi
          WHERE bi.booking_id = b.booking_id
          ORDER BY bi.item_id ASC
        ) AS visit_date,
        (
          SELECT TOP (1) bi.check_out
          FROM dbo.booking_items bi
          WHERE bi.booking_id = b.booking_id
          ORDER BY bi.item_id ASC
        ) AS check_out,
        (
          SELECT TOP (1) COALESCE(bi.party_size, bi.quantity, 1)
          FROM dbo.booking_items bi
          WHERE bi.booking_id = b.booking_id
          ORDER BY bi.item_id ASC
        ) AS num_guests
      FROM dbo.bookings b
      INNER JOIN dbo.places p ON p.place_id = b.place_id
      WHERE b.user_id = @userId
      ORDER BY b.created_at DESC, b.booking_id DESC
    `);

  const formatDate = (d: Date | null) => {
    if (!d) return '';
    const yyyy = d.getFullYear();
    const mm = String(d.getMonth() + 1).padStart(2, '0');
    const dd = String(d.getDate()).padStart(2, '0');
    return `${yyyy}-${mm}-${dd}`;
  };

  return result.recordset.map((row) => ({
    id: String(row.booking_id),
    bookingCode: `DNG-${String(row.booking_id).padStart(6, '0')}`,
    placeId: String(row.place_id),
    placeName: row.place_name,
    bookingType: row.booking_type,
    status: row.status,
    contactName: row.contact_name,
    contactPhone: row.contact_phone,
    visitDate: formatDate(row.visit_date || row.created_at),
    checkOutDate: row.check_out ? formatDate(row.check_out) : null,
    numGuests: Number(row.num_guests ?? 1),
    totalPrice: Number(row.total_amount ?? 0),
    note: row.note || '',
    createdAt: new Date(row.created_at).toISOString(),
  }));
}
