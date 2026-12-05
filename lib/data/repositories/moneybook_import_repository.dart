import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/utils/date_helper.dart';
import '../enums/goal_state_type.dart';
import '../helper_models/account_balance_update.dart';
import '../helper_models/existing_import_data.dart';
import '../helper_models/moneybook_import_plan.dart';

// Speichert die aus einer Moneybook-Sicherung umgewandelten Daten in Supabase.
class MoneybookImportRepository {
  // Supabase liefert pro Anfrage höchstens 1000 Zeilen.
  static const int _pageSize = 1000;
  static const int _insertChunkSize = 500;
  // Ids werden beim Löschen in der URL übertragen, daher kleinere Pakete.
  static const int _deleteChunkSize = 100;

  // Id des angemeldeten Benutzers, z.B. um zu prüfen, ob der Import für ihn freigeschaltet ist.
  String? loadCurrentUserId() => Supabase.instance.client.auth.currentUser?.id;

  Future<ExistingImportData> loadExistingData() async {
    final SupabaseClient supabase = Supabase.instance.client;
    final String userId = supabase.auth.currentUser!.id;

    return ExistingImportData.fromRows(
      accountRows: await _loadAllRows(supabase, 'accounts', 'id, name, balance', userId),
      categoryRows: await _loadAllRows(supabase, 'categories', 'id, category_name, category_type', userId),
      activeGoalRows: await _loadAllRows(supabase, 'goals', 'id, goal_name', userId, activeGoalsOnly: true),
      budgetRows: await _loadAllRows(supabase, 'budgets', 'category_id', userId),
    );
  }

  // Speichert alle Datensätze des Plans. Schlägt ein Schritt fehl, werden die bereits gespeicherten
  // Datensätze wieder gelöscht und geänderte Kontostände zurückgesetzt, damit kein halber Import zurückbleibt.
  Future<void> importPlan(MoneybookImportPlan plan) async {
    final SupabaseClient supabase = Supabase.instance.client;
    final String userId = supabase.auth.currentUser!.id;
    final Map<String, List<String>> insertedIds = {};
    // Konto-Id -> Kontostand vor dem Überschreiben, um ihn bei einem Fehler wiederherzustellen.
    final Map<String, double> overwrittenBalances = {};

    // Reihenfolge wegen der Fremdschlüssel: erst Konten, Kategorien und Ziele, dann Budgets und Buchungen.
    // Die Kontostände vorhandener Konten werden vor dem Speichern der Buchungen überschrieben. So bucht die
    // stündliche Funktion execute_pending_bookings noch keine importierten Buchungen auf diese Konten,
    // während ihre Kontostände geändert werden.
    try {
      await _insertRows(
        supabase,
        'accounts',
        plan.newAccounts.map((account) => {...account.toMap(), 'id': account.id, 'user_id': userId}).toList(),
        insertedIds,
      );
      await _insertRows(
        supabase,
        'categories',
        plan.newCategories.map((category) => {...category.toMap(), 'id': category.id, 'user_id': userId}).toList(),
        insertedIds,
      );
      await _insertRows(
        supabase,
        'goals',
        plan.newGoals
            .map((goal) => {
                  ...goal.toMap(),
                  'id': goal.id,
                  'user_id': userId,
                  'start_date': toDateOnlyString(goal.startDate),
                  'end_date': toDateOnlyString(goal.endDate),
                })
            .toList(),
        insertedIds,
      );
      for (final AccountBalanceUpdate balanceUpdate in plan.accountBalanceUpdates) {
        final double previousBalance = await _loadAccountBalance(supabase, userId, balanceUpdate.accountId);
        // Vor dem Überschreiben merken, damit auch eine nicht bestätigte Änderung wiederhergestellt wird.
        overwrittenBalances.putIfAbsent(balanceUpdate.accountId, () => previousBalance);
        await _updateAccountBalance(supabase, userId, balanceUpdate.accountId, balanceUpdate.newBalance);
      }
      await _insertRows(
        supabase,
        'budgets',
        plan.budgets
            .map((budget) => {
                  ...budget.toMap(),
                  'id': budget.id,
                  'user_id': userId,
                  'budget_date': toDateOnlyString(budget.budgetDate!),
                })
            .toList(),
        insertedIds,
      );
      await _insertRows(
        supabase,
        'bookings',
        plan.bookings.map((booking) => {...booking.toMap(), 'id': booking.id, 'user_id': userId}).toList(),
        insertedIds,
      );
    } catch (e) {
      await _restoreBalances(supabase, userId, overwrittenBalances);
      await _deleteInsertedRows(supabase, userId, insertedIds);
      rethrow;
    }
  }

  Future<double> _loadAccountBalance(SupabaseClient supabase, String userId, String accountId) async {
    final Map<String, dynamic> account = await supabase.from('accounts').select('balance').eq('id', accountId).eq('user_id', userId).single();
    return (account['balance'] as num).toDouble();
  }

  Future<void> _updateAccountBalance(SupabaseClient supabase, String userId, String accountId, double balance) async {
    await supabase.from('accounts').update({'balance': balance}).eq('id', accountId).eq('user_id', userId);
  }

  Future<void> _restoreBalances(SupabaseClient supabase, String userId, Map<String, double> overwrittenBalances) async {
    for (final MapEntry<String, double> entry in overwrittenBalances.entries) {
      try {
        await _updateAccountBalance(supabase, userId, entry.key, entry.value);
      } catch (_) {
        // Wiederherstellen ist nur ein Versuch, der ursprüngliche Fehler wird trotzdem weitergegeben.
      }
    }
  }

  Future<List<Map<String, dynamic>>> _loadAllRows(
    SupabaseClient supabase,
    String table,
    String columns,
    String userId, {
    bool activeGoalsOnly = false,
  }) async {
    final List<Map<String, dynamic>> rows = [];
    int from = 0;
    while (true) {
      var query = supabase.from(table).select(columns).eq('user_id', userId);
      if (activeGoalsOnly) {
        query = query.eq('goal_state', GoalStateType.active.name);
      }
      final List<Map<String, dynamic>> page = await query.order('id').range(from, from + _pageSize - 1);
      rows.addAll(page);
      if (page.length < _pageSize) {
        return rows;
      }
      from += _pageSize;
    }
  }

  Future<void> _insertRows(
    SupabaseClient supabase,
    String table,
    List<Map<String, dynamic>> rows,
    Map<String, List<String>> insertedIds,
  ) async {
    for (int start = 0; start < rows.length; start += _insertChunkSize) {
      final int end = start + _insertChunkSize < rows.length ? start + _insertChunkSize : rows.length;
      final List<Map<String, dynamic>> chunk = rows.sublist(start, end);
      await supabase.from(table).insert(chunk);
      insertedIds.putIfAbsent(table, () => []).addAll(chunk.map((row) => row['id'] as String));
    }
  }

  // Löscht in umgekehrter Reihenfolge, damit keine Fremdschlüssel verletzt werden.
  Future<void> _deleteInsertedRows(SupabaseClient supabase, String userId, Map<String, List<String>> insertedIds) async {
    for (final String table in const ['bookings', 'budgets', 'goals', 'categories', 'accounts']) {
      final List<String> ids = insertedIds[table] ?? const [];
      for (int start = 0; start < ids.length; start += _deleteChunkSize) {
        final int end = start + _deleteChunkSize < ids.length ? start + _deleteChunkSize : ids.length;
        try {
          await supabase.from(table).delete().inFilter('id', ids.sublist(start, end)).eq('user_id', userId);
        } catch (_) {
          // Aufräumen ist nur ein Versuch, der ursprüngliche Fehler wird trotzdem weitergegeben.
        }
      }
    }
  }
}
