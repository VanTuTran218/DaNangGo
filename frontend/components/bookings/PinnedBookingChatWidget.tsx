'use client';

import { useCallback, useEffect, useState } from 'react';
import { usePathname } from 'next/navigation';
import { Calendar, ChevronRight, MessagesSquare, Pin, X } from 'lucide-react';
import { useAuth } from '@/contexts/AuthContext';
import { getMyBookings, type BookingRecord } from '@/lib/api/bookings';
import BookingChatModal from './BookingChatModal';

export const BOOKINGS_UPDATED_EVENT = 'dananggo:bookings-updated';

const STATUS_BADGE: Record<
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

export default function PinnedBookingChatWidget() {
  const { user, loading: authLoading } = useAuth();
  const pathname = usePathname();

  const [bookings, setBookings] = useState<BookingRecord[]>([]);
  const [listOpen, setListOpen] = useState(false);
  const [activeChat, setActiveChat] = useState<BookingRecord | null>(null);

  const isHiddenRoute =
    pathname?.startsWith('/admin') ||
    pathname?.startsWith('/partner') ||
    pathname?.startsWith('/dang-nhap') ||
    pathname?.startsWith('/dang-ky');

  const loadBookings = useCallback(async () => {
    if (!user || user.role === 'ADMIN') {
      setBookings([]);
      return;
    }
    try {
      const data = await getMyBookings();
      setBookings(data);
    } catch {
      // Im lặng khi không tải được để không làm phiền người dùng
    }
  }, [user]);

  useEffect(() => {
    if (authLoading || !user || user.role === 'ADMIN' || isHiddenRoute) return;

    loadBookings();
    const timer = window.setInterval(loadBookings, 12000);
    const handleUpdated = () => {
      void loadBookings();
    };
    window.addEventListener(BOOKINGS_UPDATED_EVENT, handleUpdated);
    return () => {
      window.clearInterval(timer);
      window.removeEventListener(BOOKINGS_UPDATED_EVENT, handleUpdated);
    };
  }, [authLoading, user, isHiddenRoute, loadBookings]);

  if (authLoading || !user || user.role === 'ADMIN' || isHiddenRoute) {
    return null;
  }

  // Ghim các đơn đang hoạt động (PENDING/CONFIRMED) hoặc đơn có tin nhắn trao đổi
  const pinnedBookings = bookings.filter(
    (b) =>
      b.status === 'PENDING' ||
      b.status === 'CONFIRMED' ||
      (b.messageCount ?? 0) > 0,
  );

  if (pinnedBookings.length === 0) {
    return null;
  }

  const totalUnread = pinnedBookings.reduce(
    (sum, b) => sum + (b.unreadMessageCount ?? 0),
    0,
  );

  const handleTriggerClick = () => {
    if (pinnedBookings.length === 1) {
      setActiveChat(pinnedBookings[0]!);
      setListOpen(false);
    } else {
      setListOpen((prev) => !prev);
    }
  };

  return (
    <>
      <div className="fixed bottom-24 right-4 sm:right-6 z-40 flex flex-col items-end gap-2">
        {/* Danh sách các cuộc hội thoại đơn đặt đang ghim */}
        {listOpen && (
          <div className="w-[310px] sm:w-[340px] max-h-[380px] rounded-2xl bg-white border border-[#D4E2E2] shadow-2xl overflow-hidden flex flex-col">
            <div className="px-4 py-3 bg-[#073B3A] text-white flex items-center justify-between">
              <div className="flex items-center gap-2">
                <Pin className="w-3.5 h-3.5 text-[#5EEAD4]" />
                <span className="text-xs font-extrabold uppercase tracking-wider">
                  Hội thoại đơn đặt ({pinnedBookings.length})
                </span>
              </div>
              <button
                type="button"
                onClick={() => setListOpen(false)}
                aria-label="Đóng danh sách hội thoại"
                className="p-1 rounded-full hover:bg-white/10 transition-colors cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>
            </div>

            <div className="overflow-y-auto divide-y divide-gray-100">
              {pinnedBookings.map((b) => {
                const badge = STATUS_BADGE[b.status] ?? STATUS_BADGE.PENDING;
                const unread = b.unreadMessageCount ?? 0;
                return (
                  <button
                    key={b.id}
                    type="button"
                    onClick={() => {
                      setActiveChat(b);
                      setListOpen(false);
                    }}
                    className="w-full px-4 py-3 text-left hover:bg-[#F6FAFA] transition-colors flex items-center justify-between gap-2.5 cursor-pointer"
                  >
                    <div className="min-w-0 flex-1 space-y-1">
                      <div className="flex items-center gap-1.5 flex-wrap">
                        <span className="font-mono text-[11px] font-extrabold text-[#008F89]">
                          {b.bookingCode}
                        </span>
                        <span
                          className={`px-1.5 py-0.5 rounded-full text-[10px] font-bold border ${badge.className}`}
                        >
                          {badge.label}
                        </span>
                      </div>
                      <p className="text-xs font-bold text-[#14233B] truncate">
                        {b.placeName}
                      </p>
                      <p className="text-[11px] text-[#68798A] flex items-center gap-1">
                        <Calendar className="w-3 h-3 text-[#008F89]" />
                        {b.visitDate} · {b.numGuests} khách
                      </p>
                    </div>

                    <div className="flex items-center gap-1.5 shrink-0">
                      {unread > 0 && (
                        <span className="min-w-[20px] h-5 px-1.5 rounded-full bg-rose-500 text-white text-[10px] font-extrabold inline-flex items-center justify-center">
                          {unread}
                        </span>
                      )}
                      <ChevronRight className="w-4 h-4 text-gray-400" />
                    </div>
                  </button>
                );
              })}
            </div>
          </div>
        )}

        {/* Nút ghim nổi luôn hiển thị */}
        <button
          type="button"
          onClick={handleTriggerClick}
          className="relative inline-flex items-center gap-2 px-4 py-2.5 rounded-full bg-[#073B3A] hover:bg-[#008F89] text-white border border-[#5EEAD4]/40 shadow-[0_10px_28px_rgba(7,59,58,0.42)] transition-all active:scale-95 cursor-pointer"
          title="Mở hội thoại trao đổi với đối tác"
        >
          <MessagesSquare className="w-4 h-4 text-[#5EEAD4]" />
          <span className="text-xs font-bold whitespace-nowrap">
            {pinnedBookings.length === 1
              ? `Nhắn quán · ${pinnedBookings[0]!.bookingCode}`
              : `Tin nhắn đơn (${pinnedBookings.length})`}
          </span>
          {totalUnread > 0 && (
            <span className="min-w-[20px] h-5 px-1.5 rounded-full bg-rose-500 text-white text-[10px] font-extrabold inline-flex items-center justify-center shadow-xs">
              {totalUnread}
            </span>
          )}
        </button>
      </div>

      {activeChat && (
        <BookingChatModal
          isOpen={Boolean(activeChat)}
          onClose={() => {
            setActiveChat(null);
            void loadBookings();
          }}
          bookingId={activeChat.id}
          bookingCode={activeChat.bookingCode}
          placeName={activeChat.placeName}
          role="USER"
          onBookingUpdated={() => {
            void loadBookings();
          }}
        />
      )}
    </>
  );
}
