'use client';

import { useCallback, useEffect, useRef, useState } from 'react';
import {
  Calendar,
  CalendarClock,
  Check,
  Loader2,
  MessageSquare,
  Send,
  Users,
  X,
} from 'lucide-react';
import {
  getBookingMessages,
  sendBookingMessage,
  updateBookingSchedule,
  type BookingMessageRecord,
  type BookingMessagesThread,
} from '@/lib/api/bookings';

interface BookingChatModalProps {
  isOpen: boolean;
  onClose: () => void;
  bookingId: string;
  bookingCode?: string;
  placeName?: string;
  role: 'USER' | 'PARTNER';
  onBookingUpdated?: () => void;
}

const USER_QUICK_REPLIES = [
  'Mình muốn đổi giờ đến sang ',
  'Mình muốn thay đổi số lượng khách thành ',
  'Quán còn bàn khung giờ khác không ạ?',
];

const PARTNER_QUICK_REPLIES = [
  'Quán đã nhận yêu cầu, bạn muốn đổi sang mấy giờ ạ?',
  'Quán đã cập nhật lại lịch hẹn cho bạn rồi nhé!',
  'Cảm ơn bạn, quán đã giữ chỗ cho bạn!',
];

const STATUS_LABELS: Record<string, { label: string; className: string }> = {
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

function getTodayVietnamDate(): string {
  return new Intl.DateTimeFormat('en-CA', {
    timeZone: 'Asia/Ho_Chi_Minh',
    year: 'numeric',
    month: '2-digit',
    day: '2-digit',
  }).format(new Date());
}

function formatMessageTime(iso: string): string {
  try {
    return new Intl.DateTimeFormat('vi-VN', {
      hour: '2-digit',
      minute: '2-digit',
      day: '2-digit',
      month: '2-digit',
    }).format(new Date(iso));
  } catch {
    return '';
  }
}

export default function BookingChatModal({
  isOpen,
  onClose,
  bookingId,
  bookingCode,
  placeName,
  role,
  onBookingUpdated,
}: BookingChatModalProps) {
  const [thread, setThread] = useState<BookingMessagesThread | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [draft, setDraft] = useState('');
  const [sending, setSending] = useState(false);

  // Form đổi lịch hẹn (ngày / giờ đến / số khách)
  const [showScheduleEditor, setShowScheduleEditor] = useState(false);
  const [editDate, setEditDate] = useState('');
  const [editCheckOut, setEditCheckOut] = useState('');
  const [editGuests, setEditGuests] = useState(2);
  const [editNote, setEditNote] = useState('');
  const [savingSchedule, setSavingSchedule] = useState(false);
  const [scheduleError, setScheduleError] = useState<string | null>(null);

  const messagesEndRef = useRef<HTMLDivElement | null>(null);
  const inputRef = useRef<HTMLTextAreaElement | null>(null);
  const prevCountRef = useRef(0);

  const fetchThread = useCallback(
    async (silent = false) => {
      if (!silent) {
        setLoading(true);
        setError(null);
      }
      try {
        const data = await getBookingMessages(bookingId, role);
        setThread(data);
        if (!silent) {
          setEditDate(data.booking.visitDate || getTodayVietnamDate());
          setEditCheckOut(data.booking.checkOutDate || '');
          setEditGuests(data.booking.numGuests || 2);
          setEditNote(data.booking.note || '');
        }
      } catch (err: any) {
        if (!silent) {
          setError(err?.message || 'Không thể tải hội thoại của đơn đặt chỗ.');
        }
      } finally {
        if (!silent) setLoading(false);
      }
    },
    [bookingId, role],
  );

  useEffect(() => {
    if (!isOpen || !bookingId) return;
    prevCountRef.current = 0;
    setShowScheduleEditor(false);
    setScheduleError(null);
    fetchThread(false);

    const timer = window.setInterval(() => {
      fetchThread(true);
    }, 5000);

    return () => window.clearInterval(timer);
  }, [isOpen, bookingId, fetchThread]);

  useEffect(() => {
    const count = thread?.messages.length ?? 0;
    if (count > prevCountRef.current) {
      messagesEndRef.current?.scrollIntoView({ behavior: 'smooth' });
    }
    prevCountRef.current = count;
  }, [thread?.messages.length]);

  if (!isOpen) return null;

  const handleSend = async (e?: React.FormEvent) => {
    e?.preventDefault();
    const content = draft.trim();
    if (!content || sending || !thread?.canSend) return;

    setSending(true);
    setError(null);
    try {
      const created = await sendBookingMessage(bookingId, content, role);
      setDraft('');
      setThread((prev) =>
        prev
          ? {
              ...prev,
              messages: [...prev.messages, created],
            }
          : prev,
      );
      onBookingUpdated?.();
    } catch (err: any) {
      setError(err?.message || 'Không thể gửi tin nhắn. Vui lòng thử lại.');
    } finally {
      setSending(false);
    }
  };

  const handleQuickReply = (text: string) => {
    setDraft(text);
    inputRef.current?.focus();
  };

  const handleSaveSchedule = async (e: React.FormEvent) => {
    e.preventDefault();
    if (!thread) return;
    setScheduleError(null);

    if (!editDate) {
      setScheduleError('Vui lòng chọn ngày nhận chỗ.');
      return;
    }
    if (thread.booking.bookingType === 'STAY' && editCheckOut && editCheckOut <= editDate) {
      setScheduleError('Ngày trả phòng phải sau ngày nhận phòng.');
      return;
    }

    setSavingSchedule(true);
    try {
      const updated = await updateBookingSchedule(
        bookingId,
        {
          visitDate: editDate,
          checkOutDate: thread.booking.bookingType === 'STAY' ? editCheckOut || null : null,
          numGuests: editGuests,
          note: editNote.trim(),
        },
        role,
      );
      setThread((prev) =>
        prev
          ? {
              ...prev,
              booking: {
                ...prev.booking,
                visitDate: updated.visitDate,
                checkOutDate: updated.checkOutDate,
                numGuests: updated.numGuests,
                note: updated.note,
              },
              messages: [...prev.messages, updated.systemMessage],
            }
          : prev,
      );
      setShowScheduleEditor(false);
      onBookingUpdated?.();
    } catch (err: any) {
      setScheduleError(err?.message || 'Không thể cập nhật lịch hẹn.');
    } finally {
      setSavingSchedule(false);
    }
  };

  const quickReplies = role === 'PARTNER' ? PARTNER_QUICK_REPLIES : USER_QUICK_REPLIES;
  const bookingInfo = thread?.booking;
  const statusMeta = bookingInfo
    ? (STATUS_LABELS[bookingInfo.status] ?? STATUS_LABELS.PENDING)
    : null;
  const today = getTodayVietnamDate();

  return (
    <div
      className="fixed inset-0 z-50 flex items-center justify-center p-3 sm:p-4 bg-[#071F26]/70 backdrop-blur-xs"
      role="dialog"
      aria-modal="true"
      aria-labelledby="booking-chat-modal-title"
    >
      <div className="bg-white rounded-[24px] max-w-xl w-full h-[85vh] max-h-[720px] shadow-2xl border border-[#E2ECEC] flex flex-col overflow-hidden">
        {/* Header */}
        <div className="px-5 py-4 border-b border-[#E2ECEC] bg-[#F6FAFA] shrink-0">
          <div className="flex items-start justify-between gap-3">
            <div className="min-w-0">
              <div className="flex items-center gap-2 flex-wrap">
                <span className="inline-flex items-center gap-1.5 font-mono text-xs font-extrabold text-[#008F89]">
                  <MessageSquare className="w-3.5 h-3.5" />
                  {bookingInfo?.bookingCode || bookingCode || `DNG-${bookingId.padStart(6, '0')}`}
                </span>
                {statusMeta && (
                  <span
                    className={`px-2 py-0.5 rounded-full text-[10px] font-bold border ${statusMeta.className}`}
                  >
                    {statusMeta.label}
                  </span>
                )}
              </div>
              <h3
                id="booking-chat-modal-title"
                className="text-sm sm:text-base font-extrabold text-[#14233B] truncate mt-0.5"
              >
                {bookingInfo?.placeName || placeName || 'Trao đổi đơn đặt chỗ'}
              </h3>
            </div>

            <div className="flex items-center gap-1.5 shrink-0">
              {thread?.canEditSchedule && (
                <button
                  type="button"
                  onClick={() => setShowScheduleEditor((v) => !v)}
                  className={`inline-flex items-center gap-1.5 px-3 py-1.5 rounded-xl text-xs font-bold border transition-colors cursor-pointer ${
                    showScheduleEditor
                      ? 'bg-[#008F89] text-white border-[#008F89]'
                      : 'bg-white text-[#008F89] border-[#BDE8E0] hover:bg-[#E9F8F5]'
                  }`}
                >
                  <CalendarClock className="w-3.5 h-3.5" />
                  Đổi lịch hẹn
                </button>
              )}
              <button
                type="button"
                onClick={onClose}
                aria-label="Đóng"
                className="p-1.5 text-[#68798A] hover:text-[#14233B] hover:bg-white rounded-full transition-colors cursor-pointer"
              >
                <X className="w-5 h-5" />
              </button>
            </div>
          </div>

          {/* Tóm tắt lịch hẹn hiện tại */}
          {bookingInfo && (
            <div className="mt-2.5 flex flex-wrap items-center gap-x-3 gap-y-1 text-xs text-[#68798A]">
              <span className="inline-flex items-center gap-1 font-semibold text-[#14233B]">
                <Calendar className="w-3.5 h-3.5 text-[#008F89]" />
                {bookingInfo.visitDate}
                {bookingInfo.checkOutDate ? ` → ${bookingInfo.checkOutDate}` : ''}
              </span>
              <span className="inline-flex items-center gap-1 font-semibold text-[#14233B]">
                <Users className="w-3.5 h-3.5 text-[#008F89]" />
                {bookingInfo.numGuests} khách
              </span>
              {bookingInfo.note && (
                <span className="truncate max-w-full text-[#68798A]">
                  • Ghi chú: <strong className="text-[#14233B]">{bookingInfo.note}</strong>
                </span>
              )}
            </div>
          )}

          {/* Panel cập nhật nhanh lịch hẹn */}
          {showScheduleEditor && bookingInfo && (
            <form
              onSubmit={handleSaveSchedule}
              className="mt-3 p-3.5 rounded-2xl bg-white border border-[#BDE8E0] space-y-3"
            >
              <div className="flex items-center justify-between">
                <p className="text-xs font-extrabold text-[#073B3A]">
                  Cập nhật ngày, số khách & ghi chú giờ đến
                </p>
                <button
                  type="button"
                  onClick={() => setShowScheduleEditor(false)}
                  className="text-[11px] font-semibold text-[#68798A] hover:text-[#14233B] cursor-pointer"
                >
                  Đóng
                </button>
              </div>

              {scheduleError && (
                <p className="text-xs font-semibold text-rose-600 bg-rose-50 border border-rose-200 rounded-lg px-2.5 py-1.5">
                  {scheduleError}
                </p>
              )}

              <div className="grid grid-cols-2 sm:grid-cols-3 gap-2.5">
                <div>
                  <label className="block text-[11px] font-bold text-[#68798A] mb-1">
                    Ngày nhận chỗ
                  </label>
                  <input
                    type="date"
                    required
                    min={today}
                    value={editDate}
                    onChange={(e) => setEditDate(e.target.value)}
                    className="w-full px-2.5 py-1.5 text-xs border border-[#D4E2E2] rounded-xl text-[#14233B] focus:outline-none focus:ring-2 focus:ring-[#008F89]"
                  />
                </div>

                {bookingInfo.bookingType === 'STAY' && (
                  <div>
                    <label className="block text-[11px] font-bold text-[#68798A] mb-1">
                      Ngày trả phòng
                    </label>
                    <input
                      type="date"
                      required
                      min={editDate || today}
                      value={editCheckOut}
                      onChange={(e) => setEditCheckOut(e.target.value)}
                      className="w-full px-2.5 py-1.5 text-xs border border-[#D4E2E2] rounded-xl text-[#14233B] focus:outline-none focus:ring-2 focus:ring-[#008F89]"
                    />
                  </div>
                )}

                <div>
                  <label className="block text-[11px] font-bold text-[#68798A] mb-1">
                    Số khách
                  </label>
                  <input
                    type="number"
                    required
                    min={1}
                    max={50}
                    value={editGuests}
                    onChange={(e) =>
                      setEditGuests(Math.max(1, Math.min(50, Number(e.target.value) || 1)))
                    }
                    className="w-full px-2.5 py-1.5 text-xs border border-[#D4E2E2] rounded-xl text-[#14233B] focus:outline-none focus:ring-2 focus:ring-[#008F89]"
                  />
                </div>
              </div>

              <div>
                <label className="block text-[11px] font-bold text-[#68798A] mb-1">
                  Ghi chú / Giờ đến dự kiến
                </label>
                <input
                  type="text"
                  maxLength={500}
                  value={editNote}
                  onChange={(e) => setEditNote(e.target.value)}
                  placeholder="VD: Đổi sang 19:30, bàn gần cửa sổ..."
                  className="w-full px-3 py-1.5 text-xs border border-[#D4E2E2] rounded-xl text-[#14233B] focus:outline-none focus:ring-2 focus:ring-[#008F89]"
                />
              </div>

              <div className="flex justify-end">
                <button
                  type="submit"
                  disabled={savingSchedule}
                  className="inline-flex items-center gap-1.5 px-4 py-1.5 rounded-xl bg-[#008F89] hover:bg-[#073B3A] disabled:opacity-60 text-white text-xs font-bold transition-colors cursor-pointer"
                >
                  {savingSchedule ? (
                    <Loader2 className="w-3.5 h-3.5 animate-spin" />
                  ) : (
                    <Check className="w-3.5 h-3.5" />
                  )}
                  Lưu lịch hẹn mới
                </button>
              </div>
            </form>
          )}
        </div>

        {/* Danh sách tin nhắn */}
        <div className="flex-1 overflow-y-auto px-5 py-4 space-y-3 bg-[#FBFDFF]">
          {loading ? (
            <div className="h-full flex items-center justify-center text-xs text-[#68798A] gap-2">
              <Loader2 className="w-4 h-4 animate-spin text-[#008F89]" />
              Đang tải cuộc trao đổi...
            </div>
          ) : error && !thread ? (
            <div className="p-4 rounded-xl bg-rose-50 border border-rose-200 text-rose-700 text-xs text-center space-y-2">
              <p className="font-semibold">{error}</p>
              <button
                type="button"
                onClick={() => fetchThread(false)}
                className="px-3 py-1.5 rounded-lg bg-rose-600 text-white font-bold cursor-pointer"
              >
                Thử lại
              </button>
            </div>
          ) : thread && thread.messages.length === 0 ? (
            <div className="h-full flex flex-col items-center justify-center text-center px-6 space-y-2">
              <div className="w-11 h-11 rounded-2xl bg-[#E9F8F5] text-[#008F89] flex items-center justify-center">
                <MessageSquare className="w-5 h-5" />
              </div>
              <p className="text-sm font-bold text-[#14233B]">
                Chưa có tin nhắn nào cho đơn này
              </p>
              <p className="text-xs text-[#68798A] max-w-xs">
                {role === 'PARTNER'
                  ? 'Nhắn tin trực tiếp với khách hàng để xác nhận khung giờ, chỗ ngồi hoặc yêu cầu đặc biệt.'
                  : 'Cần đổi giờ đến, thêm người hay hỏi thông tin quán? Nhắn trực tiếp cho đối tác tại đây để chốt đơn nhanh hơn.'}
              </p>
            </div>
          ) : (
            <>
              {thread?.messages.map((msg: BookingMessageRecord) => {
                if (msg.senderRole === 'SYSTEM') {
                  return (
                    <div key={msg.id} className="flex justify-center my-2">
                      <div className="inline-flex items-center gap-1.5 px-3 py-1.5 rounded-full bg-[#E9F8F5] border border-[#BDE8E0] text-[11px] font-semibold text-[#073B3A] max-w-[92%] text-center">
                        <CalendarClock className="w-3.5 h-3.5 text-[#008F89] shrink-0" />
                        <span>{msg.content}</span>
                      </div>
                    </div>
                  );
                }

                const isMine = msg.senderRole === thread.viewerRole;
                return (
                  <div
                    key={msg.id}
                    className={`flex flex-col ${isMine ? 'items-end' : 'items-start'}`}
                  >
                    <span className="text-[10px] font-semibold text-[#68798A] mb-1 px-1">
                      {isMine
                        ? 'Bạn'
                        : `${msg.senderName} (${msg.senderRole === 'PARTNER' ? 'Đối tác' : 'Khách'})`}
                      {' • '}
                      {formatMessageTime(msg.createdAt)}
                    </span>
                    <div
                      className={`max-w-[82%] rounded-2xl px-3.5 py-2.5 text-xs sm:text-sm whitespace-pre-wrap break-words shadow-2xs ${
                        isMine
                          ? 'bg-[#008F89] text-white rounded-br-md'
                          : 'bg-white text-[#14233B] border border-[#E2ECEC] rounded-bl-md'
                      }`}
                    >
                      {msg.content}
                    </div>
                  </div>
                );
              })}
              <div ref={messagesEndRef} />
            </>
          )}
        </div>

        {/* Footer nhập tin nhắn */}
        <div className="px-4 py-3 border-t border-[#E2ECEC] bg-white shrink-0 space-y-2.5">
          {error && thread && (
            <p className="text-xs font-semibold text-rose-600 px-1">{error}</p>
          )}

          {thread?.canSend ? (
            <>
              {/* Mẫu nhắn nhanh */}
              <div className="flex items-center gap-1.5 overflow-x-auto pb-0.5">
                {quickReplies.map((q) => (
                  <button
                    key={q}
                    type="button"
                    onClick={() => handleQuickReply(q)}
                    className="shrink-0 px-2.5 py-1 rounded-full bg-[#F6FAFA] hover:bg-[#E9F8F5] border border-[#E2ECEC] hover:border-[#BDE8E0] text-[11px] font-semibold text-[#14233B] transition-colors cursor-pointer"
                  >
                    {q}
                  </button>
                ))}
              </div>

              <form onSubmit={handleSend} className="flex items-end gap-2">
                <textarea
                  ref={inputRef}
                  rows={1}
                  maxLength={1000}
                  value={draft}
                  onChange={(e) => setDraft(e.target.value)}
                  onKeyDown={(e) => {
                    if (e.key === 'Enter' && !e.shiftKey) {
                      e.preventDefault();
                      handleSend();
                    }
                  }}
                  placeholder={
                    role === 'PARTNER'
                      ? 'Nhập tin nhắn phản hồi cho khách hàng...'
                      : 'Nhập tin nhắn (VD: Mình muốn đổi giờ đến sang 19:30)...'
                  }
                  className="flex-1 resize-none px-3.5 py-2.5 text-sm border border-[#D4E2E2] rounded-2xl focus:outline-none focus:ring-2 focus:ring-[#008F89] text-[#14233B] max-h-28"
                />
                <button
                  type="submit"
                  disabled={!draft.trim() || sending}
                  className="h-10 px-4 rounded-2xl bg-[#008F89] hover:bg-[#073B3A] disabled:opacity-50 text-white font-bold text-xs inline-flex items-center gap-1.5 transition-colors cursor-pointer shrink-0"
                >
                  {sending ? (
                    <Loader2 className="w-4 h-4 animate-spin" />
                  ) : (
                    <Send className="w-4 h-4" />
                  )}
                  Gửi
                </button>
              </form>
            </>
          ) : (
            <p className="text-xs text-center text-[#68798A] py-1">
              Đơn đặt chỗ đã kết thúc nên không thể gửi thêm tin nhắn mới.
            </p>
          )}
        </div>
      </div>
    </div>
  );
}
