'use client';

import { useState } from 'react';
import { Lock, Copy, Check, Sparkles, Crown, Gem } from 'lucide-react';
import { motion, useReducedMotion, AnimatePresence } from 'framer-motion';

export interface Privilege {
  id: string;
  title: string;
  category: string;
  tier: 'Silver' | 'Gold' | 'Diamond';
  code: string;
  image: string;
  desc: string;
  pointsRequired?: number;
}

interface PrivilegeCardProps {
  privilege: Privilege;
  isLocked: boolean;
  missingPoints?: number;
  idx?: number;
}

const EASE_LUXURY = [0.16, 1, 0.3, 1] as const;

const TIER_BADGE_STYLES: Record<
  Privilege['tier'],
  { label: string; badgeClass: string; Icon: typeof Sparkles }
> = {
  Silver: {
    label: 'Hạng Bạc',
    badgeClass: 'border-slate-300/35 bg-slate-300/15 text-slate-200',
    Icon: Sparkles,
  },
  Gold: {
    label: 'Hạng Vàng',
    badgeClass: 'border-[#E6D9B7]/45 bg-[#E6D9B7]/15 text-[#E6D9B7]',
    Icon: Crown,
  },
  Diamond: {
    label: 'Kim Cương',
    badgeClass: 'border-[#5EEAD4]/45 bg-[#2DD4BF]/15 text-[#5EEAD4]',
    Icon: Gem,
  },
};

export function PrivilegeCard({
  privilege,
  isLocked,
  missingPoints = 0,
  idx = 0,
}: PrivilegeCardProps) {
  const shouldReduceMotion = useReducedMotion();
  const [copied, setCopied] = useState(false);

  const tierMeta = TIER_BADGE_STYLES[privilege.tier];
  const TierIcon = tierMeta.Icon;

  const handleCopy = () => {
    if (isLocked) return;
    navigator.clipboard.writeText(privilege.code);
    setCopied(true);
    setTimeout(() => setCopied(false), 2200);
  };

  return (
    <motion.div
      layout
      initial={shouldReduceMotion ? false : { opacity: 0, y: 26, scale: 0.97 }}
      whileInView={shouldReduceMotion ? undefined : { opacity: 1, y: 0, scale: 1 }}
      viewport={{ once: true, amount: 'some' }}
      transition={{ duration: 0.6, delay: Math.min(idx * 0.08, 0.32), ease: EASE_LUXURY }}
      whileHover={shouldReduceMotion ? undefined : { y: -6, transition: { duration: 0.25 } }}
      className={`group relative overflow-hidden rounded-2xl border bg-[#081D27]/90 backdrop-blur-xl flex flex-col shadow-[0_18px_48px_rgba(2,10,15,0.48)] transition-all duration-300 ${
        isLocked
          ? 'border-[#E6D9B7]/14 hover:border-[#E6D9B7]/32'
          : 'border-[#E6D9B7]/24 hover:border-[#E6D9B7]/55 hover:shadow-[0_24px_60px_rgba(2,10,15,0.65)]'
      }`}
    >
      {/* Image Header */}
      <div className="h-48 relative overflow-hidden bg-[#06151C]">
        {/* eslint-disable-next-line @next/next/no-img-element */}
        <img
          src={privilege.image}
          alt={privilege.title}
          className={`w-full h-full object-cover transition-transform duration-700 ease-out group-hover:scale-110 ${
            isLocked ? 'brightness-75 saturate-75' : 'brightness-90'
          }`}
        />
        <div className="absolute inset-0 bg-gradient-to-t from-[#081D27] via-[#081D27]/25 to-transparent" />

        {/* Category + Tier badges */}
        <div className="absolute top-3.5 left-3.5 right-3.5 flex items-center justify-between gap-2 z-10">
          <span className="px-2.5 py-1 rounded-full text-[10.5px] font-semibold uppercase tracking-[0.14em] bg-[#06151C]/75 border border-white/15 text-[#F8F8F4] backdrop-blur-md">
            {privilege.category}
          </span>
          <span
            className={`inline-flex items-center gap-1 px-2.5 py-1 rounded-full text-[10.5px] font-semibold uppercase tracking-[0.12em] border backdrop-blur-md ${tierMeta.badgeClass}`}
          >
            <TierIcon className="w-3 h-3" />
            {tierMeta.label}
          </span>
        </div>

        {/* Locked Overlay */}
        {isLocked && (
          <div className="absolute inset-0 bg-[#041016]/55 backdrop-blur-[2.5px] flex flex-col items-center justify-center text-white p-4 text-center">
            <motion.div
              animate={shouldReduceMotion ? undefined : { scale: [1, 1.07, 1] }}
              transition={{ duration: 2.8, repeat: Infinity, ease: 'easeInOut' }}
              className="w-12 h-12 rounded-full border border-[#E6D9B7]/35 bg-[#081D27]/85 flex items-center justify-center mb-2.5 shadow-[0_0_24px_rgba(230,217,183,0.18)]"
            >
              <Lock className="w-5 h-5 text-[#E6D9B7]" />
            </motion.div>
            <p className="font-semibold text-xs uppercase tracking-[0.14em] text-[#E6D9B7]">
              Mở khóa từ {tierMeta.label}
            </p>
            {missingPoints > 0 && (
              <p className="text-[11px] mt-1 text-[#BCD3D1]/80">
                Còn thiếu {missingPoints.toLocaleString('vi-VN')} điểm
              </p>
            )}
          </div>
        )}
      </div>

      {/* Body */}
      <div className="p-5 flex flex-col flex-1">
        <h4 className="font-bold text-[#F8F8F4] text-base leading-snug mb-1.5 group-hover:text-[#E6D9B7] transition-colors">
          {privilege.title}
        </h4>
        <p className="text-xs sm:text-sm text-[#BCD3D1]/75 leading-relaxed flex-1 mb-5">
          {privilege.desc}
        </p>

        {/* Voucher Code Bar */}
        <div className="mt-auto">
          {isLocked ? (
            <div className="h-11 rounded-xl bg-[#06151C]/90 border border-[#E6D9B7]/14 flex items-center justify-between px-4">
              <span className="text-[11px] uppercase tracking-[0.16em] text-[#BCD3D1]/45">
                Mã độc quyền
              </span>
              <div className="flex items-center gap-1.5">
                <span className="h-3.5 w-20 rounded bg-[#E6D9B7]/20 blur-[3px] select-none" />
                <Lock className="w-3.5 h-3.5 text-[#E6D9B7]/45" />
              </div>
            </div>
          ) : (
            <div className="flex gap-2">
              <div className="flex-1 h-11 rounded-xl bg-[#06151C]/90 border border-dashed border-[#E6D9B7]/40 flex items-center justify-center font-mono font-bold text-sm tracking-[0.18em] text-[#E6D9B7]">
                {privilege.code}
              </div>
              <motion.button
                type="button"
                whileTap={shouldReduceMotion ? undefined : { scale: 0.94 }}
                onClick={handleCopy}
                aria-label={`Sao chép mã ${privilege.code}`}
                className={`px-4 h-11 rounded-xl flex items-center justify-center gap-1.5 text-xs font-semibold transition-all cursor-pointer ${
                  copied
                    ? 'bg-[#2DD4BF]/20 text-[#5EEAD4] border border-[#2DD4BF]/45'
                    : 'bg-gradient-to-r from-[#E6D9B7] to-[#C9B580] text-[#081D27] hover:brightness-110 shadow-[0_6px_18px_rgba(230,217,183,0.2)]'
                }`}
              >
                <AnimatePresence mode="wait" initial={false}>
                  {copied ? (
                    <motion.span
                      key="copied"
                      initial={{ scale: 0.7, opacity: 0 }}
                      animate={{ scale: 1, opacity: 1 }}
                      exit={{ scale: 0.7, opacity: 0 }}
                      className="inline-flex items-center gap-1"
                    >
                      <Check className="w-4 h-4" />
                      Đã chép
                    </motion.span>
                  ) : (
                    <motion.span
                      key="copy"
                      initial={{ scale: 0.7, opacity: 0 }}
                      animate={{ scale: 1, opacity: 1 }}
                      exit={{ scale: 0.7, opacity: 0 }}
                      className="inline-flex items-center gap-1"
                    >
                      <Copy className="w-3.5 h-3.5" />
                      Lấy mã
                    </motion.span>
                  )}
                </AnimatePresence>
              </motion.button>
            </div>
          )}
        </div>
      </div>
    </motion.div>
  );
}
