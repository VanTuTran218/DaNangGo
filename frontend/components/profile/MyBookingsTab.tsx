'use client';

import { useState } from 'react';
import Link from 'next/link';
import { Calendar, CalendarCheck, RefreshCw, Users, MessageSquare, MessagesSquare } from 'lucide-react';
import { useAsyncData } from '@/hooks/useAsyncData';
import { getMyBookings, type BookingRecord } from '@/lib/api/bookings';
import BookingChatModal from '@/components/bookings/BookingChatModal';

const STATUS_META: Record<
  BookingRecord['status'],
  { label: string; className: string }
> = {
  PENDING: {
    label: 'Chờ xác nhận',
    className: 'bg-amber-50 text-amber-700 border-amber-200',
  },
  CONFIRMED: {
    label: 'Đã xác nhận',
    className: 'bg-teal-50 text-teal-700 border-teal-200',
  },
  COMPLETED: {
    label: 'Hoàn thành',
    className: 'bg-emerald-50 text-emerald-700 border-emerald-200',
  },
  CANCELLED: {
    label: 'Đã hủy',
    className: 'bg-rose-50 text-rose-700 border-rose-200',
  },
};

const TYPE_LABEL: Record<BookingRecord['bookingType'], string> = {
  TABLE: 'Đặt bàn',
  STAY: 'Đặt phòng',
  TICKET: 'Đặt vé',
};

export default function MyBookingsTab() {
  const { data: bookings, loading, error, reload } = useAsyncData(getMyBookings);
  const [chatBooking, setChatBooking] = useState<BookingRecord | null>(null);

  if (loading) {
    return (
      <div className="space-y-3 py-4">
        {[1, 2].map((i) => (
          <div key={i} className="h-24 rounded-xl bg-gray-100 animate-pulse" />
        ))}
      </div>
    );
  }

  if (error) {
    return (
      <div className="p-5 bg-rose-50 border border-rose-200 rounded-xl text-rose-700 text-sm text-center space-y-3">
        <p className="font-semibold">{error}</p>
        <button
          type="button"
          onClick={reload}
          className="px-4 py-2 bg-rose-600 text-white rounded-lg text-xs font-bold hover:bg-rose-700"
        >
          Thử lại
        </button>
      </div>
    );
  }

  if (!bookings || bookings.length === 0) {
    return (
      <div className="text-center py-10 space-y-3">
        <div className="w-12 h-12 rounded-2xl bg-teal-50 text-teal-600 flex items-center justify-center mx-auto">
          <CalendarCheck className="w-6 h-6" />
        </div>
        <p className="text-gray-700 font-semibold text-sm">
          Bạn chưa có yêu cầu đặt chỗ nào.
        </p>
        <p className="text-gray-500 text-xs max-w-sm mx-auto">
          Khi bạn gửi yêu cầu đặt bàn, đặt phòng hoặc đặt vé tại các cơ sở đối tác trên DaNangGo, trạng thái đơn sẽ hiển thị tại đây.
        </p>
        <Link
          href="/khampha"
          className="inline-block px-5 py-2 rounded-full bg-teal-600 hover:bg-teal-700 text-white text-xs font-bold transition-colors"
        >
          Khám phá địa điểm
        </Link>
      </div>
    );
  }

  return (
    <div className="space-y-4">
      <div className="flex items-center justify-between">
        <p className="text-xs font-semibold text-gray-500">
          Tổng cộng {bookings.length} yêu cầu đặt chỗ
        </p>
        <button
          type="button"
          onClick={reload}
          className="inline-flex items-center gap-1.5 text-xs font-semibold text-teal-700 hover:underline cursor-pointer"
        >
          <RefreshCw className="w-3.5 h-3.5" />
          Làm mới
        </button>
      </div>

      <div className="space-y-3">
        {bookings.map((b) => {
          const meta = STATUS_META[b.status] ?? STATUS_META.PENDING;
          return (
            <div
              key={b.id}
              className="rounded-xl border border-gray-100 bg-gray-50/70 p-4 space-y-2.5 hover:border-teal-200 transition-colors"
            >
              <div className="flex flex-wrap items-start justify-between gap-2">
                <div>
                  <div className="flex items-center gap-2 flex-wrap">
                    <span className="font-mono text-xs font-extrabold text-teal-700">
                      {b.bookingCode}
                    </span>
                    <span className="px-2 py-0.5 rounded-full text-[11px] font-semibold bg-white border border-gray-200 text-gray-600">
                      {TYPE_LABEL[b.bookingType] || 'Đặt chỗ'}
                    </span>
                  </div>
                  <Link
                    href={`/places/${b.placeId}`}
                    className="font-bold text-gray-900 hover:text-teal-700 text-sm sm:text-base mt-0.5 inline-block"
                  >
                    {b.placeName}
                  </Link>
                </div>

                <span
                  className={`px-2.5 py-1 rounded-full text-[11px] font-bold border ${meta.className}`}
                >
                  {meta.label}
                </span>
              </div>

              <div className="flex flex-wrap items-center gap-x-4 gap-y-1 text-xs text-gray-600">
                <span className="inline-flex items-center gap-1 font-medium">
                  <Calendar className="w-3.5 h-3.5 text-teal-600" />
                  {b.visitDate}
                  {b.checkOutDate ? ` → ${b.checkOutDate}` : ''}
                </span>
                <span className="inline-flex items-center gap-1 font-medium">
                  <Users className="w-3.5 h-3.5 text-teal-600" />
                  {b.numGuests} khách
                </span>
                {b.totalPrice > 0 ? (
                  <span className="font-bold text-orange-600">
                    Tạm tính: {b.totalPrice.toLocaleString('vi-VN')} VNĐ
                  </span>
                ) : (
                  <span className="text-gray-500">Thanh toán tại cơ sở</span>
                )}
              </div>

              {b.note && (
                <p className="text-xs text-gray-600 bg-white rounded-lg border border-gray-100 px-3 py-2 flex items-start gap-1.5">
                  <MessageSquare className="w-3.5 h-3.5 text-gray-400 shrink-0 mt-0.5" />
                  <span>{b.note}</span>
                </p>
              )}

              <div className="pt-1 flex items-center justify-between gap-2 border-t border-gray-100">
                <span className="text-[11px] text-gray-400">
                  Cần đổi giờ hoặc chốt lại lịch hẹn?
                </span>
                <button
                  type="button"
                  onClick={() => setChatBooking(b)}
                  className="relative inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl bg-teal-50 hover:bg-teal-600 text-teal-700 hover:text-white border border-teal-200 text-xs font-bold transition-colors cursor-pointer"
                >
                  <MessagesSquare className="w-3.5 h-3.5" />
                  Nhắn đối tác
                  {(b.unreadMessageCount ?? 0) > 0 && (
                    <span className="ml-0.5 px-1.5 py-0.2 rounded-full bg-rose-500 text-white text-[10px] font-extrabold leading-4">
                      {b.unreadMessageCount}
                    </span>
                  )}
                </button>
              </div>
            </div>
          );
        })}
      </div>

      {chatBooking && (
        <BookingChatModal
          isOpen={Boolean(chatBooking)}
          onClose={() => {
            setChatBooking(null);
            reload();
          }}
          bookingId={chatBooking.id}
          bookingCode={chatBooking.bookingCode}
          placeName={chatBooking.placeName}
          role="USER"
          onBookingUpdated={reload}
        />
      )}
    </div>
  );
}
