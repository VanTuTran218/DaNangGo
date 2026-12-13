import test from "node:test";
import assert from "node:assert/strict";
import { buildDailyUserStats } from "../lib/admin-stats.ts";

test("buildDailyUserStats aligns 7-day window with current Vietnam date", () => {
  const now = new Date("2026-12-12T11:57:00Z"); // 18:57 ngày 12/12/2026 giờ VN
  const stats = buildDailyUserStats(
    [
      "2026-12-06T00:00:00Z",
      "2026-12-11T17:00:00Z", // 00:00 ngày 12/12 giờ VN
      "2026-12-12T10:00:00Z", // 17:00 ngày 12/12 giờ VN
    ],
    { days: 7, now },
  );

  assert.deepEqual(stats, [
    { date: "06/12", count: 1 },
    { date: "07/12", count: 0 },
    { date: "08/12", count: 0 },
    { date: "09/12", count: 0 },
    { date: "10/12", count: 0 },
    { date: "11/12", count: 0 },
    { date: "12/12", count: 2 },
  ]);
});
