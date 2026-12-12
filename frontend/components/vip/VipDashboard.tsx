'use client';

import { useState, useMemo } from 'react';
import { motion, useReducedMotion, AnimatePresence } from 'framer-motion';
import { Calendar, Check, Copy, CreditCard, Crown, Gem, Sparkles } from 'lucide-react';
import { useNavbarHero } from '@/contexts/NavbarHeroContext';
import Footer from '@/components/layout/Footer';
import { TIER_CONFIG } from '@/lib/constants/tiers';
import { EarnRules } from './EarnRules';
import { PrivilegeCard, Privilege } from './PrivilegeCard';
import type { User, Tier } from '@/types/user';

interface VipDashboardProps {
  user: User;
}

const EASE_LUXURY = [0.16, 1, 0.3, 1] as const;

const allPrivileges: Privilege[] = [
  {
    id: '1',
    title: 'Giảm 10% Khách sạn ven biển',
    category: 'Khách sạn',
    tier: 'Silver',
    code: 'DNGHOTEL10',
    image: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=700&q=80',
    desc: 'Áp dụng cho tất cả khách sạn đối tác dọc bờ biển Mỹ Khê.',
  },
  {
    id: '2',
    title: 'Giảm 15% Resort Cao cấp',
    category: 'Khách sạn',
    tier: 'Gold',
    code: 'DNGRESORT15',
    image: 'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?w=700&q=80',
    desc: 'Kỳ nghỉ đẳng cấp tại hệ thống resort 5 sao đối tác Đà Nẵng.',
  },
  {
    id: '3',
    title: 'Tặng 1 món khai vị đặc sản',
    category: 'Ẩm thực',
    tier: 'Silver',
    code: 'DNGFOODS',
    image: 'https://images.unsplash.com/photo-1550966871-3ed3cdb5ed0c?w=700&q=80',
    desc: 'Áp dụng tại chuỗi nhà hàng hải sản cao cấp trong hệ thống.',
  },
  {
    id: '4',
    title: 'Giảm 20% Hóa đơn Ẩm thực',
    category: 'Ẩm thực',
    tier: 'Diamond',
    code: 'DNGFOOD20',
    image: 'https://images.unsplash.com/photo-1544148103-0773bf10d330?w=700&q=80',
    desc: 'Thưởng thức tinh hoa ẩm thực đỉnh cao với đặc quyền Kim Cương.',
  },
  {
    id: '5',
    title: 'Vé cáp treo Bà Nà miễn phí (1 chiều)',
    category: 'Vé tham quan',
    tier: 'Diamond',
    code: 'DNGBANA',
    image: 'https://images.unsplash.com/photo-1627885067615-5d9c228d4474?w=700&q=80',
    desc: 'Ưu đãi đặc biệt dành riêng cho thành viên Kim Cương DanangGo.',
  },
  {
    id: '6',
    title: 'Giảm 5% Vé Sun World',
    category: 'Vé tham quan',
    tier: 'Silver',
    code: 'DNGSUN5',
    image: 'https://images.unsplash.com/photo-1574958269340-fa927503f3dd?w=700&q=80',
    desc: 'Khám phá tổ hợp giải trí Sun World với chi phí tiết kiệm hơn.',
  },
];

const TIER_LEVELS: Record<Tier, number> = {
  None: 0,
  Silver: 1,
  Gold: 2,
  Diamond: 3,
};

const CATEGORIES = ['Tất cả', 'Khách sạn', 'Ẩm thực', 'Vé tham quan'];

export function VipDashboard({ user }: VipDashboardProps) {
  useNavbarHero();

  const shouldReduceMotion = useReducedMotion();
  const [activeCategory, setActiveCategory] = useState('Tất cả');
  const [copiedCard, setCopiedCard] = useState(false);

  const membership = user.membership;
  const currentTierInfo = TIER_CONFIG[membership.tier];
  const userTierLevel = TIER_LEVELS[membership.tier];

  const points = membership.points || 0;
  const nextTierPoints = membership.nextTierPoints || 1000;
  const progressPercent = Math.min(100, Math.max(0, (points / nextTierPoints) * 100));

  const cardCode = `DNG-VIP-${user.id.substring(0, 6).toUpperCase()}`;

  const filteredPrivileges = useMemo(() => {
    if (activeCategory === 'Tất cả') return allPrivileges;
    return allPrivileges.filter((p) => p.category === activeCategory);
  }, [activeCategory]);

  const unlockedCount = useMemo(
    () => allPrivileges.filter((p) => TIER_LEVELS[p.tier] <= userTierLevel).length,
    [userTierLevel]
  );

  const joinDate = membership.joinedAt
    ? new Date(membership.joinedAt).toLocaleDateString('vi-VN')
    : new Date().toLocaleDateString('vi-VN');

  const TierIcon =
    membership.tier === 'Diamond'
      ? Gem
      : membership.tier === 'Gold'
        ? Crown
        : Sparkles;

  const handleCopyCard = () => {
    navigator.clipboard.writeText(cardCode);
    setCopiedCard(true);
    setTimeout(() => setCopiedCard(false), 2000);
  };

  return (
    <div className="min-h-screen bg-[#06151C] text-[#F8F8F4] relative overflow-x-clip">
      {/* Ambient top glow */}
      <div
        aria-hidden="true"
        className="pointer-events-none absolute inset-x-0 top-0 h-[440px] bg-[radial-gradient(ellipse_at_top_center,rgba(230,217,183,0.14),transparent_65%),radial-gradient(ellipse_at_top_right,rgba(45,212,191,0.12),transparent_55%)]"
      />

      <div className="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pt-28 pb-20">
        {/* ==================== METALLIC VIP PASS HEADER ==================== */}
        <motion.div
          initial={shouldReduceMotion ? false : { opacity: 0, y: 24 }}
          animate={shouldReduceMotion ? false : { opacity: 1, y: 0 }}
          transition={{ duration: 0.8, ease: EASE_LUXURY }}
          className="relative rounded-[30px] overflow-hidden border border-[#E6D9B7]/32 bg-[linear-gradient(135deg,#0B2430_0%,#071821_50%,#122C38_100%)] shadow-[0_32px_90px_rgba(0,0,0,0.6),inset_0_1px_0_rgba(230,217,183,0.22)] p-7 sm:p-10 lg:p-12 mb-12"
        >
          {/* Leica corner hairlines */}
          <span className="pointer-events-none absolute top-4 left-4 h-4 w-4 rounded-tl-[4px] border-t border-l border-[#E6D9B7]/45" />
          <span className="pointer-events-none absolute top-4 right-4 h-4 w-4 rounded-tr-[4px] border-t border-r border-[#E6D9B7]/45" />
          <span className="pointer-events-none absolute bottom-4 left-4 h-4 w-4 rounded-bl-[4px] border-b border-l border-[#E6D9B7]/45" />
          <span className="pointer-events-none absolute bottom-4 right-4 h-4 w-4 rounded-br-[4px] border-b border-r border-[#E6D9B7]/45" />

          <div className="relative z-10 flex flex-col lg:flex-row items-center lg:items-center gap-8 lg:gap-10">
            {/* Avatar with glowing champagne ring */}
            <div className="relative shrink-0">
              <div className="w-24 h-24 sm:w-28 sm:h-28 rounded-full p-1 bg-gradient-to-br from-[#E6D9B7] via-[#E87B39] to-[#2DD4BF] shadow-[0_0_32px_rgba(230,217,183,0.28)]">
                <div className="w-full h-full rounded-full bg-[#06151C] flex items-center justify-center overflow-hidden">
                  {user.avatarUrl ? (
                    // eslint-disable-next-line @next/next/no-img-element
                    <img
                      src={user.avatarUrl}
                      alt={user.name}
                      className="w-full h-full rounded-full object-cover"
                    />
                  ) : (
                    <span className="cinematic-condensed text-4xl font-bold text-[#E6D9B7]">
                      {user.name.charAt(0).toUpperCase()}
                    </span>
                  )}
                </div>
              </div>
              <div className="absolute -bottom-1 -right-1 w-9 h-9 rounded-full bg-[#06151C] border border-[#E6D9B7]/50 flex items-center justify-center shadow-lg">
                <TierIcon className="w-4 h-4 text-[#E6D9B7]" />
              </div>
            </div>

            {/* Member Info + Progress */}
            <div className="flex-1 text-center lg:text-left w-full">
              <div className="inline-flex items-center gap-2 px-3.5 py-1 rounded-full border border-[#E6D9B7]/35 bg-[#E6D9B7]/12 text-[11px] font-semibold uppercase tracking-[0.2em] text-[#E6D9B7] mb-3">
                <TierIcon className="w-3.5 h-3.5 text-[#E87B39]" />
                {currentTierInfo.label}
              </div>

              <h1 className="cinematic-condensed uppercase text-3xl sm:text-4xl lg:text-5xl font-bold text-[#F8F8F4] tracking-wide leading-[1.15]">
                {user.name}
              </h1>

              <div className="mt-3 flex flex-wrap items-center justify-center lg:justify-start gap-x-6 gap-y-2 text-xs sm:text-sm text-[#BCD3D1]/80">
                <button
                  type="button"
                  onClick={handleCopyCard}
                  className="inline-flex items-center gap-2 hover:text-[#E6D9B7] transition-colors cursor-pointer"
                >
                  <CreditCard className="w-4 h-4 text-[#E6D9B7]" />
                  <span className="font-mono tracking-wider">{cardCode}</span>
                  {copiedCard ? (
                    <Check className="w-3.5 h-3.5 text-[#5EEAD4]" />
                  ) : (
                    <Copy className="w-3.5 h-3.5 opacity-60" />
                  )}
                </button>
                <span className="inline-flex items-center gap-2">
                  <Calendar className="w-4 h-4 text-[#2DD4BF]" />
                  Tham gia từ {joinDate}
                </span>
              </div>

              {/* Progress Bar */}
              <div className="mt-6 max-w-xl mx-auto lg:mx-0">
                <div className="flex justify-between text-xs sm:text-sm font-medium mb-2">
                  <span className="text-[#E6D9B7] font-semibold">
                    {points.toLocaleString('vi-VN')} điểm
                  </span>
                  <span className="text-[#BCD3D1]/70">
                    Mục tiêu: {nextTierPoints.toLocaleString('vi-VN')} điểm
                  </span>
                </div>
                <div className="h-2.5 w-full bg-[#041016] rounded-full overflow-hidden border border-white/10">
                  <motion.div
                    initial={{ width: 0 }}
                    animate={{ width: `${Math.max(progressPercent, 3)}%` }}
                    transition={{ duration: 1.1, ease: EASE_LUXURY }}
                    className="h-full bg-gradient-to-r from-[#2DD4BF] via-[#E6D9B7] to-[#E87B39] rounded-full shadow-[0_0_16px_rgba(230,217,183,0.45)]"
                  />
                </div>
                {points < nextTierPoints && (
                  <p className="text-xs mt-2 text-[#BCD3D1]/75">
                    Cần thêm{' '}
                    <span className="font-semibold text-[#E6D9B7]">
                      {(nextTierPoints - points).toLocaleString('vi-VN')} điểm
                    </span>{' '}
                    để thăng hạng tiếp theo
                  </p>
                )}
              </div>
            </div>

            {/* Right Quick Stat Pill */}
            <div className="shrink-0 grid grid-cols-2 lg:grid-cols-1 gap-3 w-full lg:w-48">
              <div className="rounded-2xl border border-[#E6D9B7]/20 bg-[#06151C]/75 p-4 text-center">
                <p className="text-[10px] uppercase tracking-[0.2em] text-[#BCD3D1]/65">
                  Hạng hiện tại
                </p>
                <p className="cinematic-condensed text-2xl font-bold text-[#E6D9B7] mt-1">
                  Hạng {currentTierInfo.name}
                </p>
              </div>
              <div className="rounded-2xl border border-[#2DD4BF]/25 bg-[#06151C]/75 p-4 text-center">
                <p className="text-[10px] uppercase tracking-[0.2em] text-[#BCD3D1]/65">
                  Ưu đãi đã mở
                </p>
                <p className="cinematic-condensed text-2xl font-bold text-[#5EEAD4] mt-1">
                  {unlockedCount} / {allPrivileges.length}
                </p>
              </div>
            </div>
          </div>
        </motion.div>

        {/* ==================== FILTER PILLS ==================== */}
        <div className="flex flex-col sm:flex-row sm:items-center justify-between gap-4 mb-8">
          <div>
            <h2 className="cinematic-condensed uppercase text-2xl sm:text-3xl font-bold text-[#F8F8F4] tracking-wide">
              Kho ưu đãi <span className="home-serif italic font-normal normal-case text-[#E6D9B7]">dành cho bạn</span>
            </h2>
          </div>

          <div className="flex items-center gap-2 overflow-x-auto pb-1 scrollbar-hide">
            {CATEGORIES.map((category) => {
              const isActive = activeCategory === category;
              return (
                <button
                  key={category}
                  type="button"
                  onClick={() => setActiveCategory(category)}
                  className={`relative px-5 py-2.5 rounded-full text-xs sm:text-sm font-semibold transition-colors whitespace-nowrap cursor-pointer ${
                    isActive
                      ? 'text-[#06151C]'
                      : 'text-[#BCD3D1] hover:text-[#F8F8F4] bg-white/5 border border-white/10'
                  }`}
                >
                  {isActive && (
                    <motion.div
                      layoutId="vipActiveCategoryIndicator"
                      className="absolute inset-0 bg-gradient-to-r from-[#E6D9B7] to-[#C9B580] rounded-full shadow-[0_6px_20px_rgba(230,217,183,0.28)]"
                      initial={false}
                      transition={
                        shouldReduceMotion
                          ? { duration: 0 }
                          : { type: 'spring', bounce: 0.22, duration: 0.55 }
                      }
                    />
                  )}
                  <span className="relative z-10">{category}</span>
                </button>
              );
            })}
          </div>
        </div>

        {/* ==================== PRIVILEGE GRID ==================== */}
        <motion.div layout className="grid grid-cols-1 md:grid-cols-2 lg:grid-cols-3 gap-6 lg:gap-7 mb-16">
          <AnimatePresence mode="popLayout">
            {filteredPrivileges.map((privilege, idx) => {
              const reqLevel = TIER_LEVELS[privilege.tier];
              const isLocked = reqLevel > userTierLevel;
              const targetMinPoints = TIER_CONFIG[privilege.tier].minPoints;
              const missingPoints = Math.max(0, targetMinPoints - points);

              return (
                <PrivilegeCard
                  key={privilege.id}
                  privilege={privilege}
                  isLocked={isLocked}
                  missingPoints={isLocked ? missingPoints : 0}
                  idx={idx}
                />
              );
            })}
          </AnimatePresence>
        </motion.div>

        {/* ==================== EARN RULES ==================== */}
        <EarnRules />
      </div>

      <Footer />
    </div>
  );
}
