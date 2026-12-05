import 'package:flutter_test/flutter_test.dart';
import 'package:haushaltsbuch_budget_tracker/core/utils/date_helper.dart';
import 'package:haushaltsbuch_budget_tracker/core/utils/feature_access_helper.dart';
import 'package:haushaltsbuch_budget_tracker/core/utils/moneybook_import_mapper.dart';
import 'package:haushaltsbuch_budget_tracker/core/utils/moneybook_value_parser.dart';
import 'package:haushaltsbuch_budget_tracker/data/enums/account_type.dart';
import 'package:haushaltsbuch_budget_tracker/data/enums/amount_type.dart';
import 'package:haushaltsbuch_budget_tracker/data/enums/booking_type.dart';
import 'package:haushaltsbuch_budget_tracker/data/enums/category_type.dart';
import 'package:haushaltsbuch_budget_tracker/data/enums/goal_type.dart';
import 'package:haushaltsbuch_budget_tracker/data/enums/repetition_type.dart';
import 'package:haushaltsbuch_budget_tracker/data/helper_models/existing_import_data.dart';
import 'package:haushaltsbuch_budget_tracker/data/helper_models/moneybook_import_plan.dart';
import 'package:haushaltsbuch_budget_tracker/data/models/booking.dart';
import 'package:haushaltsbuch_budget_tracker/data/models/moneybook_backup.dart';

// Tests zum Moneybook Import: Umwandlung einer Moneybook-Sicherung in die Datenstruktur der App.
void main() {
  Map<String, Object?> booking({
    int serieId = -1,
    String type = 'Ausgabe',
    String title = 'Einkauf',
    String date = '2026-01-15',
    String repetition = 'keine_wiederholung',
    double amount = 10.0,
    String amountType = 'variabel',
    String fromAccount = 'Geldbeutel',
    String toAccount = '',
    String categorie = 'Lebensmittel',
    int isBooked = 1,
    String goal = '',
  }) {
    return {
      'serieId': serieId,
      'type': type,
      'title': title,
      'date': date,
      'repetition': repetition,
      'amount': amount,
      'amountType': amountType,
      'currency': '€',
      'fromAccount': fromAccount,
      'toAccount': toAccount,
      'categorie': categorie,
      'isBooked': isBooked,
      'goal': goal,
    };
  }

  MoneybookImportPlan buildPlan({
    List<Map<String, Object?>> accountRows = const [],
    List<Map<String, Object?>> categoryRows = const [],
    List<Map<String, Object?>> bookingRows = const [],
    List<Map<String, Object?>> budgetRows = const [],
    List<Map<String, Object?>> goalRows = const [],
    ExistingImportData existingData = const ExistingImportData(),
  }) {
    int nextId = 0;
    return buildMoneybookImportPlan(
      backup: MoneybookBackup.fromRows(
        accountRows: accountRows,
        categoryRows: categoryRows,
        bookingRows: bookingRows,
        budgetRows: budgetRows,
        goalRows: goalRows,
      ),
      existingData: existingData,
      createId: () => 'id-${nextId++}',
      today: DateTime(2026, 11, 27),
    );
  }

  group('Werte aus der Sicherung lesen', () {
    test('Datum wird als reines Kalenderdatum gelesen', () {
      expect(readMoneybookDate('2026-05-19'), DateTime(2026, 5, 19));
      expect(readMoneybookDate('2026-05-19T13:45:00.000'), DateTime(2026, 5, 19));
      expect(readMoneybookDate(''), isNull);
      expect(readMoneybookDate('kein Datum'), isNull);
    });

    test('Zahlen und Wahrheitswerte werden tolerant gelesen', () {
      expect(readMoneybookDouble(5), 5.0);
      expect(readMoneybookDouble('12,5'), 12.5);
      expect(readMoneybookBool(1), isTrue);
      expect(readMoneybookBool(0), isFalse);
      expect(readMoneybookInt(null), -1);
    });
  });

  group('Moneybook-Werte zuordnen', () {
    test('Kontotypen', () {
      expect(mapMoneybookAccountType('konto'), AccountType.account);
      expect(mapMoneybookAccountType('bargeld'), AccountType.cash);
      expect(mapMoneybookAccountType('karte'), AccountType.card);
      expect(mapMoneybookAccountType('kapitalanlage'), AccountType.capitalInvestment);
      expect(mapMoneybookAccountType('versicherung'), AccountType.insurance);
      expect(mapMoneybookAccountType('kredit'), AccountType.credit);
      expect(mapMoneybookAccountType('kein_kontotyp_ausgewählt'), AccountType.other);
    });

    test('Buchungstypen, Investition wird zum Übertrag', () {
      expect(mapMoneybookBookingType('Ausgabe'), BookingType.expense);
      expect(mapMoneybookBookingType('Einnahme'), BookingType.income);
      expect(mapMoneybookBookingType('Übertrag'), BookingType.transfer);
      expect(mapMoneybookBookingType('Investition'), BookingType.transfer);
      expect(mapMoneybookBookingType(''), isNull);
    });

    test('Kategorietypen, Investitions-Kategorien werden nicht übernommen', () {
      expect(mapMoneybookCategoryType('Ausgabe'), CategoryType.expense);
      expect(mapMoneybookCategoryType('Einnahme'), CategoryType.income);
      expect(mapMoneybookCategoryType('Investition'), isNull);
    });

    test('Wiederholungen', () {
      expect(mapMoneybookRepetitionType('keine_wiederholung'), RepetitionType.noRepetition);
      expect(mapMoneybookRepetitionType('jede_woche'), RepetitionType.weekly);
      expect(mapMoneybookRepetitionType('alle_zwei_wochen'), RepetitionType.twoWeekly);
      expect(mapMoneybookRepetitionType('jeden_monat'), RepetitionType.monthly);
      expect(mapMoneybookRepetitionType('am_monatsanfang'), RepetitionType.beginningOfMonth);
      expect(mapMoneybookRepetitionType('Am Monatsende'), RepetitionType.endOfMonth);
      expect(mapMoneybookRepetitionType('alle_drei_monate'), RepetitionType.quarterly);
      expect(mapMoneybookRepetitionType('alle_sechs_monate'), RepetitionType.halfYearly);
      expect(mapMoneybookRepetitionType('jedes_jahr'), RepetitionType.yearly);
    });

    test('Betragstypen passend zum Buchungstyp', () {
      expect(mapMoneybookAmountType('fix', BookingType.expense), AmountType.fix);
      expect(mapMoneybookAmountType('variabel', BookingType.expense), AmountType.variable);
      expect(mapMoneybookAmountType('passiv', BookingType.income), AmountType.passive);
      expect(mapMoneybookAmountType('aktiv', BookingType.income), AmountType.active);
      expect(mapMoneybookAmountType('kauf', BookingType.transfer), AmountType.none);
      expect(mapMoneybookAmountType('undefiniert', BookingType.expense), AmountType.variable);
    });

    test('Beträge werden auf Cent gerundet', () {
      expect(roundImportAmount(84.13277098997398), 84.13);
      expect(roundImportAmount(-826.7152763157814), -826.72);
    });
  });

  group('Importplan erstellen', () {
    test('Neue Konten übernehmen den Moneybook-Kontostand', () {
      final MoneybookImportPlan plan = buildPlan(
        accountRows: [
          {'id': 1, 'type': 'bargeld', 'name': 'Geldbeutel', 'amount': -826.7152763157814, 'currency': '€'},
          {'id': 2, 'type': 'karte', 'name': 'Kreditkarte', 'amount': 0.0, 'currency': '€'},
        ],
      );

      expect(plan.newAccounts.length, 2);
      expect(plan.newAccounts.first.name, 'Geldbeutel');
      expect(plan.newAccounts.first.accountType, AccountType.cash);
      expect(plan.newAccounts.first.balance, -826.72);
      expect(plan.newAccounts[1].balance, 0.0);
      expect(plan.accountBalanceUpdates, isEmpty);
    });

    test('Bei vorhandenen Konten (z.B. aus dem Onboarding) wird der Kontostand überschrieben', () {
      final MoneybookImportPlan plan = buildPlan(
        accountRows: [
          {'id': 1, 'type': 'bargeld', 'name': 'Geldbeutel', 'amount': -826.7152763157814, 'currency': '€'},
          {'id': 2, 'type': 'konto', 'name': 'Girokonto', 'amount': 0.0, 'currency': '€'},
          {'id': 3, 'type': 'konto', 'name': 'Sparbuch', 'amount': 0.0, 'currency': '€'},
          {'id': 4, 'type': 'karte', 'name': 'Kreditkarte', 'amount': 0.0, 'currency': '€'},
        ],
        existingData: const ExistingImportData(
          accountIdsByName: {
            'geldbeutel': 'existing-geldbeutel',
            'girokonto': 'existing-girokonto',
            'sparbuch': 'existing-sparbuch',
          },
          accountBalancesById: {
            'existing-geldbeutel': 20.0,
            'existing-girokonto': 150.0,
            'existing-sparbuch': 0.0,
          },
        ),
        bookingRows: [
          booking(fromAccount: 'Geldbeutel'),
        ],
      );

      expect(plan.reusedAccounts, 3);
      expect(plan.newAccounts.map((account) => account.name), ['Kreditkarte']);
      // Sparbuch hat bereits den Moneybook-Kontostand und wird nicht geändert.
      expect(plan.accountBalanceUpdates.length, 2);
      expect(plan.accountBalanceUpdates[0].accountId, 'existing-geldbeutel');
      expect(plan.accountBalanceUpdates[0].previousBalance, 20.0);
      expect(plan.accountBalanceUpdates[0].newBalance, -826.72);
      // Auch ein Moneybook-Kontostand von 0 ersetzt den vorhandenen Kontostand.
      expect(plan.accountBalanceUpdates[1].accountId, 'existing-girokonto');
      expect(plan.accountBalanceUpdates[1].previousBalance, 150.0);
      expect(plan.accountBalanceUpdates[1].newBalance, 0.0);
      expect(plan.bookings.first.debitAccountId, 'existing-geldbeutel');
    });

    test('Ist der bisherige Kontostand unbekannt, wird er trotzdem überschrieben', () {
      final MoneybookImportPlan plan = buildPlan(
        accountRows: [
          {'id': 1, 'type': 'konto', 'name': 'Girokonto', 'amount': 0.0, 'currency': '€'},
        ],
        existingData: const ExistingImportData(accountIdsByName: {'girokonto': 'existing-girokonto'}),
      );

      expect(plan.accountBalanceUpdates.length, 1);
      expect(plan.accountBalanceUpdates.first.previousBalance, isNull);
      expect(plan.accountBalanceUpdates.first.newBalance, 0.0);
    });

    test('Nur Kontostand-Änderungen sind auch etwas zum Importieren', () {
      final MoneybookImportPlan plan = buildPlan(
        accountRows: [
          {'id': 1, 'type': 'bargeld', 'name': 'Geldbeutel', 'amount': 50.0, 'currency': '€'},
        ],
        existingData: const ExistingImportData(
          accountIdsByName: {'geldbeutel': 'existing-geldbeutel'},
          accountBalancesById: {'existing-geldbeutel': 0.0},
        ),
      );

      expect(plan.hasNothingToImport, isFalse);
    });

    test('Leere Sicherung ergibt nichts zum Importieren', () {
      expect(buildPlan().hasNothingToImport, isTrue);
    });
  });

  group('Freischaltung des Moneybook Imports', () {
    const String allowedUserIds = 'aaaaaaaa-1111-2222-3333-444444444444, BBBBBBBB-5555-6666-7777-888888888888';

    test('Nur freigeschaltete Benutzer sehen den Import', () {
      expect(isMoneybookImportEnabled('aaaaaaaa-1111-2222-3333-444444444444', allowedUserIds: allowedUserIds), isTrue);
      expect(isMoneybookImportEnabled('bbbbbbbb-5555-6666-7777-888888888888', allowedUserIds: allowedUserIds), isTrue);
      expect(isMoneybookImportEnabled('cccccccc-0000-0000-0000-000000000000', allowedUserIds: allowedUserIds), isFalse);
      expect(isMoneybookImportEnabled(null, allowedUserIds: allowedUserIds), isFalse);
    });

    test('Ohne konfigurierte Ids ist der Import ausgeblendet', () {
      expect(isMoneybookImportEnabled('aaaaaaaa-1111-2222-3333-444444444444', allowedUserIds: ''), isFalse);
    });
  });
}
