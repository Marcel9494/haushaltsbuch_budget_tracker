import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../data/enums/period_of_time_type.dart';
import '../../data/enums/repetition_type.dart';

// Beispielausgabe: "1 Jahr, 2 Monate, 3 Wochen, 4 Tage\n(438 Tage)"
String formatDateDuration(DateTime startDate, DateTime endDate) {
  if (endDate.isBefore(startDate)) {
    return '';
  }

  final int totalDays = endDate.difference(startDate).inDays;

  int years = 0;
  int months = 0;

  DateTime tempDate = DateTime(startDate.year, startDate.month, startDate.day);

  // Jahre zählen
  while (DateTime(tempDate.year + 1, tempDate.month, tempDate.day).isBefore(endDate) ||
      DateTime(tempDate.year + 1, tempDate.month, tempDate.day).isAtSameMomentAs(endDate)) {
    years++;
    tempDate = DateTime(tempDate.year + 1, tempDate.month, tempDate.day);
  }

  // Monate zählen
  while (DateTime(tempDate.year, tempDate.month + 1, tempDate.day).isBefore(endDate) ||
      DateTime(tempDate.year, tempDate.month + 1, tempDate.day).isAtSameMomentAs(endDate)) {
    months++;
    tempDate = DateTime(tempDate.year, tempDate.month + 1, tempDate.day);
  }

  // Resttage
  int days = endDate.difference(tempDate).inDays;

  // Wochen extrahieren
  int weeks = days ~/ 7;
  days = days % 7;

  List<String> dateParts = [];

  if (years > 0) dateParts.add('$years Jahr${years > 1 ? 'e' : ''}');
  if (months > 0) dateParts.add('$months Monat${months > 1 ? 'e' : ''}');
  if (weeks > 0) dateParts.add('$weeks Woche${weeks > 1 ? 'n' : ''}');
  if (days > 0) dateParts.add('$days Tag${days > 1 ? 'e' : ''}');

  String mainDatePart = dateParts.isEmpty ? '0 Tage' : dateParts.join(', ');

  return '$mainDatePart\n($totalDays Tage)';
}

// Buchungsdaten sind reine Kalenderdaten ohne Uhrzeit und Zeitzone.
// Eine Buchung vom 01.03. bleibt damit in jeder Zeitzone (z.B. im Urlaub) am 01.03.

// Beispielausgabe: "2028-03-01"
String toDateOnlyString(DateTime date) {
  final String year = date.year.toString().padLeft(4, '0');
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

// "2028-03-01" (oder "2028-03-01T...") -> DateTime(2028, 3, 1) in lokaler Zeit, 00:00 Uhr
DateTime parseDateOnly(String value) {
  final DateTime parsedDate = DateTime.parse(value.substring(0, 10));
  return DateTime(parsedDate.year, parsedDate.month, parsedDate.day);
}

// Addiert Monate und begrenzt den Tag auf das Monatsende, z.B. 31.01. + 1 Monat = 28.02.
// anchorDay ist der ursprüngliche Tag der Serie, damit z.B. aus 28.02. wieder der 31.03. wird.
DateTime addMonthsClamped(DateTime date, int months, {int? anchorDay}) {
  final int day = anchorDay ?? date.day;
  final DateTime firstOfTargetMonth = DateTime(date.year, date.month + months, 1);
  final int lastDayOfTargetMonth = DateTime(firstOfTargetMonth.year, firstOfTargetMonth.month + 1, 0).day;
  return DateTime(firstOfTargetMonth.year, firstOfTargetMonth.month, day > lastDayOfTargetMonth ? lastDayOfTargetMonth : day);
}

bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

// Beispielausgabe: ["Januar", "Februar", ...]
List<String> getAllMonthNames(String locale) {
  List<String> monthNames = [];
  DateTime date = DateTime(DateTime.now().year, 1, 1);

  for (int i = 0; i < 12; i++) {
    String monthName = DateFormat.MMMM(locale).format(date);
    monthNames.add(monthName);
    date = DateTime(date.year, date.month + 1, 1);
  }
  return monthNames;
}

// Beispielausgabe: ["Jan", "Feb", ...]
List<String> getAllShortMonthNames(String locale) {
  List<String> shortMonthNames = [];
  DateTime date = DateTime(DateTime.now().year, 1, 1);

  for (int i = 0; i < 12; i++) {
    String monthName = DateFormat.MMM(locale).format(date);
    shortMonthNames.add(monthName);
    date = DateTime(date.year, date.month + 1, 1);
  }
  return shortMonthNames;
}

// Prüft, ob der Monat (Index 0 = Januar … 11 = Dezember) im ausgewählten Jahr der aktuelle Monat ist.
bool isCurrentMonth(int selectedYear, int monthIndex) {
  final DateTime now = DateTime.now();
  return selectedYear == now.year && monthIndex == now.month - 1;
}

// Prüft, ob das Datum im aktuellen Monat (monatliche Ansicht) bzw. im aktuellen Jahr (jährliche Ansicht) liegt.
bool isCurrentPeriod(DateTime date, PeriodOfTimeType periodOfTimeType) {
  final DateTime now = DateTime.now();
  if (periodOfTimeType == PeriodOfTimeType.yearly) {
    return date.year == now.year;
  }
  return date.year == now.year && date.month == now.month;
}

DateTime tryParseSelectedDate(String date) {
  try {
    // "Mo., 4.1.2027" -> "4.1.2027"
    final dateWithoutWeekday = date.replaceFirst(RegExp(r'^[^,]+,\s*'), '');

    final parsedDate = DateFormat('d.M.yyyy').parseStrict(dateWithoutWeekday);

    return DateTime.utc(
      parsedDate.year,
      parsedDate.month,
      parsedDate.day,
    );
  } catch (e) {
    return DateTime.now().toUtc();
  }
}

String setDateForRepetitionType(String currentDate, RepetitionType repetitionType, BuildContext context) {
  String dateString = '';
  final DateTime date = tryParseSelectedDate(currentDate);

  if (repetitionType == RepetitionType.noRepetition) {
    dateString = DateFormat.yMEd(Localizations.localeOf(context).toString()).format(date);
  } else if (repetitionType == RepetitionType.beginningOfMonth) {
    dateString = DateFormat.yMEd(Localizations.localeOf(context).toString()).format(DateTime(date.year, date.month + 1, 1));
  } else if (repetitionType == RepetitionType.endOfMonth) {
    dateString = DateFormat.yMEd(Localizations.localeOf(context).toString()).format(DateTime(date.year, date.month + 1, 0));
  } else if (repetitionType == RepetitionType.beginningOfYear) {
    dateString = DateFormat.yMEd(Localizations.localeOf(context).toString()).format(DateTime(date.year + 1, 1, 1));
  } else if (repetitionType == RepetitionType.endOfYear) {
    dateString = DateFormat.yMEd(Localizations.localeOf(context).toString()).format(DateTime(date.year, 12, 31));
  } else {
    dateString = DateFormat.yMEd(Localizations.localeOf(context).toString()).format(date);
  }
  return dateString;
}
