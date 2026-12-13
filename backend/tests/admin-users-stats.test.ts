import test from 'node:test';
import assert from 'node:assert/strict';
import { buildDailyUserStats } from '../src/modules/admin/users-stats';

test('buildDailyUserStats generates the last 7 Vietnam calendar days ending at now', () => {
  const now = new Date('2026-12-12T11:57:00Z'); // 18:57 ngày 12/12/2026 giờ VN
  const stats = buildDailyUserStats(
    [
      '2026-12-05T10:00:00Z', // ngoài cửa sổ 7 ngày
      '2026-12-06T02:00:00Z', // 06/12 giờ VN
      '2026-12-10T16:59:00Z', // 23:59 ngày 10/12 giờ VN
      '2026-12-10T17:05:00Z', // 00:05 ngày 11/12 giờ VN (vượt ranh giới UTC)
      '2026-12-12T08:00:00Z', // 15:00 ngày 12/12 giờ VN
      '2026-12-12T09:30:00Z', // 16:30 ngày 12/12 giờ VN
      'invalid-date',
    ],
    { days: 7, now },
  );

  assert.deepEqual(stats, [
    { date: '06/12', count: 1 },
    { date: '07/12', count: 0 },
    { date: '08/12', count: 0 },
    { date: '09/12', count: 0 },
    { date: '10/12', count: 1 },
    { date: '11/12', count: 1 },
    { date: '12/12', count: 2 },
  ]);
});

test('buildDailyUserStats crosses month and year boundaries cleanly in Vietnam timezone', () => {
  const now = new Date('2027-01-02T17:30:00Z'); // 00:30 ngày 03/01/2027 giờ VN
  const stats = buildDailyUserStats(
    ['2026-12-31T17:00:00Z', '2027-01-02T17:15:00Z'], // 01/01 và 03/01 giờ VN
    { days: 7, now },
  );

  assert.deepEqual(
    stats.map((s) => s.date),
    ['28/12', '29/12', '30/12', '31/12', '01/01', '02/01', '03/01'],
  );
  assert.equal(stats[4].count, 1);
  assert.equal(stats[6].count, 1);
});
