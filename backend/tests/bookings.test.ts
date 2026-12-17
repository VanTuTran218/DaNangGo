import test from 'node:test';
import assert from 'node:assert/strict';
import {
  addDaysToDateString,
  calculateBookingEstimate,
  calculateNights,
  createBookingMessageSchema,
  createBookingSchema,
  getTodayVietnamDateString,
  mapPlaceTypeToBookingType,
  updateBookingScheduleSchema,
} from '../src/modules/bookings/bookings.validation';

test('mapPlaceTypeToBookingType maps all place types to valid SQL booking_type values', () => {
  assert.equal(mapPlaceTypeToBookingType('ACCOMMODATION'), 'STAY');
  assert.equal(mapPlaceTypeToBookingType('RESTAURANT'), 'TABLE');
  assert.equal(mapPlaceTypeToBookingType('ATTRACTION'), 'TICKET');
  assert.equal(mapPlaceTypeToBookingType('unknown'), 'TABLE');
});

test('calculateBookingEstimate calculates STAY, TICKET, and TABLE totals properly', () => {
  assert.deepEqual(
    calculateBookingEstimate({ bookingType: 'STAY', unitPrice: 1200000, numGuests: 2, nights: 3 }),
    { unitPrice: 1200000, quantity: 3, totalAmount: 3600000 },
  );
  assert.deepEqual(
    calculateBookingEstimate({ bookingType: 'TICKET', unitPrice: 450000, numGuests: 4, nights: 1 }),
    { unitPrice: 450000, quantity: 4, totalAmount: 1800000 },
  );
  assert.deepEqual(
    calculateBookingEstimate({ bookingType: 'TABLE', unitPrice: 50000, numGuests: 5, nights: 1 }),
    { unitPrice: 0, quantity: 5, totalAmount: 0 },
  );
});

test('createBookingSchema validates phone, dates, and rejects past dates or invalid checkOut', () => {
  const today = getTodayVietnamDateString();
  const tomorrow = addDaysToDateString(today, 1);
  const yesterday = addDaysToDateString(today, -1);

  const valid = createBookingSchema.safeParse({
    placeId: 4,
    contactName: 'Nguyễn Văn A',
    contactPhone: '0905 123 456',
    visitDate: today,
    checkOutDate: tomorrow,
    numGuests: 3,
    note: 'Bàn gần cửa sổ lúc 19h',
  });
  assert.equal(valid.success, true);
  if (valid.success) {
    assert.equal(valid.data.contactPhone, '0905123456');
    assert.equal(calculateNights(valid.data.visitDate, valid.data.checkOutDate), 1);
  }

  const pastDate = createBookingSchema.safeParse({
    placeId: 4,
    contactName: 'Nguyễn Văn A',
    contactPhone: '0905123456',
    visitDate: yesterday,
    numGuests: 2,
  });
  assert.equal(pastDate.success, false);

  const badCheckout = createBookingSchema.safeParse({
    placeId: 4,
    contactName: 'Nguyễn Văn A',
    contactPhone: '0905123456',
    visitDate: tomorrow,
    checkOutDate: today,
    numGuests: 2,
  });
  assert.equal(badCheckout.success, false);
});

test('createBookingMessageSchema trims content and rejects empty or overly long messages', () => {
  const ok = createBookingMessageSchema.safeParse({ content: '  Mình muốn đổi sang 19:30 nhé  ' });
  assert.equal(ok.success, true);
  if (ok.success) {
    assert.equal(ok.data.content, 'Mình muốn đổi sang 19:30 nhé');
  }

  assert.equal(createBookingMessageSchema.safeParse({ content: '   ' }).success, false);
  assert.equal(createBookingMessageSchema.safeParse({ content: 'a'.repeat(1001) }).success, false);
});

test('updateBookingScheduleSchema validates future date, checkout range, and guest count', () => {
  const today = getTodayVietnamDateString();
  const tomorrow = addDaysToDateString(today, 1);
  const yesterday = addDaysToDateString(today, -1);

  const valid = updateBookingScheduleSchema.safeParse({
    visitDate: tomorrow,
    numGuests: 4,
    note: 'Đổi sang 19:30',
  });
  assert.equal(valid.success, true);

  assert.equal(
    updateBookingScheduleSchema.safeParse({ visitDate: yesterday, numGuests: 2 }).success,
    false,
  );
  assert.equal(
    updateBookingScheduleSchema.safeParse({ visitDate: tomorrow, checkOutDate: today, numGuests: 2 })
      .success,
    false,
  );
  assert.equal(
    updateBookingScheduleSchema.safeParse({ visitDate: today, numGuests: 0 }).success,
    false,
  );
});
