'use client';

import { motion, useReducedMotion } from 'framer-motion';
import { Star, CreditCard, Share2, Sparkles } from 'lucide-react';

const EASE_LUXURY = [0.16, 1, 0.3, 1] as const;

const EARN_RULES = [
  {
    step: '01',
    icon: Star,
    points: '+20 điểm',
    title: 'Đánh giá chân thực',
    desc: 'Chia sẻ cảm nhận sau mỗi điểm đến, nhà hàng hoặc khách sạn bạn đã trải nghiệm.',
    accent: 'from-[#E6D9B7]/25 to-[#C9B580]/10 text-[#E6D9B7] border-[#E6D9B7]/30',
  },
  {
    step: '02',
    icon: CreditCard,
    points: '+100 điểm',
    title: 'Mỗi 1 triệu VNĐ chi tiêu',
    desc: 'Tự động cộng dồn điểm thưởng khi đặt dịch vụ qua hệ sinh thái đối tác DanangGo.',
    accent: 'from-[#E87B39]/25 to-[#E87B39]/10 text-[#F5A775] border-[#E87B39]/35',
  },
  {
    step: '03',
    icon: Share2,
    points: '+50 điểm',
    title: 'Chia sẻ lịch trình',
    desc: 'Lan tỏa lịch trình Đà Nẵng tâm đắc của bạn đến cộng đồng du khách.',
    accent: 'from-[#2DD4BF]/25 to-[#2DD4BF]/10 text-[#5EEAD4] border-[#2DD4BF]/30',
  },
];

export function EarnRules() {
  const shouldReduceMotion = useReducedMotion();

  return (
    <section className="relative py-16 sm:py-20">
      {/* Header */}
      <motion.div
        initial={shouldReduceMotion ? false : { opacity: 0, y: 24 }}
        whileInView={shouldReduceMotion ? undefined : { opacity: 1, y: 0 }}
        viewport={{ once: true, amount: 'some' }}
        transition={{ duration: 0.7, ease: EASE_LUXURY }}
        className="text-center mb-12 sm:mb-14"
      >
        <div className="inline-flex items-center gap-2.5 mb-3">
          <span className="w-6 h-[1px] bg-[#E87B39]" aria-hidden="true" />
          <span className="inline-flex items-center gap-1.5 text-[11px] font-semibold uppercase tracking-[0.22em] text-[#E6D9B7]">
            <Sparkles className="w-3.5 h-3.5 text-[#E87B39]" />
            Cơ chế tích lũy
          </span>
          <span className="w-6 h-[1px] bg-[#E87B39]" aria-hidden="true" />
        </div>
        <h2 className="cinematic-condensed uppercase font-bold text-[#F8F8F4] text-[clamp(2rem,4.2vw,3.4rem)] leading-[1.18] tracking-[-0.015em]">
          Cách tích điểm <span className="home-serif italic font-normal normal-case text-[#E6D9B7]">thăng hạng</span>
        </h2>
        <p className="mt-3 text-sm sm:text-base text-[#BCD3D1]/80 max-w-xl mx-auto">
          Mọi tương tác và hành trình tại Đà Nẵng đều giúp bạn tiến gần hơn đến những đặc quyền đỉnh cao.
        </p>
      </motion.div>

      {/* Cards with connecting line on desktop */}
      <div className="relative max-w-5xl mx-auto">
        <div
          aria-hidden="true"
          className="hidden md:block absolute top-1/2 left-12 right-12 h-[1px] -translate-y-1/2 bg-gradient-to-r from-transparent via-[#E6D9B7]/25 to-transparent pointer-events-none"
        />

        <div className="grid grid-cols-1 md:grid-cols-3 gap-6 relative z-10">
          {EARN_RULES.map((rule, idx) => {
            const Icon = rule.icon;
            return (
              <motion.div
                key={rule.step}
                initial={shouldReduceMotion ? false : { opacity: 0, y: 28 }}
                whileInView={shouldReduceMotion ? undefined : { opacity: 1, y: 0 }}
                viewport={{ once: true, amount: 'some' }}
                transition={{ duration: 0.65, delay: idx * 0.12, ease: EASE_LUXURY }}
                whileHover={shouldReduceMotion ? undefined : { y: -6, transition: { duration: 0.25 } }}
                className="group relative overflow-hidden rounded-2xl border border-[#E6D9B7]/18 bg-[#081D27]/85 backdrop-blur-xl p-7 text-center shadow-[0_18px_48px_rgba(2,10,15,0.45)] transition-colors duration-300 hover:border-[#E6D9B7]/45"
              >
                {/* Leica corner hairlines */}
                <span className="pointer-events-none absolute top-3 left-3 h-2.5 w-2.5 rounded-tl-[3px] border-t border-l border-[#E6D9B7]/35 transition-colors group-hover:border-[#E6D9B7]/70" />
                <span className="pointer-events-none absolute top-3 right-3 h-2.5 w-2.5 rounded-tr-[3px] border-t border-r border-[#E6D9B7]/35 transition-colors group-hover:border-[#E6D9B7]/70" />

                {/* Top hover glow */}
                <div className="pointer-events-none absolute inset-x-0 top-0 h-28 bg-[radial-gradient(ellipse_at_top,rgba(230,217,183,0.12),transparent_70%)] opacity-0 transition-opacity duration-300 group-hover:opacity-100" />

                <span className="inline-block font-mono text-[11px] tracking-[0.2em] text-[#BCD3D1]/50 mb-4">
                  STEP {rule.step}
                </span>

                <div className="relative mx-auto mb-5 w-14 h-14 flex items-center justify-center">
                  <div
                    className={`w-14 h-14 rounded-2xl bg-gradient-to-br border flex items-center justify-center transition-transform duration-300 group-hover:scale-110 group-hover:rotate-3 ${rule.accent}`}
                  >
                    <Icon className="w-6 h-6" />
                  </div>
                </div>

                <div className="cinematic-condensed text-3xl font-bold tracking-wide text-[#E6D9B7] mb-1.5">
                  {rule.points}
                </div>
                <h3 className="text-base font-semibold text-[#F8F8F4] mb-2">
                  {rule.title}
                </h3>
                <p className="text-xs sm:text-sm text-[#BCD3D1]/75 leading-relaxed">
                  {rule.desc}
                </p>
              </motion.div>
            );
          })}
        </div>
      </div>
    </section>
  );
}
