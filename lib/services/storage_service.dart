import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/ledger_transaction.dart';
import '../models/recurring_transaction.dart';
import '../models/savings_goal.dart';

class StorageService {
  static const String _transactionsKey = 'pocket_ledger_transactions_v1';
  static const String _budgetKey = 'pocket_ledger_budget_v1';
  static const String _darkModeKey = 'pocket_ledger_dark_mode_v1';
  static const String _goalsKey = 'pocket_ledger_goals_v2';
  static const String _recurringKey = 'pocket_ledger_recurring_v2';
  static const String _currencyKey = 'pocket_ledger_currency_v2';

  Future<List<T>> _loadList<T>(String key, T Function(Map<String, dynamic>) fromJson) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    final String? raw = preferences.getString(key);
    if (raw == null || raw.isEmpty) return <T>[];
    try {
      final List<dynamic> decoded = jsonDecode(raw) as List<dynamic>;
      return decoded.map((dynamic item) => fromJson(Map<String, dynamic>.from(item as Map<dynamic, dynamic>))).toList();
    } catch (_) {
      return <T>[];
    }
  }

  Future<void> _saveList(String key, List<Map<String, dynamic>> values) async {
    final SharedPreferences preferences = await SharedPreferences.getInstance();
    await preferences.setString(key, jsonEncode(values));
  }

  Future<List<LedgerTransaction>> loadTransactions() => _loadList(_transactionsKey, LedgerTransaction.fromJson);
  Future<void> saveTransactions(List<LedgerTransaction> items) => _saveList(_transactionsKey, items.map((item) => item.toJson()).toList());
  Future<List<SavingsGoal>> loadGoals() => _loadList(_goalsKey, SavingsGoal.fromJson);
  Future<void> saveGoals(List<SavingsGoal> items) => _saveList(_goalsKey, items.map((item) => item.toJson()).toList());
  Future<List<RecurringTransaction>> loadRecurring() => _loadList(_recurringKey, RecurringTransaction.fromJson);
  Future<void> saveRecurring(List<RecurringTransaction> items) => _saveList(_recurringKey, items.map((item) => item.toJson()).toList());

  Future<double> loadBudget() async => (await SharedPreferences.getInstance()).getDouble(_budgetKey) ?? 1200;
  Future<void> saveBudget(double budget) async => (await SharedPreferences.getInstance()).setDouble(_budgetKey, budget);
  Future<bool> loadDarkMode() async => (await SharedPreferences.getInstance()).getBool(_darkModeKey) ?? false;
  Future<void> saveDarkMode(bool enabled) async => (await SharedPreferences.getInstance()).setBool(_darkModeKey, enabled);
  Future<String> loadCurrency() async => (await SharedPreferences.getInstance()).getString(_currencyKey) ?? 'USD';
  Future<void> saveCurrency(String currency) async => (await SharedPreferences.getInstance()).setString(_currencyKey, currency);
}
