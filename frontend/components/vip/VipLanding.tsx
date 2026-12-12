'use client';

import { useState, useEffect, useRef } from 'react';
import {
  motion,
  useReducedMotion,
  useMotionValue,
  useSpring,
  useTransform,
  AnimatePresence,
} from 'framer-motion';
import Link from 'next/link';
import { useSearchParams, useRouter } from 'next/navigation';
import {
  ArrowRight,
  Check,
  ChevronDown,
  Crown,
  Gem,
  Loader2,
  ShieldCheck,
  Sparkles,
  X,
} from 'lucide-react';
import { useNavbarHero } from '@/contexts/NavbarHeroContext';
import Footer from '@/components/layout/Footer';
import { TIER_CONFIG } from '@/lib/constants/tiers';
import { EarnRules } from './EarnRules';
import { PrivilegeCard } from './PrivilegeCard';
import type { User } from '@/types/user';
import { registerVip } from '@/lib/api/auth';

interface VipLandingProps {
  user: User | null;
  updateUser: (data: Partial<User>) => void;
}

const EASE_LUXURY = [0.16, 1, 0.3, 1] as const;

const mockPrivileges = [
  {
    id: '1',
    title: 'Giảm 10% Khách sạn ven biển',
    category: 'Khách sạn',
    tier: 'Silver' as const,
    code: 'DNGHOTEL10',
    image: 'https://images.unsplash.com/photo-1566073771259-6a8506099945?w=700&q=80',
    desc: 'Áp dụng cho hệ thống khách sạn nghỉ dưỡng dọc bờ biển Mỹ Khê.',
  },
  {
    id: '2',
    title: 'Tặng 1 món khai vị đặc sản',
    category: 'Ẩm thực',
    tier: 'Gold' as const,
    code: 'DNGFOOD',
    image: 'https://images.unsplash.com/photo-1550966871-3ed3cdb5ed0c?w=700&q=80',
    desc: 'Thưởng thức tinh hoa ẩm thực tại các nhà hàng hải sản đối tác cao cấp.',
  },
  {
    id: '3',
    title: 'Vé cáp treo Bà Nà miễn phí (1 chiều)',
    category: 'Vé tham quan',
    tier: 'Diamond' as const,
    code: 'DNGBANA',
    image: 'https://images.unsplash.com/photo-1627885067615-5d9c228d4474?w=700&q=80',
    desc: 'Đặc quyền đỉnh cao dành riêng cho thành viên Kim Cương DanangGo.',
  },
];

const TIER_VISUALS = {
  Silver: {
    Icon: Sparkles,
    multiplier: 'x1.0 điểm',
    cardBorder: 'border-slate-300/22 hover:border-slate-200/50',
    headerBg: 'from-slate-400/20 via-slate-500/12 to-transparent',
    iconClass: 'text-slate-200 bg-slate-300/15 border-slate-300/30',
    checkClass: 'text-slate-200 bg-slate-300/15',
    badgeText: 'Khởi đầu hành trình',
    glow: 'rgba(203,213,225,0.14)',
  },
  Gold: {
    Icon: Crown,
    multiplier: 'x1.5 điểm',
    cardBorder: 'border-[#E6D9B7]/50 hover:border-[#E6D9B7]/80',
    headerBg: 'from-[#E6D9B7]/26 via-[#E87B39]/14 to-transparent',
    iconClass: 'text-[#E6D9B7] bg-[#E6D9B7]/18 border-[#E6D9B7]/40',
    checkClass: 'text-[#E6D9B7] bg-[#E6D9B7]/18',
    badgeText: 'Phổ biến nhất',
    glow: 'rgba(230,217,183,0.22)',
  },
  Diamond: {
    Icon: Gem,
    multiplier: 'x2.0 điểm',
    cardBorder: 'border-[#2DD4BF]/35 hover:border-[#5EEAD4]/70',
    headerBg: 'from-[#2DD4BF]/22 via-sky-400/14 to-transparent',
    iconClass: 'text-[#5EEAD4] bg-[#2DD4BF]/18 border-[#5EEAD4]/35',
    checkClass: 'text-[#5EEAD4] bg-[#2DD4BF]/18',
    badgeText: 'Đỉnh cao thượng lưu',
    glow: 'rgba(45,212,191,0.2)',
  },
} as const;

/**
 * Interactive 3D Metallic VIP Membership Card Preview
 */
function InteractiveVipCard({ userName }: { userName?: string }) {
  const shouldReduceMotion = useReducedMotion();
  const cardRef = useRef<HTMLDivElement | null>(null);

  const mouseX = useMotionValue(0.5);
  const mouseY = useMotionValue(0.5);

  const smoothX = useSpring(mouseX, { stiffness: 180, damping: 22 });
  const smoothY = useSpring(mouseY, { stiffness: 180, damping: 22 });

  const rotateX = useTransform(smoothY, [0, 1], [10, -10]);
  const rotateY = useTransform(smoothX, [0, 1], [-12, 12]);
  const sheenX = useTransform(smoothX, [0, 1], ['-35%', '125%']);

  const handleMouseMove = (e: React.MouseEvent<HTMLDivElement>) => {
    if (shouldReduceMotion || !cardRef.current) return;
    const rect = cardRef.current.getBoundingClientRect();
    mouseX.set((e.clientX - rect.left) / rect.width);
    mouseY.set((e.clientY - rect.top) / rect.height);
  };

  const handleMouseLeave = () => {
    mouseX.set(0.5);
    mouseY.set(0.5);
  };

  return (
    <div style={{ perspective: 1100 }} className="relative w-full max-w-[430px] mx-auto">
      {/* Ambient aura behind card */}
      <motion.div
        aria-hidden="true"
        animate={shouldReduceMotion ? undefined : { opacity: [0.45, 0.75, 0.45], scale: [0.96, 1.04, 0.96] }}
        transition={{ duration: 6, repeat: Infinity, ease: 'easeInOut' }}
        className="pointer-events-none absolute -inset-6 rounded-[36px] bg-[radial-gradient(circle_at_30%_25%,rgba(230,217,183,0.28),rgba(232,123,57,0.12)_45%,rgba(45,212,191,0.14)_75%,transparent_100%)] blur-2xl"
      />

      <motion.div
        ref={cardRef}
        onMouseMove={handleMouseMove}
        onMouseLeave={handleMouseLeave}
        style={shouldReduceMotion ? undefined : { rotateX, rotateY, transformStyle: 'preserve-3d' }}
        initial={shouldReduceMotion ? false : { opacity: 0, y: 30, scale: 0.94 }}
        animate={shouldReduceMotion ? false : { opacity: 1, y: 0, scale: 1 }}
        transition={{ duration: 0.95, delay: 0.25, ease: EASE_LUXURY }}
        className="relative aspect-[1.6/1] w-full rounded-[26px] border border-[#E6D9B7]/40 bg-[linear-gradient(135deg,#0B2430_0%,#06151C_48%,#132B36_100%)] p-6 sm:p-7 shadow-[0_32px_80px_rgba(0,0,0,0.65),inset_0_1px_0_rgba(230,217,183,0.3)] overflow-hidden select-none"
      >
        {/* Subtle topographic lines */}
        <div
          aria-hidden="true"
          className="pointer-events-none absolute inset-0 opacity-20"
          style={{
            backgroundImage:
              'radial-gradient(circle at 82% 20%, rgba(230,217,183,0.45) 0%, transparent 45%), radial-gradient(circle at 18% 85%, rgba(45,212,191,0.35) 0%, transparent 45%)',
          }}
        />

        {/* Dynamic metallic light sweep */}
        {!shouldReduceMotion && (
          <motion.div
            aria-hidden="true"
            style={{ left: sheenX }}
            className="pointer-events-none absolute -top-20 -bottom-20 w-28 rotate-[22deg] bg-gradient-to-r from-transparent via-[#FFFDF5]/20 to-transparent blur-md"
          />
        )}

        {/* Leica corner hairlines */}
        <span className="pointer-events-none absolute top-3.5 left-3.5 h-3 w-3 rounded-tl-[3px] border-t border-l border-[#E6D9B7]/50" />
        <span className="pointer-events-none absolute top-3.5 right-3.5 h-3 w-3 rounded-tr-[3px] border-t border-r border-[#E6D9B7]/50" />
        <span className="pointer-events-none absolute bottom-3.5 left-3.5 h-3 w-3 rounded-bl-[3px] border-b border-l border-[#E6D9B7]/50" />
        <span className="pointer-events-none absolute bottom-3.5 right-3.5 h-3 w-3 rounded-br-[3px] border-b border-r border-[#E6D9B7]/50" />

        <div className="relative z-10 h-full flex flex-col justify-between">
          {/* Card top row */}
          <div className="flex items-start justify-between">
            <div>
              <span className="inline-flex items-center gap-1.5 text-[10px] font-semibold uppercase tracking-[0.26em] text-[#E6D9B7]/85">
                <Crown className="w-3.5 h-3.5 text-[#E87B39]" />
                DanangGo Sanctuary
              </span>
              <p className="mt-1 font-mono text-[11px] tracking-[0.2em] text-[#BCD3D1]/60">
                PRIVATE MEMBERSHIP PASS
              </p>
            </div>
            {/* Metallic EMV-style chip */}
            <div className="w-10 h-7 rounded-md border border-[#E6D9B7]/45 bg-gradient-to-br from-[#E6D9B7]/40 via-[#C9B580]/20 to-[#E6D9B7]/10 grid grid-cols-3 gap-[1px] p-1">
              <span className="rounded-[1px] border border-[#E6D9B7]/35" />
              <span className="rounded-[1px] border border-[#E6D9B7]/35" />
              <span className="rounded-[1px] border border-[#E6D9B7]/35" />
            </div>
          </div>

          {/* Card middle tier */}
          <div>
            <p className="home-serif italic text-2xl sm:text-[28px] text-[#E6D9B7] leading-none">
              Gold Explorer
            </p>
            <p className="mt-2 font-mono text-xs sm:text-sm tracking-[0.26em] text-[#F8F8F4]/85">
              DNG · VIP · 2026 · 8888
            </p>
          </div>

          {/* Card bottom row */}
          <div className="flex items-end justify-between border-t border-[#E6D9B7]/18 pt-3">
            <div>
              <p className="text-[9px] uppercase tracking-[0.22em] text-[#BCD3D1]/55">
                Thành viên
              </p>
              <p className="text-xs sm:text-sm font-semibold uppercase tracking-[0.12em] text-[#F8F8F4] mt-0.5 truncate max-w-[180px]">
                {userName || 'DANANG EXPLORER'}
              </p>
            </div>
            <div className="text-right">
              <p className="text-[9px] uppercase tracking-[0.22em] text-[#BCD3D1]/55">
                Đặc quyền
              </p>
              <p className="text-xs font-semibold text-[#5EEAD4] mt-0.5">
                Ưu đãi đến 25%
              </p>
            </div>
          </div>
        </div>
      </motion.div>
    </div>
  );
}

export function VipLanding({ user, updateUser }: VipLandingProps) {
  useNavbarHero();

  const shouldReduceMotion = useReducedMotion();
  const searchParams = useSearchParams();
  const router = useRouter();

  const [showModal, setShowModal] = useState(false);
  const [agreed, setAgreed] = useState(false);
  const [activating, setActivating] = useState(false);
  const [errorMsg, setErrorMsg] = useState<string | null>(null);

  useEffect(() => {
    if (searchParams.get('action') === 'register-vip') {
      if (!user) {
        router.push('/dang-nhap?intent=vip');
      } else {
        setShowModal(true);
      }
    }
  }, [searchParams, user, router]);

  const handleRegister = async () => {
    if (!agreed) return;
    setActivating(true);
    setErrorMsg(null);
    try {
      const res = await registerVip();
      if (res.success && res.user) {
        try {
          // @ts-ignore
          const confetti = (await import('canvas-confetti')).default;
          confetti({
            particleCount: 110,
            spread: 75,
            origin: { y: 0.6 },
            colors: ['#E6D9B7', '#E87B39', '#2DD4BF', '#FFFDF5'],
          });
        } catch {
          // ignore confetti fallback
        }
        setShowModal(false);
        updateUser(res.user);
      } else {
        setErrorMsg(res.error || 'Không thể kích hoạt thành viên VIP lúc này.');
      }
    } catch {
      setErrorMsg('Đã xảy ra lỗi kết nối. Vui lòng thử lại.');
    } finally {
      setActivating(false);
    }
  };

  return (
    <div className="min-h-screen bg-[#06151C] text-[#F8F8F4] relative overflow-x-clip">
      {/* ==================== 1. CINEMATIC NOCTURNAL HERO ==================== */}
      <section className="relative min-h-[88vh] flex items-center pt-28 pb-20 overflow-hidden">
        {/* Background photo with subtle Ken Burns animation */}
        <motion.div
          aria-hidden="true"
          initial={shouldReduceMotion ? false : { scale: 1.08 }}
          animate={shouldReduceMotion ? false : { scale: 1.0 }}
          transition={{ duration: 14, ease: 'easeOut' }}
          className="absolute inset-0 bg-cover bg-center bg-no-repeat"
          style={{
            backgroundImage:
              'url(https://images.unsplash.com/photo-1559592413-7cec4d0cae2b?w=1800&q=85)',
          }}
        />
        {/* Deep Ocean Nocturnal Gradients */}
        <div
          aria-hidden="true"
          className="absolute inset-0 bg-[linear-gradient(180deg,rgba(4,16,22,0.82)_0%,rgba(6,21,28,0.74)_48%,rgba(6,21,28,0.98)_100%)]"
        />
        <div
          aria-hidden="true"
          className="absolute inset-0 bg-[radial-gradient(ellipse_at_top_right,rgba(230,217,183,0.16),transparent_55%),radial-gradient(ellipse_at_bottom_left,rgba(45,212,191,0.14),transparent_55%)]"
        />

        {/* Floating Ambient Orbs */}
        {!shouldReduceMotion && (
          <>
            <motion.div
              aria-hidden="true"
              animate={{ y: [0, -18, 0], x: [0, 12, 0] }}
              transition={{ duration: 9, repeat: Infinity, ease: 'easeInOut' }}
              className="pointer-events-none absolute top-28 right-[14%] w-72 h-72 rounded-full bg-[#E6D9B7]/10 blur-3xl"
            />
            <motion.div
              aria-hidden="true"
              animate={{ y: [0, 20, 0], x: [0, -14, 0] }}
              transition={{ duration: 11, repeat: Infinity, ease: 'easeInOut' }}
              className="pointer-events-none absolute bottom-20 left-[8%] w-80 h-80 rounded-full bg-[#2DD4BF]/10 blur-3xl"
            />
          </>
        )}

        <div className="relative z-10 max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 w-full">
          <div className="grid grid-cols-1 lg:grid-cols-12 gap-12 lg:gap-10 items-center">
            {/* Left Copy */}
            <div className="lg:col-span-7 text-center lg:text-left">
              <motion.div
                initial={shouldReduceMotion ? false : { opacity: 0, y: 14 }}
                animate={shouldReduceMotion ? false : { opacity: 1, y: 0 }}
                transition={{ duration: 0.7, ease: EASE_LUXURY }}
                className="inline-flex flex-wrap items-center justify-center lg:justify-start gap-3 mb-5"
              >
                <span className="w-7 h-[1px] bg-[#E87B39]" aria-hidden="true" />
                <span className="text-[11px] font-semibold uppercase tracking-[0.22em] text-[#E6D9B7]">
                  DanangGo Private Club
                </span>
                <span className="hidden sm:inline-block text-[10px] font-mono tracking-[0.16em] text-[#BCD3D1]/70 pl-2.5 border-l border-white/20">
                  16°03&apos;16&quot;N · 108°12&apos;08&quot;E
                </span>
              </motion.div>

              <motion.h1
                initial={shouldReduceMotion ? false : { opacity: 0, y: 24 }}
                animate={shouldReduceMotion ? false : { opacity: 1, y: 0 }}
                transition={{ duration: 0.85, delay: 0.08, ease: EASE_LUXURY }}
                className="w-full"
              >
                <span className="block cinematic-condensed font-bold uppercase text-[#F8F8F4] text-[clamp(2.6rem,5.4vw,4.9rem)] leading-[1.2] pt-[0.2em] tracking-[-0.015em] text-shimmer-dark is-shimmering">
                  ĐẶC QUYỀN THÀNH VIÊN
                </span>
                <span className="block home-serif italic font-normal text-[#E6D9B7] text-[clamp(1.65rem,3vw,2.75rem)] leading-[1.3] mt-1">
                  Trải nghiệm Đà Nẵng chuẩn thượng lưu
                </span>
              </motion.h1>

              <motion.p
                initial={shouldReduceMotion ? false : { opacity: 0, y: 18 }}
                animate={shouldReduceMotion ? false : { opacity: 1, y: 0 }}
                transition={{ duration: 0.8, delay: 0.18, ease: EASE_LUXURY }}
                className="mt-5 text-sm sm:text-base text-[#BCD3D1]/88 leading-[1.7] max-w-xl mx-auto lg:mx-0 lg:border-l lg:border-[#E87B39]/75 lg:pl-4"
              >
                Mở khóa ưu đãi lên đến 25% tại hệ thống khách sạn ven biển, nhà hàng hải sản tinh hoa và điểm tham quan hàng đầu Đà Nẵng — hoàn toàn miễn phí kích hoạt.
              </motion.p>

              {/* CTA Buttons */}
              <motion.div
                initial={shouldReduceMotion ? false : { opacity: 0, y: 18 }}
                animate={shouldReduceMotion ? false : { opacity: 1, y: 0 }}
                transition={{ duration: 0.8, delay: 0.28, ease: EASE_LUXURY }}
                className="mt-8 flex flex-col sm:flex-row items-center justify-center lg:justify-start gap-4"
              >
                {user ? (
                  <motion.button
                    type="button"
                    whileHover={shouldReduceMotion ? undefined : { scale: 1.03 }}
                    whileTap={shouldReduceMotion ? undefined : { scale: 0.97 }}
                    onClick={() => setShowModal(true)}
                    className="group relative overflow-hidden px-8 py-4 rounded-full bg-gradient-to-r from-[#E6D9B7] via-[#F2E7CA] to-[#C9B580] text-[#06151C] font-bold text-sm sm:text-base uppercase tracking-[0.12em] shadow-[0_14px_38px_rgba(230,217,183,0.28)] transition-all hover:shadow-[0_18px_46px_rgba(230,217,183,0.42)] flex items-center justify-center gap-2.5 cursor-pointer"
                  >
                    <Crown className="w-4 h-4" />
                    Đăng ký thành viên VIP
                    <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-1" />
                  </motion.button>
                ) : (
                  <Link
                    href="/dang-nhap?intent=vip"
                    className="group relative overflow-hidden px-8 py-4 rounded-full bg-gradient-to-r from-[#E6D9B7] via-[#F2E7CA] to-[#C9B580] text-[#06151C] font-bold text-sm sm:text-base uppercase tracking-[0.12em] shadow-[0_14px_38px_rgba(230,217,183,0.28)] transition-all hover:shadow-[0_18px_46px_rgba(230,217,183,0.42)] inline-flex items-center justify-center gap-2.5"
                  >
                    <Crown className="w-4 h-4" />
                    Đăng ký thành viên VIP
                    <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-1" />
                  </Link>
                )}

                <a
                  href="#vip-tiers"
                  className="px-6 py-4 rounded-full border border-[#E6D9B7]/30 bg-white/5 hover:bg-white/10 text-[#F8F8F4] text-sm font-medium backdrop-blur-md transition-colors inline-flex items-center gap-2"
                >
                  Khám phá quyền lợi
                  <ChevronDown className="w-4 h-4 text-[#E6D9B7]" />
                </a>
              </motion.div>

              {/* Micro trust bar */}
              <motion.div
                initial={shouldReduceMotion ? false : { opacity: 0 }}
                animate={shouldReduceMotion ? false : { opacity: 1 }}
                transition={{ duration: 0.9, delay: 0.42 }}
                className="mt-8 flex flex-wrap items-center justify-center lg:justify-start gap-x-6 gap-y-2 text-xs text-[#BCD3D1]/75"
              >
                <span className="inline-flex items-center gap-1.5">
                  <ShieldCheck className="w-4 h-4 text-[#2DD4BF]" />
                  Miễn phí đăng ký 100%
                </span>
                <span className="inline-flex items-center gap-1.5">
                  <Sparkles className="w-4 h-4 text-[#E6D9B7]" />
                  Kích hoạt hạng Bạc tức thì
                </span>
                <span className="inline-flex items-center gap-1.5">
                  <Gem className="w-4 h-4 text-[#5EEAD4]" />
                  Nhân đôi điểm ở hạng Kim Cương
                </span>
              </motion.div>
            </div>

            {/* Right Interactive 3D Metallic Pass */}
            <div className="lg:col-span-5">
              <InteractiveVipCard userName={user?.name} />
            </div>
          </div>
        </div>
      </section>

      {/* ==================== 2. TIER COMPARISON ==================== */}
      <div className="relative max-w-7xl mx-auto px-4 sm:px-6 lg:px-8 pb-24">
        <section id="vip-tiers" className="pt-8 pb-16 scroll-mt-24">
          <motion.div
            initial={shouldReduceMotion ? false : { opacity: 0, y: 24 }}
            whileInView={shouldReduceMotion ? undefined : { opacity: 1, y: 0 }}
            viewport={{ once: true, amount: 'some' }}
            transition={{ duration: 0.7, ease: EASE_LUXURY }}
            className="text-center mb-14"
          >
            <div className="inline-flex items-center gap-2.5 mb-3">
              <span className="w-6 h-[1px] bg-[#E87B39]" aria-hidden="true" />
              <span className="text-[11px] font-semibold uppercase tracking-[0.22em] text-[#E6D9B7]">
                Ba cấp độ đặc quyền
              </span>
              <span className="w-6 h-[1px] bg-[#E87B39]" aria-hidden="true" />
            </div>
            <h2 className="cinematic-condensed uppercase font-bold text-[#F8F8F4] text-[clamp(2.1rem,4.5vw,3.6rem)] leading-[1.18] tracking-[-0.015em]">
              Các Hạng <span className="home-serif italic font-normal normal-case text-[#E6D9B7]">Thành Viên</span>
            </h2>
            <p className="mt-3 text-sm sm:text-base text-[#BCD3D1]/80 max-w-xl mx-auto">
              Bắt đầu ngay từ Hạng Bạc miễn phí và tự động thăng hạng khi bạn khám phá Đà Nẵng cùng DanangGo.
            </p>
          </motion.div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-7 lg:gap-8 items-stretch">
            {(['Silver', 'Gold', 'Diamond'] as const).map((tierKey, idx) => {
              const tierInfo = TIER_CONFIG[tierKey];
              const visual = TIER_VISUALS[tierKey];
              const TierIcon = visual.Icon;
              const isGold = tierKey === 'Gold';

              return (
                <motion.div
                  key={tierKey}
                  initial={shouldReduceMotion ? false : { opacity: 0, y: 36 }}
                  whileInView={shouldReduceMotion ? undefined : { opacity: 1, y: 0 }}
                  viewport={{ once: true, amount: 'some' }}
                  transition={{ duration: 0.7, delay: idx * 0.14, ease: EASE_LUXURY }}
                  whileHover={shouldReduceMotion ? undefined : { y: isGold ? -12 : -8, transition: { duration: 0.25 } }}
                  className={`group relative rounded-[26px] border bg-[#081D27]/90 backdrop-blur-2xl overflow-hidden flex flex-col transition-all duration-300 shadow-[0_24px_64px_rgba(2,10,15,0.55)] ${
                    visual.cardBorder
                  } ${isGold ? 'md:-translate-y-4 shadow-[0_30px_80px_rgba(230,217,183,0.14)]' : ''}`}
                >
                  {/* Top ambient glow */}
                  <div
                    aria-hidden="true"
                    className="pointer-events-none absolute inset-x-0 top-0 h-44 opacity-80 transition-opacity duration-300 group-hover:opacity-100"
                    style={{
                      background: `radial-gradient(ellipse at top, ${visual.glow}, transparent 72%)`,
                    }}
                  />

                  {/* Gold ribbon */}
                  {isGold && (
                    <div className="relative z-10 bg-gradient-to-r from-[#C9B580] via-[#E6D9B7] to-[#C9B580] text-[#06151C] text-center text-[10.5px] font-bold py-1.5 uppercase tracking-[0.22em]">
                      ★ Phổ biến nhất ★
                    </div>
                  )}

                  {/* Tier Header */}
                  <div className={`relative z-10 p-7 pb-6 bg-gradient-to-b ${visual.headerBg} border-b border-white/10`}>
                    <div className="flex items-center justify-between mb-5">
                      <div className={`w-12 h-12 rounded-2xl border flex items-center justify-center ${visual.iconClass}`}>
                        <TierIcon className="w-5 h-5" />
                      </div>
                      <span className="px-3 py-1 rounded-full text-[10.5px] font-mono font-semibold uppercase tracking-[0.14em] bg-white/8 border border-white/12 text-[#E6D9B7]">
                        {visual.multiplier}
                      </span>
                    </div>

                    <p className="text-[11px] font-semibold uppercase tracking-[0.2em] text-[#BCD3D1]/70">
                      {tierInfo.label}
                    </p>
                    <h3 className="cinematic-condensed text-3xl sm:text-4xl font-bold uppercase text-[#F8F8F4] mt-1 tracking-wide">
                      Hạng {tierInfo.name}
                    </h3>

                    <div className="mt-5 flex items-baseline gap-1.5">
                      <span className="text-3xl sm:text-4xl font-black text-[#E6D9B7] tabular-nums">
                        {tierInfo.minPoints.toLocaleString('vi-VN')}
                      </span>
                      <span className="text-xs uppercase tracking-[0.14em] text-[#BCD3D1]/70">
                        điểm tích lũy
                      </span>
                    </div>
                  </div>

                  {/* Benefits */}
                  <div className="relative z-10 p-7 flex-1 flex flex-col">
                    <ul className="space-y-3.5 flex-1">
                      {tierInfo.benefits.map((benefit, i) => (
                        <li key={i} className="flex items-start gap-3 text-sm text-[#F8F8F4]/88 leading-relaxed">
                          <span
                            className={`mt-0.5 w-5 h-5 rounded-full flex items-center justify-center shrink-0 ${visual.checkClass}`}
                          >
                            <Check className="w-3.5 h-3.5" />
                          </span>
                          <span>{benefit}</span>
                        </li>
                      ))}
                    </ul>

                    <div className="mt-7 pt-5 border-t border-white/10">
                      {user ? (
                        <button
                          type="button"
                          onClick={() => setShowModal(true)}
                          className={`w-full py-3 rounded-xl text-xs font-bold uppercase tracking-[0.16em] transition-all cursor-pointer ${
                            isGold
                              ? 'bg-gradient-to-r from-[#E6D9B7] to-[#C9B580] text-[#06151C] hover:brightness-110 shadow-[0_10px_28px_rgba(230,217,183,0.22)]'
                              : 'bg-white/8 text-[#F8F8F4] border border-white/15 hover:border-[#E6D9B7]/45 hover:bg-white/12'
                          }`}
                        >
                          Kích hoạt ngay
                        </button>
                      ) : (
                        <Link
                          href="/dang-nhap?intent=vip"
                          className={`block text-center w-full py-3 rounded-xl text-xs font-bold uppercase tracking-[0.16em] transition-all ${
                            isGold
                              ? 'bg-gradient-to-r from-[#E6D9B7] to-[#C9B580] text-[#06151C] hover:brightness-110 shadow-[0_10px_28px_rgba(230,217,183,0.22)]'
                              : 'bg-white/8 text-[#F8F8F4] border border-white/15 hover:border-[#E6D9B7]/45 hover:bg-white/12'
                          }`}
                        >
                          Tham gia miễn phí
                        </Link>
                      )}
                    </div>
                  </div>
                </motion.div>
              );
            })}
          </div>
        </section>

        {/* ==================== 3. EARN RULES ==================== */}
        <EarnRules />

        {/* ==================== 4. PREVIEW PRIVILEGES ==================== */}
        <section className="py-14 sm:py-16">
          <motion.div
            initial={shouldReduceMotion ? false : { opacity: 0, y: 24 }}
            whileInView={shouldReduceMotion ? undefined : { opacity: 1, y: 0 }}
            viewport={{ once: true, amount: 'some' }}
            transition={{ duration: 0.7, ease: EASE_LUXURY }}
            className="text-center mb-12"
          >
            <div className="inline-flex items-center gap-2.5 mb-3">
              <span className="w-6 h-[1px] bg-[#E87B39]" aria-hidden="true" />
              <span className="text-[11px] font-semibold uppercase tracking-[0.22em] text-[#E6D9B7]">
                Kho ưu đãi độc quyền
              </span>
              <span className="w-6 h-[1px] bg-[#E87B39]" aria-hidden="true" />
            </div>
            <h2 className="cinematic-condensed uppercase font-bold text-[#F8F8F4] text-[clamp(2rem,4.2vw,3.4rem)] leading-[1.18] tracking-[-0.015em]">
              Hé lộ <span className="home-serif italic font-normal normal-case text-[#E6D9B7]">Đặc Quyền</span>
            </h2>
            <p className="mt-3 text-sm sm:text-base text-[#BCD3D1]/80 max-w-xl mx-auto">
              Kích hoạt tài khoản VIP để mở khóa mã ưu đãi tức thì cho lưu trú, ẩm thực và vé tham quan.
            </p>
          </motion.div>

          <div className="grid grid-cols-1 md:grid-cols-3 gap-6 lg:gap-7">
            {mockPrivileges.map((p, idx) => (
              <PrivilegeCard key={p.id} privilege={p} isLocked={true} idx={idx} />
            ))}
          </div>
        </section>

        {/* ==================== 5. CLOSING CINEMATIC CTA ==================== */}
        <motion.section
          initial={shouldReduceMotion ? false : { opacity: 0, y: 30 }}
          whileInView={shouldReduceMotion ? undefined : { opacity: 1, y: 0 }}
          viewport={{ once: true, amount: 'some' }}
          transition={{ duration: 0.8, ease: EASE_LUXURY }}
          className="relative mt-10 overflow-hidden rounded-[30px] border border-[#E6D9B7]/28 bg-[linear-gradient(135deg,#0B2430_0%,#071821_52%,#102C37_100%)] p-10 sm:p-14 text-center shadow-[0_32px_90px_rgba(2,10,15,0.65)]"
        >
          {/* Leica corner hairlines */}
          <span className="pointer-events-none absolute top-4 left-4 h-4 w-4 rounded-tl-[4px] border-t border-l border-[#E6D9B7]/45" />
          <span className="pointer-events-none absolute top-4 right-4 h-4 w-4 rounded-tr-[4px] border-t border-r border-[#E6D9B7]/45" />
          <span className="pointer-events-none absolute bottom-4 left-4 h-4 w-4 rounded-bl-[4px] border-b border-l border-[#E6D9B7]/45" />
          <span className="pointer-events-none absolute bottom-4 right-4 h-4 w-4 rounded-br-[4px] border-b border-r border-[#E6D9B7]/45" />

          <div
            aria-hidden="true"
            className="pointer-events-none absolute inset-0 bg-[radial-gradient(ellipse_at_top,rgba(230,217,183,0.16),transparent_58%),radial-gradient(ellipse_at_bottom_right,rgba(45,212,191,0.14),transparent_55%)]"
          />

          <div className="relative z-10 max-w-2xl mx-auto">
            <span className="inline-flex items-center gap-1.5 px-3.5 py-1 rounded-full border border-[#E6D9B7]/35 bg-[#E6D9B7]/10 text-[11px] font-semibold uppercase tracking-[0.2em] text-[#E6D9B7] mb-5">
              <Crown className="w-3.5 h-3.5 text-[#E87B39]" />
              Gia nhập cộng đồng VIP
            </span>
            <h2 className="cinematic-condensed uppercase font-bold text-[#F8F8F4] text-[clamp(2rem,4.4vw,3.5rem)] leading-[1.18]">
              Sẵn sàng tận hưởng <span className="home-serif italic font-normal normal-case text-[#E6D9B7]">Đà Nẵng khác biệt?</span>
            </h2>
            <p className="mt-4 text-sm sm:text-base text-[#BCD3D1]/85 leading-relaxed mb-8">
              Hàng loạt ưu đãi độc quyền đang chờ đón bạn. Tham gia câu lạc bộ DanangGo VIP ngay hôm nay hoàn toàn miễn phí.
            </p>

            {!user ? (
              <Link
                href="/dang-nhap?intent=vip"
                className="group inline-flex items-center gap-2.5 px-9 py-4 rounded-full bg-gradient-to-r from-[#E6D9B7] via-[#F2E7CA] to-[#C9B580] text-[#06151C] font-bold text-sm uppercase tracking-[0.14em] shadow-[0_14px_38px_rgba(230,217,183,0.28)] hover:brightness-110 transition-all"
              >
                <Crown className="w-4 h-4" />
                Đăng ký thành viên VIP
                <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-1" />
              </Link>
            ) : (
              <motion.button
                type="button"
                whileHover={shouldReduceMotion ? undefined : { scale: 1.03 }}
                whileTap={shouldReduceMotion ? undefined : { scale: 0.97 }}
                onClick={() => setShowModal(true)}
                className="group inline-flex items-center gap-2.5 px-9 py-4 rounded-full bg-gradient-to-r from-[#E6D9B7] via-[#F2E7CA] to-[#C9B580] text-[#06151C] font-bold text-sm uppercase tracking-[0.14em] shadow-[0_14px_38px_rgba(230,217,183,0.28)] hover:brightness-110 transition-all cursor-pointer"
              >
                <Crown className="w-4 h-4" />
                Đăng ký thành viên VIP
                <ArrowRight className="w-4 h-4 transition-transform group-hover:translate-x-1" />
              </motion.button>
            )}
          </div>
        </motion.section>
      </div>

      <Footer />

      {/* ==================== MODAL ĐĂNG KÝ VIP ==================== */}
      <AnimatePresence>
        {showModal && (
          <motion.div
            initial={{ opacity: 0 }}
            animate={{ opacity: 1 }}
            exit={{ opacity: 0 }}
            onClick={() => !activating && setShowModal(false)}
            className="fixed inset-0 z-50 flex items-center justify-center p-4 bg-[#030B10]/80 backdrop-blur-md"
          >
            <motion.div
              initial={shouldReduceMotion ? { opacity: 0 } : { scale: 0.92, opacity: 0, y: 18 }}
              animate={shouldReduceMotion ? { opacity: 1 } : { scale: 1, opacity: 1, y: 0 }}
              exit={shouldReduceMotion ? { opacity: 0 } : { scale: 0.94, opacity: 0, y: 12 }}
              transition={{ duration: 0.3, ease: EASE_LUXURY }}
              onClick={(e) => e.stopPropagation()}
              className="relative w-full max-w-md overflow-hidden rounded-[26px] border border-[#E6D9B7]/30 bg-[#071821]/95 backdrop-blur-2xl p-7 text-[#F8F8F4] shadow-[0_36px_96px_rgba(0,0,0,0.75)]"
            >
              <button
                type="button"
                onClick={() => setShowModal(false)}
                disabled={activating}
                aria-label="Đóng"
                className="absolute top-4 right-4 w-9 h-9 rounded-full bg-white/6 hover:bg-white/12 flex items-center justify-center text-[#BCD3D1] hover:text-white transition-colors cursor-pointer"
              >
                <X className="w-4 h-4" />
              </button>

              <div className="text-center mb-6">
                <div className="w-16 h-16 rounded-2xl bg-gradient-to-br from-[#E6D9B7]/25 to-[#E87B39]/15 border border-[#E6D9B7]/35 flex items-center justify-center mx-auto mb-4 shadow-[0_0_28px_rgba(230,217,183,0.18)]">
                  <Crown className="w-8 h-8 text-[#E6D9B7]" />
                </div>
                <h3 className="cinematic-condensed uppercase text-2xl font-bold text-[#F8F8F4] tracking-wide">
                  Kích hoạt thành viên VIP
                </h3>
                <p className="text-xs sm:text-sm text-[#BCD3D1]/80 mt-1.5">
                  Mở khóa Hạng Bạc miễn phí và bắt đầu tích điểm ngay hôm nay.
                </p>
              </div>

              <div className="mb-5 bg-[#041016]/80 p-4 rounded-xl text-xs sm:text-sm text-[#BCD3D1]/85 h-36 overflow-y-auto border border-[#E6D9B7]/16 space-y-2">
                <p className="font-semibold text-[#E6D9B7]">Quy chế thành viên DanangGo VIP:</p>
                <ul className="list-disc pl-4 space-y-1.5 leading-relaxed">
                  <li>Thành viên VIP hưởng ưu đãi tương ứng từng hạng (Bạc, Vàng, Kim Cương).</li>
                  <li>Điểm tích lũy dùng để thăng hạng và mở khóa đặc quyền, không quy đổi tiền mặt.</li>
                  <li>DanangGo có quyền cập nhật quy chế nhằm nâng cao trải nghiệm thành viên.</li>
                  <li>Quyết định của DanangGo là quyết định cuối cùng trong các trường hợp tranh chấp.</li>
                </ul>
              </div>

              {errorMsg && (
                <div className="mb-4 rounded-xl border border-rose-400/35 bg-rose-950/60 px-3.5 py-2.5 text-xs text-rose-200">
                  {errorMsg}
                </div>
              )}

              <label className="flex items-center gap-3 cursor-pointer mb-6 group select-none">
                <div
                  className={`relative flex items-center justify-center w-5 h-5 rounded-md border transition-colors shrink-0 ${
                    agreed
                      ? 'border-[#E6D9B7] bg-[#E6D9B7]'
                      : 'border-[#E6D9B7]/40 bg-[#041016] group-hover:border-[#E6D9B7]'
                  }`}
                >
                  <input
                    type="checkbox"
                    checked={agreed}
                    onChange={(e) => setAgreed(e.target.checked)}
                    className="peer sr-only"
                  />
                  <Check
                    className={`w-3.5 h-3.5 text-[#06151C] stroke-[3] transition-transform duration-200 ${
                      agreed ? 'scale-100' : 'scale-0'
                    }`}
                  />
                </div>
                <span className="text-sm text-[#F8F8F4]/90 font-medium">
                  Tôi đồng ý với Quy chế thành viên DanangGo VIP
                </span>
              </label>

              <motion.button
                type="button"
                whileTap={shouldReduceMotion ? undefined : { scale: 0.98 }}
                onClick={handleRegister}
                disabled={!agreed || activating}
                className="w-full py-3.5 rounded-xl bg-gradient-to-r from-[#E6D9B7] via-[#F2E7CA] to-[#C9B580] text-[#06151C] font-bold text-sm uppercase tracking-[0.14em] transition-all hover:brightness-110 disabled:opacity-45 disabled:cursor-not-allowed flex items-center justify-center gap-2 shadow-[0_12px_32px_rgba(230,217,183,0.24)] cursor-pointer"
              >
                {activating ? (
                  <>
                    <Loader2 className="animate-spin w-4 h-4" />
                    Đang kích hoạt...
                  </>
                ) : (
                  <>
                    <Sparkles className="w-4 h-4" />
                    Xác nhận đăng ký
                  </>
                )}
              </motion.button>
            </motion.div>
          </motion.div>
        )}
      </AnimatePresence>
    </div>
  );
}
