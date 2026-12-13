import { apiPost, apiRequest } from './client';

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
  createdAt: string;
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
