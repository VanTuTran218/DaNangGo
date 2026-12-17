import { Router, type Request, type Response } from 'express';
import { requireAuth } from '../../middleware/auth.middleware';
import { AuthError } from '../auth/auth.errors';
import {
  createBookingMessage,
  createBookingTx,
  getActiveRoomPrice,
  getBookablePlaceById,
  getBookingAccessContext,
  listBookingMessages,
  listBookingsByUserId,
  updateBookingScheduleTx,
} from './bookings.repository';
import {
  createBookingMessageSchema,
  createBookingSchema,
  updateBookingScheduleSchema,
} from './bookings.validation';

const router = Router();

/**
 * POST /api/bookings
 * Khách hàng gửi yêu cầu đặt chỗ / giữ bàn / đặt phòng trực tiếp tới đối tác sở hữu cơ sở.
 */
router.post('/', requireAuth('USER'), async (req: Request, res: Response) => {
  const userId = res.locals.authUserId;
  if (!userId) {
    throw new AuthError(401, 'Vui lòng đăng nhập để gửi yêu cầu đặt chỗ.');
  }

  const parsed = createBookingSchema.safeParse(req.body);
  if (!parsed.success) {
    const firstMsg = parsed.error.issues[0]?.message || 'Thông tin đặt chỗ không hợp lệ.';
    throw new AuthError(400, firstMsg);
  }

  const input = parsed.data;
  const place = await getBookablePlaceById(input.placeId);
  if (!place || !['ACTIVE', 'APPROVED'].includes(String(place.status).toUpperCase())) {
    throw new AuthError(404, 'Không tìm thấy cơ sở hoặc cơ sở hiện không nhận đặt chỗ.');
  }

  if (!place.partner_id) {
    throw new AuthError(
      400,
      'Cơ sở này chưa liên kết đối tác tiếp nhận đơn trực tiếp trên DaNangGo. Vui lòng sử dụng link đặt ngoài hoặc gọi điện thoại.',
    );
  }

  let unitPrice = 0;
  const placeType = String(place.place_type).toUpperCase();
  if (placeType === 'ACCOMMODATION') {
    if (input.roomTypeId) {
      const roomPrice = await getActiveRoomPrice(place.place_id, input.roomTypeId);
      if (roomPrice === null) {
        throw new AuthError(400, 'Loại phòng đã chọn không còn khả dụng.');
      }
      unitPrice = roomPrice;
    } else {
      unitPrice = Number(place.min_room_price ?? 0);
    }
  } else if (placeType === 'ATTRACTION') {
    unitPrice = Number(place.ticket_price ?? 0);
  }

  const booking = await createBookingTx({
    userId,
    place,
    input,
    unitPrice,
  });

  res.status(201).json({
    success: true,
    data: booking,
    message: `Đã gửi yêu cầu đặt chỗ ${booking.bookingCode} tới đối tác. Vui lòng chờ đối tác xác nhận.`,
  });
});

/**
 * GET /api/bookings/me
 * Lấy danh sách yêu cầu đặt chỗ của người dùng đang đăng nhập.
 */
router.get('/me', requireAuth('USER'), async (_req: Request, res: Response) => {
  const userId = res.locals.authUserId;
  if (!userId) {
    throw new AuthError(401, 'Vui lòng đăng nhập để xem lịch sử đặt chỗ.');
  }
  const bookings = await listBookingsByUserId(userId);
  res.json({ success: true, data: bookings });
});

/**
 * GET /api/bookings/:id/messages
 * Lấy lịch sử tin nhắn trao đổi của 1 đơn đặt chỗ (dành cho chủ đơn hoặc đối tác sở hữu cơ sở).
 */
router.get('/:id/messages', requireAuth('USER'), async (req: Request, res: Response) => {
  const userId = res.locals.authUserId;
  const partnerId = res.locals.authPartnerId;
  if (!userId) {
    throw new AuthError(401, 'Vui lòng đăng nhập để xem tin nhắn đơn đặt chỗ.');
  }

  const bookingId = Number.parseInt(String(req.params.id), 10);
  if (!Number.isInteger(bookingId) || bookingId <= 0) {
    throw new AuthError(400, 'Mã đơn đặt chỗ không hợp lệ.');
  }

  const rawAsRole = String(req.query.asRole || '').toUpperCase();
  const preferredRole = rawAsRole === 'PARTNER' ? 'PARTNER' : rawAsRole === 'USER' ? 'USER' : undefined;

  const ctx = await getBookingAccessContext({ bookingId, userId, partnerId, preferredRole });
  if (!ctx) {
    throw new AuthError(403, 'Bạn không có quyền truy cập tin nhắn của đơn đặt chỗ này.');
  }

  const messages = await listBookingMessages(bookingId, ctx.actorRole);
  res.json({
    success: true,
    data: {
      booking: {
        id: String(ctx.bookingId),
        bookingCode: ctx.bookingCode,
        bookingType: ctx.bookingType,
        status: ctx.status,
        placeName: ctx.placeName,
        visitDate: ctx.visitDate,
        checkOutDate: ctx.checkOutDate,
        numGuests: ctx.numGuests,
        note: ctx.note,
      },
      viewerRole: ctx.actorRole,
      canSend: ctx.status === 'PENDING' || ctx.status === 'CONFIRMED',
      canEditSchedule:
        (ctx.actorRole === 'PARTNER' && (ctx.status === 'PENDING' || ctx.status === 'CONFIRMED')) ||
        (ctx.actorRole === 'USER' && ctx.status === 'PENDING'),
      messages,
    },
  });
});

/**
 * POST /api/bookings/:id/messages
 * Gửi tin nhắn trao đổi trên đơn đặt chỗ (vd: yêu cầu đổi giờ, đổi số khách, chốt đơn).
 */
router.post('/:id/messages', requireAuth('USER'), async (req: Request, res: Response) => {
  const userId = res.locals.authUserId;
  const partnerId = res.locals.authPartnerId;
  if (!userId) {
    throw new AuthError(401, 'Vui lòng đăng nhập để gửi tin nhắn.');
  }

  const bookingId = Number.parseInt(String(req.params.id), 10);
  if (!Number.isInteger(bookingId) || bookingId <= 0) {
    throw new AuthError(400, 'Mã đơn đặt chỗ không hợp lệ.');
  }

  const parsed = createBookingMessageSchema.safeParse(req.body);
  if (!parsed.success) {
    const firstMsg = parsed.error.issues[0]?.message || 'Nội dung tin nhắn không hợp lệ.';
    throw new AuthError(400, firstMsg);
  }

  const rawAsRole = String(req.body?.asRole || req.query.asRole || '').toUpperCase();
  const preferredRole = rawAsRole === 'PARTNER' ? 'PARTNER' : rawAsRole === 'USER' ? 'USER' : undefined;

  const ctx = await getBookingAccessContext({ bookingId, userId, partnerId, preferredRole });
  if (!ctx) {
    throw new AuthError(403, 'Bạn không có quyền nhắn tin trên đơn đặt chỗ này.');
  }

  if (ctx.status === 'CANCELLED' || ctx.status === 'COMPLETED') {
    throw new AuthError(400, 'Đơn đặt chỗ đã kết thúc, không thể gửi thêm tin nhắn.');
  }

  const message = await createBookingMessage({
    bookingId,
    senderUserId: userId,
    senderRole: ctx.actorRole,
    content: parsed.data.content,
  });

  res.status(201).json({
    success: true,
    data: message,
    message: 'Đã gửi tin nhắn.',
  });
});

/**
 * PATCH /api/bookings/:id/schedule
 * Cập nhật ngày / số khách / ghi chú giờ đến sau khi trao đổi chốt lịch.
 */
router.patch('/:id/schedule', requireAuth('USER'), async (req: Request, res: Response) => {
  const userId = res.locals.authUserId;
  const partnerId = res.locals.authPartnerId;
  if (!userId) {
    throw new AuthError(401, 'Vui lòng đăng nhập để cập nhật lịch hẹn.');
  }

  const bookingId = Number.parseInt(String(req.params.id), 10);
  if (!Number.isInteger(bookingId) || bookingId <= 0) {
    throw new AuthError(400, 'Mã đơn đặt chỗ không hợp lệ.');
  }

  const parsed = updateBookingScheduleSchema.safeParse(req.body);
  if (!parsed.success) {
    const firstMsg = parsed.error.issues[0]?.message || 'Thông tin lịch hẹn không hợp lệ.';
    throw new AuthError(400, firstMsg);
  }

  const rawAsRole = String(req.body?.asRole || req.query.asRole || '').toUpperCase();
  const preferredRole = rawAsRole === 'PARTNER' ? 'PARTNER' : rawAsRole === 'USER' ? 'USER' : undefined;

  const ctx = await getBookingAccessContext({ bookingId, userId, partnerId, preferredRole });
  if (!ctx) {
    throw new AuthError(403, 'Bạn không có quyền cập nhật đơn đặt chỗ này.');
  }

  const canEdit =
    (ctx.actorRole === 'PARTNER' && (ctx.status === 'PENDING' || ctx.status === 'CONFIRMED')) ||
    (ctx.actorRole === 'USER' && ctx.status === 'PENDING');

  if (!canEdit) {
    throw new AuthError(
      400,
      ctx.actorRole === 'USER'
        ? 'Đơn đã được xác nhận hoặc kết thúc. Vui lòng nhắn tin cho đối tác để hỗ trợ đổi lịch.'
        : 'Đơn đặt chỗ đã kết thúc, không thể thay đổi lịch hẹn.',
    );
  }

  const updated = await updateBookingScheduleTx({
    bookingId,
    bookingType: ctx.bookingType,
    input: parsed.data,
    actorUserId: userId,
    actorRole: ctx.actorRole,
  });

  res.json({
    success: true,
    data: updated,
    message: 'Đã cập nhật lịch hẹn thành công.',
  });
});

export default router;
