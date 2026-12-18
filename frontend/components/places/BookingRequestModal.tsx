'use client';

import { useEffect, useState } from 'react';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import {
  Calendar,
  CheckCircle2,
  LogIn,
  MessageSquare,
  MessagesSquare,
  Phone,
  ShieldCheck,
  User as UserIcon,
  Users,
  X,
} from 'lucide-react';
import { useAuth } from '@/contexts/AuthContext';
import { createBooking, type BookingRecord } from '@/lib/api/bookings';
import type { PlaceDetail } from '@/lib/api/places';
import BookingChatModal from '@/components/bookings/BookingChatModal';
import { BOOKINGS_UPDATED_EVENT } from '@/components/bookings/PinnedBookingChatWidget';

interface BookingRequestModalProps {
  isOpen: boolean;
  onClose: () => void;
  place: PlaceDetail;
}

function getTodayVietnamDate(): string {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Ho_Chi_Minh',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(new Date());
}

function addDays(dateStr: string, days: number): string {
  const base = Date.parse(`${dateStr}T00:00:00Z`);
  const d = new Date(base + days * 24 * 60 * 60 * 1000);
  const yyyy = d.getUTCFullYear();
  const mm = String(d.getUTCMonth() + 1).padStart(2, '0');
  const dd = String(d.getUTCDate()).padStart(2, '0');
  return `${yyyy}-${mm}-${dd}`;
}

export default function BookingRequestModal({
  isOpen,
  onClose,
  place,
}: BookingRequestModalProps) {
  const { user, loading: authLoading } = useAuth();
  const pathname = usePathname();

  const today = getTodayVietnamDate();
  const isAccommodation = place.place_type === 'ACCOMMODATION';
  const isAttraction = place.place_type === 'ATTRACTION';

  const [contactName, setContactName] = useState('');
  const [contactPhone, setContactPhone] = useState('');
  const [visitDate, setVisitDate] = useState(today);
  const [checkOutDate, setCheckOutDate] = useState(addDays(today, 1));
  const [numGuests, setNumGuests] = useState(2);
  const [roomTypeId, setRoomTypeId] = useState<string>('');
  const [note, setNote] = useState('');
  const [submitting, setSubmitting] = useState(false);
  const [error, setError] = useState<string | null>(null);
  const [createdBooking, setCreatedBooking] = useState<BookingRecord | null>(null);
  const [chatOpen, setChatOpen] = useState(false);

  useEffect(() => {
    if (!isOpen) return;
    setError(null);
    setCreatedBooking(null);
    setChatOpen(false);
    const freshToday = getTodayVietnamDate();
    setVisitDate(freshToday);
    setCheckOutDate(addDays(freshToday, 1));
    if (user) {
      setContactName((prev) => prev || user.name || '');
      setContactPhone((prev) => prev || user.phone || '');
    }
    if (isAccommodation && place.room_types && place.room_types.length > 0) {
      setRoomTypeId(String(place.room_types[0].room_type_id));
    } else {
      setRoomTypeId('');
    }
  }, [isOpen, user, isAccommodation, place.room_types]);

  if (!isOpen) return null;

  const titleLabel = isAccommodation
    ? 'Gửi yêu cầu đặt phòng'
    : isAttraction
      ? 'Gửi yêu cầu đặt vé'
      : 'Gửi yêu cầu đặt bàn';

  const dateLabel = isAccommodation
    ? 'Ngày nhận phòng'
    : isAttraction
      ? 'Ngày tham quan'
      : 'Ngày đến quán';

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    setError(null);

    if (contactName.trim().length < 2) {
      setError('Vui lòng nhập họ và tên của bạn.');
      return;
    }
    const cleanedPhone = contactPhone.replace(/[\s.-]/g, '').trim();
    if (!/^(\+?84|0)\d{8,10}$/.test(cleanedPhone)) {
      setError('Số điện thoại không hợp lệ (VD: 0905123456).');
      return;
    }
    if (isAccommodation && checkOutDate <= visitDate) {
      setError('Ngày trả phòng phải sau ngày nhận phòng.');
      return;
    }

    setSubmitting(true);
    try {
      const { booking } = await createBooking({
        placeId: place.place_id,
        contactName: contactName.trim(),
        contactPhone: cleanedPhone,
        visitDate,
        checkOutDate: isAccommodation ? checkOutDate : null,
        numGuests,
        roomTypeId: isAccommodation && roomTypeId ? Number(roomTypeId) : null,
        note: note.trim() || undefined,
      });
      setCreatedBooking(booking);
      setNote('');
      if (typeof window !== 'undefined') {
        window.dispatchEvent(new Event(BOOKINGS_UPDATED_EVENT));
      }
    } catch (err: any) {
      setError(err?.message || 'Không thể gửi yêu cầu đặt chỗ. Vui lòng thử lại.');
    } finally {
      setSubmitting(false);
    }
  };

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-[#071F26]/70 backdrop-blur-xs"
      role="dialog"
      aria-modal="true"
      aria-labelledby="booking-request-modal-title"
    >
      <div className="bg-white rounded-[24px] max-w-lg w-full p-6 sm:p-7 shadow-2xl border border-[#E2ECEC] relative max-h-[90vh] overflow-y-auto">
        <button
          type="button"
          onClick={onClose}
          aria-label="Đóng"
          className="absolute right-4 top-4 p-1.5 text-[#68798A] hover:text-[#14233B] hover:bg-[#F6FAFA] rounded-full transition-colors cursor-pointer"
        >
          <X className="w-5 h-5" />
        </button>

        <div className="pr-8 pb-4 border-b border-[#E2ECEC]">
          <p className="text-[11px] font-bold uppercase tracking-[0.14em] text-[#008F89]">
            Đặt chỗ qua DaNangGo
          </p>
          <h3
            id="booking-request-modal-title"
            className="text-lg sm:text-xl font-extrabold text-[#14233B] mt-0.5"
          >
            {titleLabel}
          </h3>
          <p className="text-xs text-[#68798A] mt-1 line-clamp-1">{place.name}</p>
        </div>

        {authLoading ? (
          <div className="py-10 text-center text-sm text-[#68798A]">
            Đang kiểm tra tài khoản...
          </div>
        ) : !user ? (
          <div className="py-8 text-center space-y-4">
            <div className="w-12 h-12 rounded-2xl bg-[#E9F8F5] text-[#008F89] flex items-center justify-center mx-auto">
              <LogIn className="w-6 h-6" />
            </div>
            <div className="space-y-1">
              <p className="font-bold text-[#14233B]">Đăng nhập để gửi yêu cầu đặt chỗ</p>
              <p className="text-xs text-[#68798A] max-w-xs mx-auto">
                Vui lòng đăng nhập tài khoản DaNangGo để đối tác có thể xác nhận đơn và liên hệ lại cho bạn.
              </p>
            </div>
            <Link
              href={`/dang-nhap?redirect=${encodeURIComponent(pathname || `/places/${place.place_id}`)}`}
              className="inline-flex items-center gap-2 px-5 py-2.5 rounded-full bg-[#008F89] hover:bg-[#073B3A] text-white font-bold text-xs uppercase tracking-wider transition-colors"
            >
              <LogIn className="w-4 h-4" />
              Đăng nhập ngay
            </Link>
          </div>
        ) : createdBooking ? (
          <div className="py-6 space-y-5">
            <div className="text-center space-y-2">
              <div className="w-14 h-14 rounded-full bg-emerald-50 border border-emerald-200 text-emerald-600 flex items-center justify-center mx-auto">
                <CheckCircle2 className="w-8 h-8" />
              </div>
              <h4 className="text-lg font-extrabold text-[#14233B]">
                Đã gửi yêu cầu thành công!
              </h4>
              <p className="text-xs text-[#68798A]">
                Mã đơn của bạn là{' '}
                <span className="font-mono font-extrabold text-[#008F89]">
                  {createdBooking.bookingCode}
                </span>
                . Đối tác sẽ xem và xác nhận đơn cho bạn sớm nhất.
              </p>
            </div>

            <div className="bg-[#F6FAFA] border border-[#E2ECEC] rounded-2xl p-4 space-y-2 text-xs text-[#14233B]">
              <div className="flex justify-between gap-2">
                <span className="text-[#68798A]">Cơ sở:</span>
                <span className="font-bold text-right">{createdBooking.placeName}</span>
              </div>
              <div className="flex justify-between gap-2">
                <span className="text-[#68798A]">Người đặt:</span>
                <span className="font-semibold">
                  {createdBooking.contactName} — {createdBooking.contactPhone}
                </span>
              </div>
              <div className="flex justify-between gap-2">
                <span className="text-[#68798A]">{dateLabel}:</span>
                <span className="font-bold text-[#008F89]">
                  {createdBooking.visitDate}
                  {createdBooking.checkOutDate ? ` → ${createdBooking.checkOutDate}` : ''}
                </span>
              </div>
              <div className="flex justify-between gap-2">
                <span className="text-[#68798A]">Số lượng khách:</span>
                <span className="font-semibold">{createdBooking.numGuests} khách</span>
              </div>
              {createdBooking.totalPrice > 0 && (
                <div className="flex justify-between gap-2 pt-2 border-t border-[#E2ECEC]">
                  <span className="text-[#68798A] font-semibold">Tạm tính tại cơ sở:</span>
                  <span className="font-extrabold text-[#CB712D]">
                    {createdBooking.totalPrice.toLocaleString('vi-VN')} VNĐ
                  </span>
                </div>
              )}
            </div>

            <div className="flex flex-col sm:flex-row gap-2.5">
              <button
                type="button"
                onClick={() => setChatOpen(true)}
                className="flex-1 py-3 px-4 rounded-full bg-[#E9F8F5] hover:bg-[#008F89] text-[#008F89] hover:text-white border border-[#BDE8E0] font-bold text-xs uppercase tracking-wider transition-colors inline-flex items-center justify-center gap-1.5 cursor-pointer"
              >
                <MessagesSquare className="w-4 h-4" />
                Nhắn đối tác / Đổi giờ
              </button>
              <button
                type="button"
                onClick={onClose}
                className="flex-1 py-3 px-4 rounded-full bg-[#073B3A] hover:bg-[#008F89] text-white font-bold text-xs uppercase tracking-wider transition-colors cursor-pointer"
              >
                Hoàn tất
              </button>
            </div>
          </div>
        ) : (
          <form onSubmit={handleSubmit} className="pt-4 space-y-4">
            <div className="rounded-xl bg-[#E9F8F5] border border-[#BDE8E0] px-3.5 py-2.5 text-xs text-[#073B3A] flex items-start gap-2">
              <ShieldCheck className="w-4 h-4 text-[#008F89] shrink-0 mt-0.5" />
              <span>
                Yêu cầu được gửi trực tiếp tới Đối tác quản lý cơ sở. Thanh toán trực tiếp tại cơ sở — DaNangGo không thu tiền trước.
              </span>
            </div>

            {error && (
              <div
                role="alert"
                className="p-3 rounded-xl bg-rose-50 border border-rose-200 text-rose-700 text-xs font-semibold"
              >
                {error}
              </div>
            )}

            <div className="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
              <div>
                <label className="block text-xs font-bold text-[#14233B] mb-1">
                  Họ và tên *
                </label>
                <div className="relative">
                  <UserIcon className="w-4 h-4 text-[#68798A] absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type="text"
                    required
                    value={contactName}
                    onChange={(e) => setContactName(e.target.value)}
                    placeholder="Nguyễn Văn An"
                    className="w-full pl-9 pr-3 py-2.5 text-sm border border-[#D4E2E2] rounded-xl focus:outline-none focus:ring-2 focus:ring-[#008F89] text-[#14233B]"
                  />
                </div>
              </div>

              <div>
                <label className="block text-xs font-bold text-[#14233B] mb-1">
                  Số điện thoại *
                </label>
                <div className="relative">
                  <Phone className="w-4 h-4 text-[#68798A] absolute left-3 top-1/2 -translate-y-1/2" />
                  <input
                    type="tel"
                    required
                    value={contactPhone}
                    onChange={(e) => setContactPhone(e.target.value)}
                    placeholder="0905123456"
                    className="w-full pl-9 pr-3 py-2.5 text-sm border border-[#D4E2E2] rounded-xl focus:outline-none focus:ring-2 focus:ring-[#008F89] text-[#14233B]"
                  />
                </div>
              </div>
            </div>

            <div className={`grid grid-cols-1 ${isAccommodation ? 'sm:grid-cols-2' : 'sm:grid-cols-2'} gap-3.5`}>
              <div>
                <label className="block text-xs font-bold text-[#14233B] mb-1">
                  {dateLabel} *
                </label>
                <div className="relative">
                  <Calendar className="w-4 h-4 text-[#68798A] absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
                  <input
                    type="date"
                    required
                    min={today}
                    value={visitDate}
                    onChange={(e) => {
                      const next = e.target.value;
                      setVisitDate(next);
                      if (isAccommodation && checkOutDate <= next) {
                        setCheckOutDate(addDays(next, 1));
                      }
                    }}
                    className="w-full pl-9 pr-3 py-2.5 text-sm border border-[#D4E2E2] rounded-xl focus:outline-none focus:ring-2 focus:ring-[#008F89] text-[#14233B]"
                  />
                </div>
              </div>

              {isAccommodation ? (
                <div>
                  <label className="block text-xs font-bold text-[#14233B] mb-1">
                    Ngày trả phòng *
                  </label>
                  <div className="relative">
                    <Calendar className="w-4 h-4 text-[#68798A] absolute left-3 top-1/2 -translate-y-1/2 pointer-events-none" />
                    <input
                      type="date"
                      required
                      min={addDays(visitDate, 1)}
                      value={checkOutDate}
                      onChange={(e) => setCheckOutDate(e.target.value)}
                      className="w-full pl-9 pr-3 py-2.5 text-sm border border-[#D4E2E2] rounded-xl focus:outline-none focus:ring-2 focus:ring-[#008F89] text-[#14233B]"
                    />
                  </div>
                </div>
              ) : (
                <div>
                  <label className="block text-xs font-bold text-[#14233B] mb-1">
                    Số lượng khách *
                  </label>
                  <div className="relative">
                    <Users className="w-4 h-4 text-[#68798A] absolute left-3 top-1/2 -translate-y-1/2" />
                    <input
                      type="number"
                      required
                      min={1}
                      max={50}
                      value={numGuests}
                      onChange={(e) => setNumGuests(Math.max(1, Math.min(50, Number(e.target.value) || 1)))}
                      className="w-full pl-9 pr-3 py-2.5 text-sm border border-[#D4E2E2] rounded-xl focus:outline-none focus:ring-2 focus:ring-[#008F89] text-[#14233B]"
                    />
                  </div>
                </div>
              )}
            </div>

            {isAccommodation && (
              <div className="grid grid-cols-1 sm:grid-cols-2 gap-3.5">
                <div>
                  <label className="block text-xs font-bold text-[#14233B] mb-1">
                    Số lượng khách *
                  </label>
                  <div className="relative">
                    <Users className="w-4 h-4 text-[#68798A] absolute left-3 top-1/2 -translate-y-1/2" />
                    <input
                      type="number"
                      required
                      min={1}
                      max={50}
                      value={numGuests}
                      onChange={(e) => setNumGuests(Math.max(1, Math.min(50, Number(e.target.value) || 1)))}
                      className="w-full pl-9 pr-3 py-2.5 text-sm border border-[#D4E2E2] rounded-xl focus:outline-none focus:ring-2 focus:ring-[#008F89] text-[#14233B]"
                    />
                  </div>
                </div>

                {place.room_types && place.room_types.length > 0 && (
                  <div>
                    <label className="block text-xs font-bold text-[#14233B] mb-1">
                      Loại phòng
                    </label>
                    <select
                      value={roomTypeId}
                      onChange={(e) => setRoomTypeId(e.target.value)}
                      className="w-full px-3 py-2.5 text-sm border border-[#D4E2E2] rounded-xl focus:outline-none focus:ring-2 focus:ring-[#008F89] text-[#14233B] bg-white"
                    >
                      {place.room_types.map((room) => (
                        <option key={room.room_type_id} value={String(room.room_type_id)}>
                          {room.name} ({Number(room.price_per_night).toLocaleString('vi-VN')}đ/đêm)
                        </option>
                      ))}
                    </select>
                  </div>
                )}
              </div>
            )}

            <div>
              <label className="block text-xs font-bold text-[#14233B] mb-1">
                Ghi chú (giờ đến, yêu cầu đặc biệt...)
              </label>
              <div className="relative">
                <MessageSquare className="w-4 h-4 text-[#68798A] absolute left-3 top-3" />
                <textarea
                  rows={2}
                  maxLength={500}
                  value={note}
                  onChange={(e) => setNote(e.target.value)}
                  placeholder={
                    isAccommodation
                      ? 'VD: Nhận phòng khoảng 15:00, ưu tiên phòng tầng cao...'
                      : 'VD: Đến lúc 19:00, cần bàn yên tĩnh gần cửa sổ...'
                  }
                  className="w-full pl-9 pr-3 py-2 text-sm border border-[#D4E2E2] rounded-xl focus:outline-none focus:ring-2 focus:ring-[#008F89] text-[#14233B]"
                />
              </div>
            </div>

            <div className="flex items-center justify-end gap-2.5 pt-2">
              <button
                type="button"
                onClick={onClose}
                className="px-4 py-2.5 rounded-full bg-gray-100 hover:bg-gray-200 text-gray-700 font-bold text-xs transition-colors cursor-pointer"
              >
                Hủy
              </button>
              <button
                type="submit"
                disabled={submitting}
                className="px-6 py-2.5 rounded-full bg-[#CB712D] hover:bg-[#D97A32] disabled:opacity-60 text-white font-bold text-xs uppercase tracking-wider shadow-md transition-colors cursor-pointer"
              >
                {submitting ? 'Đang gửi...' : 'Gửi yêu cầu đặt chỗ'}
              </button>
            </div>
          </form>
        )}
      </div>

      {createdBooking && chatOpen && (
        <BookingChatModal
          isOpen={chatOpen}
          onClose={() => setChatOpen(false)}
          bookingId={createdBooking.id}
          bookingCode={createdBooking.bookingCode}
          placeName={createdBooking.placeName}
          role="USER"
        />
      )}
    </div>
  );
}
