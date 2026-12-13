const VIETNAM_TIME_ZONE = 'Asia/Ho_Chi_Minh';
const DAY_MS = 24 * 60 * 60 * 1000;

export interface DailyUserStat {
  date: string;
  count: number;
}

const vietnamDateKeyFormatter = new Intl.DateTimeFormat('en-CA', {
  timeZone: VIETNAM_TIME_ZONE,
  year: 'numeric',
  month: '2-digit',
  day: '2-digit',
});

export function formatVietnamDateKey(date: Date): string {
  return vietnamDateKeyFormatter.format(date);
}

/**
 * Gom nhóm thời điểm tạo tài khoản theo từng ngày lịch Việt Nam (Asia/Ho_Chi_Minh)
 * cho `days` ngày gần nhất tính đến ngày hiện tại (`now`).
 */
export function buildDailyUserStats(
  createdAtValues: ReadonlyArray<Date | string>,
  options: { days?: number; now?: Date } = {},
): DailyUserStat[] {
  const days = Math.max(1, Math.min(30, Math.floor(options.days ?? 7)));
  const now = options.now ?? new Date();

  const countByDateKey = new Map<string, number>();
  for (const raw of createdAtValues) {
    const parsed = raw instanceof Date ? raw : new Date(raw);
    if (Number.isNaN(parsed.getTime())) continue;
    const key = formatVietnamDateKey(parsed);
    countByDateKey.set(key, (countByDateKey.get(key) ?? 0) + 1);
  }

  const [endYear, endMonth, endDay] = formatVietnamDateKey(now).split('-').map(Number);
  const endUtcMidnight = Date.UTC(endYear, endMonth - 1, endDay);

  const stats: DailyUserStat[] = [];
  for (let offset = days - 1; offset >= 0; offset -= 1) {
    const bucket = new Date(endUtcMidnight - offset * DAY_MS);
    const yyyy = bucket.getUTCFullYear();
    const mm = String(bucket.getUTCMonth() + 1).padStart(2, '0');
    const dd = String(bucket.getUTCDate()).padStart(2, '0');
    const key = `${yyyy}-${mm}-${dd}`;
    stats.push({
      date: `${dd}/${mm}`,
      count: countByDateKey.get(key) ?? 0,
    });
  }

  return stats;
}
