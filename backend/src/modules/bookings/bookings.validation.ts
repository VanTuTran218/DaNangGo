import { z } from 'zod';

const VIETNAM_TIME_ZONE = 'Asia/Ho_Chi_Minh';
const DAY_MS = 24 * 60 * 60 * 1000;

export type BookingType = 'STAY' | 'TABLE' | 'TICKET';

const vietnamDateFormatter = new Intl.DateTimeFormat('en-CA', {
  timeZone: VIETNAM_TIME_ZONE,
  year: 'numeric',
  month: '2-digit',
  day: '2-digit',
});

export function getTodayVietnamDateString(now: Date = new Date()): string {
  return vietnamDateFormatter.format(now);
}

export function normalizeVietnamPhone(raw: string): string {
  return raw.replace(/[\s.-]/g, '').trim();
}

export function mapPlaceTypeToBookingType(placeType: string): BookingType {
  const upper = String(placeType || '').toUpperCase();
  if (upper === 'ACCOMMODATION') return 'STAY';
  if (upper === 'ATTRACTION') return 'TICKET';
  return 'TABLE';
}

export function calculateNights(checkIn: string, checkOut?: string | null): number {
  if (!checkOut) return 1;
  const start = Date.parse(`${checkIn}T00:00:00Z`);
  const end = Date.parse(`${checkOut}T00:00:00Z`);
  if (!Number.isFinite(start) || !Number.isFinite(end) || end <= start) return 1;
  return Math.max(1, Math.min(30, Math.round((end - start) / DAY_MS)));
}

export function addDaysToDateString(dateStr: string, days: number): string {
  const base = Date.parse(`${dateStr}T00:00:00Z`);
  const target = new Date(base + days * DAY_MS);
  const yyyy = target.getUTCFullYear();
  const mm = String(target.getUTCMonth() + 1).padStart(2, '0');
  const dd = String(target.getUTCDate()).padStart(2, '0');
  return `${yyyy}-${mm}-${dd}`;
}

export function calculateBookingEstimate(input: {
  bookingType: BookingType;
  unitPrice: number;
  numGuests: number;
  nights: number;
}): { unitPrice: number; quantity: number; totalAmount: number } {
  const safePrice = Number.isFinite(input.unitPrice) && input.unitPrice > 0 ? Math.round(input.unitPrice) : 0;
  if (input.bookingType === 'STAY') {
    const nights = Math.max(1, Math.min(30, Math.floor(input.nights)));
    return { unitPrice: safePrice, quantity: nights, totalAmount: safePrice * nights };
  }
  if (input.bookingType === 'TICKET') {
    const guests = Math.max(1, Math.min(50, Math.floor(input.numGuests)));
    return { unitPrice: safePrice, quantity: guests, totalAmount: safePrice * guests };
  }
  // TABLE: đặt bàn thanh toán trực tiếp theo món gọi tại quán
  const guests = Math.max(1, Math.min(50, Math.floor(input.numGuests)));
  return { unitPrice: 0, quantity: guests, totalAmount: 0 };
}

const isoDateRegex = /^\d{4}-\d{2}-\d{2}$/;

export const createBookingSchema = z
  .object({
    placeId: z.coerce.number().int().positive('Mã cơ sở không hợp lệ.'),
    contactName: z
      .string()
      .trim()
      .min(2, 'Vui lòng nhập họ và tên (tối thiểu 2 ký tự).')
      .max(100, 'Họ và tên tối đa 100 ký tự.'),
    contactPhone: z
      .string()
      .trim()
      .transform(normalizeVietnamPhone)
      .refine((v) => /^(\+?84|0)\d{8,10}$/.test(v), 'Số điện thoại không hợp lệ (VD: 0905123456).'),
    visitDate: z
      .string()
      .trim()
      .regex(isoDateRegex, 'Ngày nhận chỗ không đúng định dạng YYYY-MM-DD.'),
    checkOutDate: z
      .string()
      .trim()
      .regex(isoDateRegex, 'Ngày trả phòng không đúng định dạng YYYY-MM-DD.')
      .optional()
      .nullable(),
    numGuests: z.coerce
      .number()
      .int()
      .min(1, 'Số lượng khách tối thiểu là 1.')
      .max(50, 'Số lượng khách tối đa là 50.')
      .default(2),
    roomTypeId: z.coerce.number().int().positive().optional().nullable(),
    note: z.string().trim().max(500, 'Ghi chú tối đa 500 ký tự.').optional().nullable(),
  })
  .superRefine((val, ctx) => {
    const todayVn = getTodayVietnamDateString();
    if (val.visitDate < todayVn) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['visitDate'],
        message: 'Ngày nhận chỗ không được ở trong quá khứ.',
      });
    }
    if (val.checkOutDate) {
      if (val.checkOutDate <= val.visitDate) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ['checkOutDate'],
          message: 'Ngày trả phòng phải sau ngày nhận phòng.',
        });
      } else if (calculateNights(val.visitDate, val.checkOutDate) > 30) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ['checkOutDate'],
          message: 'Thời gian lưu trú tối đa 30 đêm.',
        });
      }
    }
  });

export type CreateBookingInput = z.infer<typeof createBookingSchema>;

export const createBookingMessageSchema = z.object({
  content: z
    .string()
    .trim()
    .min(1, 'Vui lòng nhập nội dung tin nhắn.')
    .max(1000, 'Tin nhắn tối đa 1000 ký tự.'),
});

export type CreateBookingMessageInput = z.infer<typeof createBookingMessageSchema>;

export const updateBookingScheduleSchema = z
  .object({
    visitDate: z
      .string()
      .trim()
      .regex(isoDateRegex, 'Ngày nhận chỗ không đúng định dạng YYYY-MM-DD.'),
    checkOutDate: z
      .string()
      .trim()
      .regex(isoDateRegex, 'Ngày trả phòng không đúng định dạng YYYY-MM-DD.')
      .optional()
      .nullable(),
    numGuests: z.coerce
      .number()
      .int()
      .min(1, 'Số lượng khách tối thiểu là 1.')
      .max(50, 'Số lượng khách tối đa là 50.'),
    note: z.string().trim().max(500, 'Ghi chú tối đa 500 ký tự.').optional().nullable(),
  })
  .superRefine((val, ctx) => {
    const todayVn = getTodayVietnamDateString();
    if (val.visitDate < todayVn) {
      ctx.addIssue({
        code: z.ZodIssueCode.custom,
        path: ['visitDate'],
        message: 'Ngày nhận chỗ không được ở trong quá khứ.',
      });
    }
    if (val.checkOutDate) {
      if (val.checkOutDate <= val.visitDate) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ['checkOutDate'],
          message: 'Ngày trả phòng phải sau ngày nhận phòng.',
        });
      } else if (calculateNights(val.visitDate, val.checkOutDate) > 30) {
        ctx.addIssue({
          code: z.ZodIssueCode.custom,
          path: ['checkOutDate'],
          message: 'Thời gian lưu trú tối đa 30 đêm.',
        });
      }
    }
  });

export type UpdateBookingScheduleInput = z.infer<typeof updateBookingScheduleSchema>;
