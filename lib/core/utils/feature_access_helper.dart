// Freischaltung von Funktionen, die nur bestimmte Benutzer sehen sollen.

// Benutzer-Ids (Supabase-uid), für die der Moneybook Import angezeigt wird. Mehrere Ids mit Komma trennen.
// Die Ids werden beim Starten bzw. Bauen der App übergeben, damit sie nicht im öffentlichen Repository stehen:
// flutter run --dart-define=MONEYBOOK_IMPORT_USER_IDS=<uid1>,<uid2>
// Ohne diesen Wert ist der Moneybook Import für alle Benutzer ausgeblendet.
const String moneybookImportUserIds = String.fromEnvironment('MONEYBOOK_IMPORT_USER_IDS');

bool isMoneybookImportEnabled(String? userId, {String allowedUserIds = moneybookImportUserIds}) {
  if (userId == null || userId.trim().isEmpty) {
    return false;
  }
  final String normalizedUserId = userId.trim().toLowerCase();
  return allowedUserIds.split(',').map((id) => id.trim().toLowerCase()).where((id) => id.isNotEmpty).contains(normalizedUserId);
}
