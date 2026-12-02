"use client";

/**
 * AnimatedCounter — Animated number counter
 *
 * Counts from 0 (or `from`) to `to` value when element enters viewport,
 * and smoothly animates whenever `to` changes afterwards.
 * Reusable on any page — just provide the target number.
 *
 * Props:
 * - to: target number
 * - from?: starting number (default 0)
 * - duration?: initial animation duration in seconds (default 1.5)
 * - suffix?: string appended after number (e.g. "+", "%", "k")
 * - prefix?: string prepended before number (e.g. "$")
 * - className?: extra Tailwind classes
 * - decimals?: decimal places (default 0)
 * - formatLocale?: optional locale for thousand separators (e.g. "vi-VN")
 */

import { useRef, useEffect, useState } from "react";
import { useInView } from "framer-motion";

interface AnimatedCounterProps {
  to: number;
  from?: number;
  duration?: number;
  suffix?: string;
  prefix?: string;
  className?: string;
  decimals?: number;
  formatLocale?: string;
}

export default function AnimatedCounter({
  to,
  from = 0,
  duration = 1.5,
  suffix = "",
  prefix = "",
  className = "",
  decimals = 0,
  formatLocale,
}: AnimatedCounterProps) {
  const ref = useRef<HTMLSpanElement>(null);
  const isInView = useInView(ref, { once: true, margin: "0px 0px -40px 0px" });
  const [displayed, setDisplayed] = useState(from);
  const displayedRef = useRef(from);
  const hasAnimated = useRef(false);
  const rafRef = useRef<number | null>(null);

  useEffect(() => {
    if (!isInView) return;

    const target = Number.isFinite(to) ? to : 0;
    const prefersReduced =
      typeof window !== "undefined" &&
      window.matchMedia("(prefers-reduced-motion: reduce)").matches;

    if (rafRef.current !== null) {
      cancelAnimationFrame(rafRef.current);
      rafRef.current = null;
    }

    const isFirstAnimation = !hasAnimated.current;
    hasAnimated.current = true;

    const startValue = isFirstAnimation ? from : displayedRef.current;
    const totalDuration = (isFirstAnimation ? duration : Math.min(duration, 0.4)) * 1000;

    if (prefersReduced || startValue === target || totalDuration <= 0) {
      displayedRef.current = target;
      setDisplayed(target);
      return;
    }

    const startTime = performance.now();

    function step(currentTime: number) {
      const elapsed = currentTime - startTime;
      const progress = Math.min(elapsed / totalDuration, 1);
      // Ease out cubic
      const eased = 1 - Math.pow(1 - progress, 3);
      const current = progress >= 1 ? target : startValue + (target - startValue) * eased;
      displayedRef.current = current;
      setDisplayed(current);

      if (progress < 1) {
        rafRef.current = requestAnimationFrame(step);
      } else {
        rafRef.current = null;
      }
    }

    rafRef.current = requestAnimationFrame(step);

    return () => {
      if (rafRef.current !== null) {
        cancelAnimationFrame(rafRef.current);
        rafRef.current = null;
      }
    };
  }, [isInView, from, to, duration]);

  const formatted = formatLocale
    ? displayed.toLocaleString(formatLocale, {
        minimumFractionDigits: decimals,
        maximumFractionDigits: decimals,
      })
    : displayed.toFixed(decimals);

  return (
    <span ref={ref} className={className} aria-label={`${prefix}${to}${suffix}`}>
      {prefix}
      {formatted}
      {suffix}
    </span>
  );
}
