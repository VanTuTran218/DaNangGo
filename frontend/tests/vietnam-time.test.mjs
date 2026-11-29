import test from "node:test";
import assert from "node:assert/strict";
import { getVietnamDayOfWeek, matchesOpeningDayFilter } from "../lib/vietnam-time.ts";

test("Vietnam weekday follows UTC+7 across UTC date boundaries", () => {
  assert.equal(getVietnamDayOfWeek(new Date("2026-11-28T17:30:00Z")), 1);
  assert.equal(getVietnamDayOfWeek(new Date("2026-11-29T17:30:00Z")), 2);
});

test("opening day filters match today, weekends, weekdays and all days", () => {
  const mondayInVietnam = new Date("2026-11-29T17:30:00Z");
  assert.equal(matchesOpeningDayFilter([2, 4], "Hôm nay", mondayInVietnam), true);
  assert.equal(matchesOpeningDayFilter([1, 7], "Hôm nay", mondayInVietnam), false);
  assert.equal(matchesOpeningDayFilter([1], "Cuối tuần", mondayInVietnam), true);
  assert.equal(matchesOpeningDayFilter([2, 6], "Ngày thường", mondayInVietnam), true);
  assert.equal(matchesOpeningDayFilter([], "Tất cả ngày", mondayInVietnam), true);
  assert.equal(matchesOpeningDayFilter(undefined, "Hôm nay", mondayInVietnam), true);
});
