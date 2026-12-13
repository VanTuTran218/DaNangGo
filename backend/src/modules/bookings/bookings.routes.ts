import { Router, type Request, type Response } from 'express';
import { requireAuth } from '../../middleware/auth.middleware';
import { AuthError } from '../auth/auth.errors';
import {
  createBookingTx,
  getActiveRoomPrice,
  getBookablePlaceById,
  listBookingsByUserId,
} from './bookings.repository';
import { createBookingSchema } from './bookings.validation';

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

export default router;
