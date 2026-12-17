import { getPool, sql } from '../../config/db';
import {
  addDaysToDateString,
  calculateBookingEstimate,
  calculateNights,
  mapPlaceTypeToBookingType,
  type BookingType,
  type CreateBookingInput,
  type UpdateBookingScheduleInput,
} from './bookings.validation';

let ensureMessagesTablePromise: Promise<void> | null = null;

export async function ensureBookingMessagesTable(): Promise<void> {
  if (!ensureMessagesTablePromise) {
    ensureMessagesTablePromise = getPool()
      .request()
      .query(`
        IF OBJECT_ID(N'dbo.booking_messages', N'U') IS NULL
        BEGIN
          CREATE TABLE dbo.booking_messages (
            message_id INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
            booking_id INT NOT NULL,
            sender_user_id INT NOT NULL,
            sender_role VARCHAR(20) NOT NULL CHECK (sender_role IN ('USER', 'PARTNER', 'SYSTEM')),
            content NVARCHAR(1000) NOT NULL,
            is_read BIT NOT NULL DEFAULT 0,
            created_at DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
            CONSTRAINT FK_booking_messages_booking FOREIGN KEY (booking_id)
              REFERENCES dbo.bookings(booking_id) ON DELETE CASCADE,
            CONSTRAINT FK_booking_messages_sender FOREIGN KEY (sender_user_id)
              REFERENCES dbo.users(user_id)
          );

          CREATE INDEX IX_booking_messages_booking_created
            ON dbo.booking_messages (booking_id, created_at ASC, message_id ASC);

          CREATE INDEX IX_booking_messages_unread
            ON dbo.booking_messages (booking_id, sender_role, is_read);
        END;
      `)
      .then(() => undefined)
      .catch((err) => {
        ensureMessagesTablePromise = null;
        throw err;
      });
  }
  return ensureMessagesTablePromise;
}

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
  unreadMessageCount: number;
  messageCount: number;
  createdAt: string;
}

export interface BookingMessageRecord {
  id: string;
  bookingId: string;
  senderUserId: number;
  senderName: string;
  senderRole: 'USER' | 'PARTNER' | 'SYSTEM';
  content: string;
  isRead: boolean;
  createdAt: string;
}

export interface BookingAccessContext {
  bookingId: number;
  bookingCode: string;
  bookingType: BookingType;
  status: string;
  customerUserId: number;
  placeId: number;
  placeName: string;
  partnerId: number | null;
  visitDate: string;
  checkOutDate: string | null;
  numGuests: number;
  note: string;
  actorRole: 'USER' | 'PARTNER';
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
  await ensureBookingMessagesTable();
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
      unread_message_count: number;
      message_count: number;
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
        ) AS num_guests,
        (
          SELECT COUNT(*)
          FROM dbo.booking_messages bm
          WHERE bm.booking_id = b.booking_id
            AND bm.sender_role = 'PARTNER'
            AND bm.is_read = 0
        ) AS unread_message_count,
        (
          SELECT COUNT(*)
          FROM dbo.booking_messages bm
          WHERE bm.booking_id = b.booking_id
        ) AS message_count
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
    unreadMessageCount: Number(row.unread_message_count ?? 0),
    messageCount: Number(row.message_count ?? 0),
    createdAt: new Date(row.created_at).toISOString(),
  }));
}

export async function getBookingAccessContext(params: {
  bookingId: number;
  userId: number;
  partnerId?: number;
  preferredRole?: 'USER' | 'PARTNER';
}): Promise<BookingAccessContext | null> {
  const pool = getPool();
  const result = await pool
    .request()
    .input('bookingId', sql.Int, params.bookingId)
    .query<{
      booking_id: number;
      booking_type: BookingType;
      status: string;
      user_id: number;
      place_id: number;
      place_name: string;
      partner_id: number | null;
      note: string | null;
      created_at: Date;
      visit_date: Date | null;
      check_out: Date | null;
      num_guests: number | null;
    }>(`
      SELECT
        b.booking_id,
        b.booking_type,
        b.status,
        b.user_id,
        b.place_id,
        p.name AS place_name,
        p.partner_id,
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
      WHERE b.booking_id = @bookingId
    `);

  const row = result.recordset[0];
  if (!row) return null;

  const isCustomer = row.user_id === params.userId;
  const isOwnerPartner = Boolean(params.partnerId && row.partner_id === params.partnerId);

  if (!isCustomer && !isOwnerPartner) {
    return null;
  }

  let actorRole: 'USER' | 'PARTNER';
  if (isCustomer && isOwnerPartner) {
    actorRole = params.preferredRole === 'PARTNER' ? 'PARTNER' : 'USER';
  } else {
    actorRole = isOwnerPartner ? 'PARTNER' : 'USER';
  }

  const formatDate = (d: Date | null) => {
    if (!d) return '';
    const yyyy = d.getFullYear();
    const mm = String(d.getMonth() + 1).padStart(2, '0');
    const dd = String(d.getDate()).padStart(2, '0');
    return `${yyyy}-${mm}-${dd}`;
  };

  return {
    bookingId: row.booking_id,
    bookingCode: `DNG-${String(row.booking_id).padStart(6, '0')}`,
    bookingType: row.booking_type,
    status: String(row.status || 'PENDING').toUpperCase(),
    customerUserId: row.user_id,
    placeId: row.place_id,
    placeName: row.place_name,
    partnerId: row.partner_id,
    visitDate: formatDate(row.visit_date || row.created_at),
    checkOutDate: row.check_out ? formatDate(row.check_out) : null,
    numGuests: Number(row.num_guests ?? 1),
    note: row.note || '',
    actorRole,
  };
}

export async function listBookingMessages(
  bookingId: number,
  viewerRole: 'USER' | 'PARTNER',
): Promise<BookingMessageRecord[]> {
  await ensureBookingMessagesTable();
  const pool = getPool();

  const oppositeRole = viewerRole === 'PARTNER' ? 'USER' : 'PARTNER';
  await pool
    .request()
    .input('bookingId', sql.Int, bookingId)
    .input('oppositeRole', sql.VarChar(20), oppositeRole)
    .query(`
      UPDATE dbo.booking_messages
      SET is_read = 1
      WHERE booking_id = @bookingId
        AND sender_role = @oppositeRole
        AND is_read = 0
    `);

  const result = await pool
    .request()
    .input('bookingId', sql.Int, bookingId)
    .query<{
      message_id: number;
      booking_id: number;
      sender_user_id: number;
      sender_name: string | null;
      sender_role: 'USER' | 'PARTNER' | 'SYSTEM';
      content: string;
      is_read: boolean;
      created_at: Date;
    }>(`
      SELECT
        bm.message_id,
        bm.booking_id,
        bm.sender_user_id,
        u.full_name AS sender_name,
        bm.sender_role,
        bm.content,
        bm.is_read,
        bm.created_at
      FROM dbo.booking_messages bm
      LEFT JOIN dbo.users u ON u.user_id = bm.sender_user_id
      WHERE bm.booking_id = @bookingId
      ORDER BY bm.created_at ASC, bm.message_id ASC
    `);

  return result.recordset.map((row) => ({
    id: String(row.message_id),
    bookingId: String(row.booking_id),
    senderUserId: row.sender_user_id,
    senderName:
      row.sender_role === 'SYSTEM'
        ? 'Hệ thống'
        : row.sender_name || (row.sender_role === 'PARTNER' ? 'Đối tác' : 'Khách hàng'),
    senderRole: row.sender_role,
    content: row.content,
    isRead: Boolean(row.is_read),
    createdAt: new Date(row.created_at).toISOString(),
  }));
}

export async function createBookingMessage(params: {
  bookingId: number;
  senderUserId: number;
  senderRole: 'USER' | 'PARTNER' | 'SYSTEM';
  content: string;
}): Promise<BookingMessageRecord> {
  await ensureBookingMessagesTable();
  const pool = getPool();

  const inserted = await pool
    .request()
    .input('bookingId', sql.Int, params.bookingId)
    .input('senderUserId', sql.Int, params.senderUserId)
    .input('senderRole', sql.VarChar(20), params.senderRole)
    .input('content', sql.NVarChar(1000), params.content)
    .query<{
      message_id: number;
      booking_id: number;
      sender_user_id: number;
      sender_role: 'USER' | 'PARTNER' | 'SYSTEM';
      content: string;
      is_read: boolean;
      created_at: Date;
      sender_name: string | null;
    }>(`
      DECLARE @inserted TABLE (
        message_id INT,
        booking_id INT,
        sender_user_id INT,
        sender_role VARCHAR(20),
        content NVARCHAR(1000),
        is_read BIT,
        created_at DATETIME2
      );

      INSERT INTO dbo.booking_messages (booking_id, sender_user_id, sender_role, content, is_read, created_at)
      OUTPUT
        INSERTED.message_id,
        INSERTED.booking_id,
        INSERTED.sender_user_id,
        INSERTED.sender_role,
        INSERTED.content,
        INSERTED.is_read,
        INSERTED.created_at
      INTO @inserted
      VALUES (@bookingId, @senderUserId, @senderRole, @content, 0, SYSUTCDATETIME());

      SELECT i.*, u.full_name AS sender_name
      FROM @inserted i
      LEFT JOIN dbo.users u ON u.user_id = i.sender_user_id;
    `);

  const row = inserted.recordset[0];
  if (!row) {
    throw new Error('Không thể gửi tin nhắn.');
  }

  return {
    id: String(row.message_id),
    bookingId: String(row.booking_id),
    senderUserId: row.sender_user_id,
    senderName:
      row.sender_role === 'SYSTEM'
        ? 'Hệ thống'
        : row.sender_name || (row.sender_role === 'PARTNER' ? 'Đối tác' : 'Khách hàng'),
    senderRole: row.sender_role,
    content: row.content,
    isRead: Boolean(row.is_read),
    createdAt: new Date(row.created_at).toISOString(),
  };
}

export async function updateBookingScheduleTx(params: {
  bookingId: number;
  bookingType: BookingType;
  input: UpdateBookingScheduleInput;
  actorUserId: number;
  actorRole: 'USER' | 'PARTNER';
}): Promise<{
  visitDate: string;
  checkOutDate: string | null;
  numGuests: number;
  note: string;
  systemMessage: BookingMessageRecord;
}> {
  await ensureBookingMessagesTable();
  const { bookingId, bookingType, input, actorUserId, actorRole } = params;
  const checkOutDate =
    bookingType === 'STAY'
      ? input.checkOutDate || addDaysToDateString(input.visitDate, 1)
      : null;
  const nextNote = input.note !== undefined ? (input.note || '').trim() : undefined;

  const transaction = new sql.Transaction(getPool());
  await transaction.begin();

  try {
    await new sql.Request(transaction)
      .input('bookingId', sql.Int, bookingId)
      .input('visitDate', sql.Date, input.visitDate)
      .input('checkIn', sql.Date, bookingType === 'STAY' ? input.visitDate : null)
      .input('checkOut', sql.Date, checkOutDate)
      .input('partySize', sql.Int, input.numGuests)
      .query(`
        UPDATE dbo.booking_items
        SET
          visit_date = @visitDate,
          check_in = @checkIn,
          check_out = @checkOut,
          party_size = @partySize
        WHERE booking_id = @bookingId
      `);

    const updateBookingReq = new sql.Request(transaction)
      .input('bookingId', sql.Int, bookingId);

    if (nextNote !== undefined) {
      updateBookingReq.input('note', sql.NVarChar(500), nextNote || null);
      await updateBookingReq.query(`
        UPDATE dbo.bookings
        SET note = @note, updated_at = GETDATE()
        WHERE booking_id = @bookingId
      `);
    } else {
      await updateBookingReq.query(`
        UPDATE dbo.bookings
        SET updated_at = GETDATE()
        WHERE booking_id = @bookingId
      `);
    }

    const actorLabel = actorRole === 'PARTNER' ? 'Đối tác' : 'Khách hàng';
    const dateRange = checkOutDate ? `${input.visitDate} → ${checkOutDate}` : input.visitDate;
    const notePart = nextNote ? ` • Ghi chú/Giờ đến: ${nextNote}` : '';
    const summaryContent = `${actorLabel} đã cập nhật lịch hẹn: ${dateRange}, ${input.numGuests} khách${notePart}`;

    const msgInserted = await new sql.Request(transaction)
      .input('bookingId', sql.Int, bookingId)
      .input('senderUserId', sql.Int, actorUserId)
      .input('content', sql.NVarChar(1000), summaryContent)
      .query<{
        message_id: number;
        booking_id: number;
        sender_user_id: number;
        sender_role: 'SYSTEM';
        content: string;
        is_read: boolean;
        created_at: Date;
      }>(`
        INSERT INTO dbo.booking_messages (booking_id, sender_user_id, sender_role, content, is_read, created_at)
        OUTPUT
          INSERTED.message_id,
          INSERTED.booking_id,
          INSERTED.sender_user_id,
          INSERTED.sender_role,
          INSERTED.content,
          INSERTED.is_read,
          INSERTED.created_at
        VALUES (@bookingId, @senderUserId, 'SYSTEM', @content, 1, SYSUTCDATETIME());
      `);

    await transaction.commit();

    const m = msgInserted.recordset[0]!;
    return {
      visitDate: input.visitDate,
      checkOutDate,
      numGuests: input.numGuests,
      note: nextNote ?? '',
      systemMessage: {
        id: String(m.message_id),
        bookingId: String(m.booking_id),
        senderUserId: m.sender_user_id,
        senderName: 'Hệ thống',
        senderRole: 'SYSTEM',
        content: m.content,
        isRead: true,
        createdAt: new Date(m.created_at).toISOString(),
      },
    };
  } catch (error) {
    try {
      await transaction.rollback();
    } catch {}
    throw error;
  }
}
