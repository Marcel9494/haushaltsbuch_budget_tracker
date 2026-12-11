import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_budget_tracker/core/utils/booking_statistics_helper.dart';
import 'package:haushaltsbuch_budget_tracker/data/enums/amount_type.dart';
import 'package:haushaltsbuch_budget_tracker/data/enums/booking_type.dart';
import 'package:haushaltsbuch_budget_tracker/data/enums/repetition_type.dart';
import 'package:haushaltsbuch_budget_tracker/data/models/booking.dart';

// Tests zum Teiler der monatlichen Durchschnittswerte in der Jahresansicht der Buchungsliste.
void main() {
  Booking booking(DateTime date, {BookingType bookingType = BookingType.expense}) {
    return Booking(
      bookingType: bookingType,
      title: 'Test',
      amount: 10.0,
      amountType: bookingType == BookingType.income ? AmountType.active : AmountType.variable,
      bookingDate: date,
      repetitionType: RepetitionType.noRepetition,
      debitAccountId: null,
      targetAccountId: null,
      goalId: null,
      isBooked: true,
    );
  }

  group('Monate mit Buchungen zählen', () {
    test('zählt nur Monate, in denen gebucht wurde', () {
      final List<Booking> bookings = [
        booking(DateTime(2026, 10, 1)),
        booking(DateTime(2026, 10, 15), bookingType: BookingType.income),
        booking(DateTime(2026, 11, 3)),
        booking(DateTime(2026, 12, 24), bookingType: BookingType.income),
      ];
      expect(countMonthsWithBookings(bookings), 3);
    });

    test('Monate mit nur Überträgen zählen nicht', () {
      final List<Booking> bookings = [
        booking(DateTime(2026, 3, 10)),
        booking(DateTime(2026, 4, 10), bookingType: BookingType.transfer),
      ];
      expect(countMonthsWithBookings(bookings), 1);
    });

    test('gleicher Monat in verschiedenen Jahren zählt doppelt', () {
      final List<Booking> bookings = [
        booking(DateTime(2025, 5, 1)),
        booking(DateTime(2026, 5, 1)),
      ];
      expect(countMonthsWithBookings(bookings), 2);
    });

    test('ohne Buchungen wird nie durch 0 geteilt', () {
      expect(countMonthsWithBookings([]), 1);
    });
  });
}
