import { apiPatch, apiPost, apiRequest } from './client';

export interface CreateBookingPayload {
  placeId: number;
  contactName: string;
  contactPhone: string;
  visitDate: string;
  checkOutDate?: string | null;
  numGuests: number;
  roomTypeId?: number | null;
  note?: string;
}

export interface BookingRecord {
  id: string;
  bookingCode: string;
  placeId: string;
  placeName: string;
  bookingType: 'STAY' | 'TABLE' | 'TICKET';
  status: 'PENDING' | 'CONFIRMED' | 'COMPLETED' | 'CANCELLED';
  contactName: string;
  contactPhone: string;
  visitDate: string;
  checkOutDate: string | null;
  numGuests: number;
  totalPrice: number;
  note: string;
  unreadMessageCount?: number;
  messageCount?: number;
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

export interface BookingMessagesThread {
  booking: {
    id: string;
    bookingCode: string;
    bookingType: 'STAY' | 'TABLE' | 'TICKET';
    status: 'PENDING' | 'CONFIRMED' | 'COMPLETED' | 'CANCELLED';
    placeName: string;
    visitDate: string;
    checkOutDate: string | null;
    numGuests: number;
    note: string;
  };
  viewerRole: 'USER' | 'PARTNER';
  canSend: boolean;
  canEditSchedule: boolean;
  messages: BookingMessageRecord[];
}

export interface UpdateBookingSchedulePayload {
  visitDate: string;
  checkOutDate?: string | null;
  numGuests: number;
  note?: string;
}

export async function createBooking(
  payload: CreateBookingPayload,
): Promise<{ booking: BookingRecord; message: string }> {
  const res = await apiPost<BookingRecord>('/api/bookings', payload);
  if (!res.data) {
    throw new Error(res.message || 'Không thể gửi yêu cầu đặt chỗ.');
  }
  return {
    booking: res.data,
    message: res.message || 'Đã gửi yêu cầu đặt chỗ thành công.',
  };
}

export async function getMyBookings(): Promise<BookingRecord[]> {
  const res = await apiRequest<BookingRecord[]>('/api/bookings/me');
  return res.data ?? [];
}

export async function getBookingMessages(
  bookingId: string,
  asRole?: 'USER' | 'PARTNER',
): Promise<BookingMessagesThread> {
  const query = asRole ? `?asRole=${asRole}` : '';
  const res = await apiRequest<BookingMessagesThread>(
    `/api/bookings/${encodeURIComponent(bookingId)}/messages${query}`,
  );
  if (!res.data) {
    throw new Error(res.message || 'Không thể tải tin nhắn đơn đặt chỗ.');
  }
  return res.data;
}

export async function sendBookingMessage(
  bookingId: string,
  content: string,
  asRole?: 'USER' | 'PARTNER',
): Promise<BookingMessageRecord> {
  const res = await apiPost<BookingMessageRecord>(
    `/api/bookings/${encodeURIComponent(bookingId)}/messages`,
    { content, ...(asRole ? { asRole } : {}) },
  );
  if (!res.data) {
    throw new Error(res.message || 'Không thể gửi tin nhắn.');
  }
  return res.data;
}

export async function updateBookingSchedule(
  bookingId: string,
  payload: UpdateBookingSchedulePayload,
  asRole?: 'USER' | 'PARTNER',
): Promise<{
  visitDate: string;
  checkOutDate: string | null;
  numGuests: number;
  note: string;
  systemMessage: BookingMessageRecord;
}> {
  const res = await apiPatch<{
    visitDate: string;
    checkOutDate: string | null;
    numGuests: number;
    note: string;
    systemMessage: BookingMessageRecord;
  }>(`/api/bookings/${encodeURIComponent(bookingId)}/schedule`, {
    ...payload,
    ...(asRole ? { asRole } : {}),
  });
  if (!res.data) {
    throw new Error(res.message || 'Không thể cập nhật lịch hẹn.');
  }
  return res.data;
}
