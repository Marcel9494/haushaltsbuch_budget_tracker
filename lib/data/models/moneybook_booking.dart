import '../../core/utils/moneybook_value_parser.dart';

// Buchung aus der Tabelle "bookings" einer Moneybook-Sicherung.
// Moneybook speichert Konten, Kategorien und Ziele über ihren Namen, nicht über eine Id.
class MoneybookBooking {
  final int serieId;
  final String type;
  final String title;
  final DateTime? date;
  final String repetition;
  final double amount;
  final String amountType;
  final String fromAccount;
  final String toAccount;
  final String categorie;
  final bool isBooked;
  final String goal;

  const MoneybookBooking({
    required this.serieId,
    required this.type,
    required this.title,
    required this.date,
    required this.repetition,
    required this.amount,
    required this.amountType,
    required this.fromAccount,
    required this.toAccount,
    required this.categorie,
    required this.isBooked,
    required this.goal,
  });

  factory MoneybookBooking.fromMap(Map<String, Object?> map) {
    return MoneybookBooking(
      serieId: readMoneybookInt(map['serieId']),
      type: readMoneybookString(map['type']),
      title: readMoneybookString(map['title']),
      date: readMoneybookDate(map['date']),
      repetition: readMoneybookString(map['repetition']),
      amount: readMoneybookDouble(map['amount']),
      amountType: readMoneybookString(map['amountType']),
      fromAccount: readMoneybookString(map['fromAccount']),
      toAccount: readMoneybookString(map['toAccount']),
      categorie: readMoneybookString(map['categorie']),
      isBooked: readMoneybookBool(map['isBooked']),
      // Ältere Moneybook-Versionen haben noch keine Spalte "goal".
      goal: readMoneybookString(map['goal']),
    );
  }
}
