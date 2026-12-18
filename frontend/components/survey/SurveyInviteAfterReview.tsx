'use client';

import { useState } from 'react';
import { motion } from 'framer-motion';
import { MessageSquareHeart, ArrowRight, X } from 'lucide-react';

interface SurveyInviteAfterReviewProps {
  onOpenQuickSheet: () => void;
  placeName?: string;
  className?: string;
}

export default function SurveyInviteAfterReview({
  onOpenQuickSheet,
  placeName,
  className = '',
}: SurveyInviteAfterReviewProps) {
  const [dismissed, setDismissed] = useState(false);

  if (dismissed) return null;

  return (
    <motion.div
      initial={{ opacity: 0, y: 8 }}
      animate={{ opacity: 1, y: 0 }}
      exit={{ opacity: 0, height: 0 }}
      className={`mt-3 p-4 rounded-2xl bg-gradient-to-br from-teal-50 via-cyan-50 to-orange-50/50 border border-teal-200/80 flex flex-col gap-3 text-xs sm:text-sm text-slate-800 overflow-hidden ${className}`}
    >
      <div className="flex items-start justify-between gap-2.5">
        <div className="flex items-start gap-2.5 min-w-0 flex-1">
          <div className="w-8 h-8 rounded-xl bg-teal-600 text-white flex items-center justify-center shrink-0 shadow-xs mt-0.5">
            <MessageSquareHeart className="w-4 h-4" />
          </div>
          <p className="font-bold text-slate-900 text-xs sm:text-[13px] leading-snug">
            Bạn có 30 giây? Góp ý nhanh về trải nghiệm Đà Nẵng
          </p>
        </div>

        <button
          type="button"
          onClick={() => setDismissed(true)}
          title="Bỏ qua"
          aria-label="Bỏ qua lời mời khảo sát"
          className="p-1 text-slate-400 hover:text-slate-600 rounded-lg hover:bg-white/70 transition-colors shrink-0 cursor-pointer"
        >
          <X className="w-4 h-4" />
        </button>
      </div>

      <p className="text-xs text-slate-600 leading-relaxed">
        {placeName
          ? `Vừa đánh giá ${placeName}! Hãy chia sẻ thêm một chút về chuyến đi của bạn nhé.`
          : 'Ý kiến của bạn sẽ giúp du lịch Đà Nẵng nâng cao chất lượng phục vụ du khách.'}
      </p>

      <button
        type="button"
        onClick={onOpenQuickSheet}
        className="w-full px-3.5 py-2.5 rounded-xl bg-teal-600 hover:bg-teal-700 text-white font-bold text-xs flex items-center justify-center gap-1.5 shadow-sm transition-all cursor-pointer"
      >
        <span>Khảo sát nhanh (30s)</span>
        <ArrowRight className="w-3.5 h-3.5 shrink-0" />
      </button>
    </motion.div>
  );
}
