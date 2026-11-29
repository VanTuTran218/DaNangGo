export function getVietnamDayOfWeek(date: Date = new Date()): number {
  const weekday = new Intl.DateTimeFormat("en-US", {
    timeZone: "Asia/Ho_Chi_Minh",
    weekday: "short",
  }).format(date);

  return ({ Sun: 1, Mon: 2, Tue: 3, Wed: 4, Thu: 5, Fri: 6, Sat: 7 } as const)[
    weekday as "Sun" | "Mon" | "Tue" | "Wed" | "Thu" | "Fri" | "Sat"
  ];
}

export function matchesOpeningDayFilter(
  days: number[] | undefined,
  filter: string,
  date: Date = new Date()
): boolean {
  if (filter === "Tất cả ngày") return true;
  const openingDays = days ?? [1, 2, 3, 4, 5, 6, 7];
  if (filter === "Hôm nay") return openingDays.includes(getVietnamDayOfWeek(date));
  if (filter === "Cuối tuần") return openingDays.some((day) => day === 1 || day === 7);
  if (filter === "Ngày thường") return openingDays.some((day) => day >= 2 && day <= 6);
  return true;
}
