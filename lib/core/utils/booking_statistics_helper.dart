import '../../data/enums/booking_type.dart';
import '../../data/models/booking.dart';

/// Anzahl der Monate, in denen mindestens eine Einnahme oder Ausgabe gebucht wurde.
///
/// Dient als Teiler für die monatlichen Durchschnittswerte (Einnahmen, Ausgaben, Verfügbar)
/// in der Jahresansicht der Buchungsliste. So verfälschen Monate ohne Buchungen den
/// Durchschnitt nicht, z. B. wenn die App erst im Laufe des Jahres genutzt wird.
/// Überträge zählen nicht mit, weil sie weder Einnahmen noch Ausgaben sind.
/// Das Jahr wir mit 100 multiplitiziert und mit den Monaten addiert,
/// damit die Monate eindeutig sind und nicht doppelt gezählt werden.
/// Gibt mindestens 1 zurück, damit nie durch 0 geteilt wird.
int countMonthsWithBookings(List<Booking> bookings) {
  final Set<int> monthsWithBookings = {
    for (final Booking booking in bookings)
      if (booking.bookingType != BookingType.transfer) booking.bookingDate.year * 100 + booking.bookingDate.month,
  };
  return monthsWithBookings.isEmpty ? 1 : monthsWithBookings.length;
}
