import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../models/ledger_transaction.dart';
import '../models/recurring_transaction.dart';
import '../models/savings_goal.dart';
import 'storage_service.dart';

class LedgerController extends ChangeNotifier {
  LedgerController(this._storage);

  final StorageService _storage;
  final List<LedgerTransaction> _transactions = <LedgerTransaction>[];
  final List<SavingsGoal> _goals = <SavingsGoal>[];
  final List<RecurringTransaction> _recurring = <RecurringTransaction>[];

  bool _isLoading = true;
  bool _darkMode = false;
  double _monthlyBudget = 1200;
  String _currencyCode = 'USD';

  bool get isLoading => _isLoading;
  bool get darkMode => _darkMode;
  double get monthlyBudget => _monthlyBudget;
  String get currencyCode => _currencyCode;
  List<LedgerTransaction> get transactions => List.unmodifiable(_transactions);
  List<SavingsGoal> get goals => List.unmodifiable(_goals);
  List<RecurringTransaction> get recurring => List.unmodifiable(_recurring);

  String get currencySymbol => const <String, String>{
        'USD': r'$', 'EUR': '€', 'GBP': '£', 'NGN': '₦',
      }[_currencyCode] ?? r'$';

  String money(double amount, {int decimalDigits = 2}) =>
      NumberFormat.currency(symbol: currencySymbol, decimalDigits: decimalDigits).format(amount);

  Future<void> initialize() async {
    _transactions
      ..clear()
      ..addAll(await _storage.loadTransactions());
    _goals
      ..clear()
      ..addAll(await _storage.loadGoals());
    _recurring
      ..clear()
      ..addAll(await _storage.loadRecurring());
    _monthlyBudget = await _storage.loadBudget();
    _darkMode = await _storage.loadDarkMode();
    _currencyCode = await _storage.loadCurrency();
    await _generateDueRecurring();
    _isLoading = false;
    notifyListeners();
  }

  List<LedgerTransaction> transactionsForMonth(DateTime month) {
    final List<LedgerTransaction> result = _transactions.where((item) =>
        item.date.year == month.year && item.date.month == month.month).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return result;
  }

  double incomeForMonth(DateTime month) => transactionsForMonth(month)
      .where((item) => item.type == TransactionType.income)
      .fold(0, (sum, item) => sum + item.amount);

  double expenseForMonth(DateTime month) => transactionsForMonth(month)
      .where((item) => item.type == TransactionType.expense)
      .fold(0, (sum, item) => sum + item.amount);

  double get totalBalance => _transactions.fold(0, (sum, item) =>
      sum + (item.type == TransactionType.income ? item.amount : -item.amount));

  Map<String, double> expensesByCategory(DateTime month) {
    final Map<String, double> result = <String, double>{};
    for (final LedgerTransaction item in transactionsForMonth(month)) {
      if (item.type == TransactionType.expense) {
        result[item.category] = (result[item.category] ?? 0) + item.amount;
      }
    }
    return result;
  }

  LedgerTransaction? largestExpenseForMonth(DateTime month) {
    final List<LedgerTransaction> expenses = transactionsForMonth(month)
        .where((item) => item.type == TransactionType.expense).toList();
    if (expenses.isEmpty) return null;
    expenses.sort((a, b) => b.amount.compareTo(a.amount));
    return expenses.first;
  }

  double averageDailySpend(DateTime month) {
    final double total = expenseForMonth(month);
    final int days = month.year == DateTime.now().year && month.month == DateTime.now().month
        ? max(1, DateTime.now().day)
        : DateTime(month.year, month.month + 1, 0).day;
    return total / days;
  }

  Future<void> saveTransaction(LedgerTransaction transaction) async {
    final int index = _transactions.indexWhere((item) => item.id == transaction.id);
    if (index >= 0) {
      _transactions[index] = transaction;
    } else {
      _transactions.add(transaction);
    }
    await _persistTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((item) => item.id == id);
    await _persistTransactions();
  }

  Future<void> saveGoal(SavingsGoal goal) async {
    final int index = _goals.indexWhere((item) => item.id == goal.id);
    if (index >= 0) {
      _goals[index] = goal;
    } else {
      _goals.add(goal);
    }
    await _storage.saveGoals(_goals);
    notifyListeners();
  }

  Future<void> contributeToGoal(String id, double amount) async {
    final int index = _goals.indexWhere((item) => item.id == id);
    if (index < 0 || amount <= 0) return;
    _goals[index] = _goals[index].copyWith(savedAmount: _goals[index].savedAmount + amount);
    await _storage.saveGoals(_goals);
    notifyListeners();
  }

  Future<void> deleteGoal(String id) async {
    _goals.removeWhere((item) => item.id == id);
    await _storage.saveGoals(_goals);
    notifyListeners();
  }

  Future<void> saveRecurring(RecurringTransaction item) async {
    final int index = _recurring.indexWhere((entry) => entry.id == item.id);
    if (index >= 0) {
      _recurring[index] = item;
    } else {
      _recurring.add(item);
    }
    await _storage.saveRecurring(_recurring);
    notifyListeners();
  }

  Future<void> toggleRecurring(String id, bool enabled) async {
    final int index = _recurring.indexWhere((item) => item.id == id);
    if (index < 0) return;
    _recurring[index] = _recurring[index].copyWith(enabled: enabled);
    await _storage.saveRecurring(_recurring);
    notifyListeners();
  }

  Future<void> deleteRecurring(String id) async {
    _recurring.removeWhere((item) => item.id == id);
    await _storage.saveRecurring(_recurring);
    notifyListeners();
  }

  DateTime _nextDate(DateTime date, RecurrenceFrequency frequency) {
    switch (frequency) {
      case RecurrenceFrequency.weekly:
        return date.add(const Duration(days: 7));
      case RecurrenceFrequency.monthly:
        return DateTime(date.year, date.month + 1, min(date.day, DateTime(date.year, date.month + 2, 0).day));
      case RecurrenceFrequency.yearly:
        return DateTime(date.year + 1, date.month, date.day);
    }
  }

  Future<void> _generateDueRecurring() async {
    final DateTime today = DateTime.now();
    bool changedTransactions = false;
    bool changedRecurring = false;
    for (int i = 0; i < _recurring.length; i++) {
      RecurringTransaction template = _recurring[i];
      if (!template.enabled) continue;
      while (!template.nextDueDate.isAfter(today)) {
        _transactions.add(LedgerTransaction(
          id: 'rec-${template.id}-${template.nextDueDate.millisecondsSinceEpoch}',
          title: template.title,
          amount: template.amount,
          category: template.category,
          date: template.nextDueDate,
          type: template.type,
          note: template.note.isEmpty ? 'Generated from recurring transaction' : template.note,
        ));
        template = template.copyWith(nextDueDate: _nextDate(template.nextDueDate, template.frequency));
        changedTransactions = true;
        changedRecurring = true;
      }
      _recurring[i] = template;
    }
    if (changedTransactions) await _storage.saveTransactions(_transactions);
    if (changedRecurring) await _storage.saveRecurring(_recurring);
  }

  Future<void> setBudget(double budget) async {
    _monthlyBudget = budget;
    await _storage.saveBudget(budget);
    notifyListeners();
  }

  Future<void> setDarkMode(bool enabled) async {
    _darkMode = enabled;
    await _storage.saveDarkMode(enabled);
    notifyListeners();
  }

  Future<void> setCurrency(String code) async {
    _currencyCode = code;
    await _storage.saveCurrency(code);
    notifyListeners();
  }

  String exportCsv() {
    final StringBuffer output = StringBuffer('Date,Type,Title,Category,Amount,Currency,Note\n');
    final List<LedgerTransaction> ordered = List<LedgerTransaction>.from(_transactions)..sort((a, b) => b.date.compareTo(a.date));
    String escape(String value) => '"${value.replaceAll('"', '""')}"';
    for (final LedgerTransaction item in ordered) {
      output.writeln(<String>[
        item.date.toIso8601String().split('T').first,
        item.type.name,
        escape(item.title),
        escape(item.category),
        item.amount.toStringAsFixed(2),
        _currencyCode,
        escape(item.note),
      ].join(','));
    }
    return output.toString();
  }

  Future<void> loadSampleData() async {
    if (_transactions.isNotEmpty || _goals.isNotEmpty || _recurring.isNotEmpty) return;
    final DateTime now = DateTime.now();
    final Random random = Random();
    _transactions.addAll(<LedgerTransaction>[
      LedgerTransaction(id: 'sample-${random.nextInt(999999)}-1', title: 'Monthly salary', amount: 3200, category: 'Salary', date: DateTime(now.year, now.month, 1), type: TransactionType.income, note: 'Primary income'),
      LedgerTransaction(id: 'sample-${random.nextInt(999999)}-2', title: 'Groceries', amount: 86.40, category: 'Food', date: now.subtract(const Duration(days: 1)), type: TransactionType.expense),
      LedgerTransaction(id: 'sample-${random.nextInt(999999)}-3', title: 'Train pass', amount: 49, category: 'Transport', date: now.subtract(const Duration(days: 2)), type: TransactionType.expense),
      LedgerTransaction(id: 'sample-${random.nextInt(999999)}-4', title: 'Internet subscription', amount: 35, category: 'Bills', date: now.subtract(const Duration(days: 4)), type: TransactionType.expense),
      LedgerTransaction(id: 'sample-${random.nextInt(999999)}-5', title: 'Freelance project', amount: 450, category: 'Freelance', date: now.subtract(const Duration(days: 6)), type: TransactionType.income),
      for (int offset = 1; offset <= 5; offset++) ...<LedgerTransaction>[
        LedgerTransaction(id: 'sample-${random.nextInt(999999)}-income-$offset', title: 'Monthly salary', amount: 3200, category: 'Salary', date: DateTime(now.year, now.month - offset, 1), type: TransactionType.income),
        LedgerTransaction(id: 'sample-${random.nextInt(999999)}-rent-$offset', title: 'Rent', amount: (720 + offset * 8).toDouble(), category: 'Bills', date: DateTime(now.year, now.month - offset, 3), type: TransactionType.expense),
        LedgerTransaction(id: 'sample-${random.nextInt(999999)}-food-$offset', title: 'Groceries', amount: (145 + offset * 11).toDouble(), category: 'Food', date: DateTime(now.year, now.month - offset, 8), type: TransactionType.expense),
        LedgerTransaction(id: 'sample-${random.nextInt(999999)}-travel-$offset', title: 'Transport', amount: (58 + offset * 6).toDouble(), category: 'Transport', date: DateTime(now.year, now.month - offset, 14), type: TransactionType.expense),
        LedgerTransaction(id: 'sample-${random.nextInt(999999)}-fun-$offset', title: 'Weekend activity', amount: (42 + offset * 9).toDouble(), category: 'Entertainment', date: DateTime(now.year, now.month - offset, 21), type: TransactionType.expense),
      ],
    ]);
    _goals.addAll(<SavingsGoal>[
      SavingsGoal(id: 'goal-emergency', title: 'Emergency Fund', targetAmount: 3000, savedAmount: 1200, category: 'Emergency', createdAt: now),
      SavingsGoal(id: 'goal-laptop', title: 'New Laptop', targetAmount: 1800, savedAmount: 650, category: 'Technology', createdAt: now),
    ]);
    _recurring.addAll(<RecurringTransaction>[
      RecurringTransaction(id: 'rec-salary', title: 'Monthly salary', amount: 3200, category: 'Salary', type: TransactionType.income, frequency: RecurrenceFrequency.monthly, nextDueDate: DateTime(now.year, now.month + 1, 1)),
      RecurringTransaction(id: 'rec-internet', title: 'Internet subscription', amount: 35, category: 'Bills', type: TransactionType.expense, frequency: RecurrenceFrequency.monthly, nextDueDate: DateTime(now.year, now.month + 1, 4)),
    ]);
    await _storage.saveTransactions(_transactions);
    await _storage.saveGoals(_goals);
    await _storage.saveRecurring(_recurring);
    notifyListeners();
  }

  Future<void> clearAll() async {
    _transactions.clear();
    _goals.clear();
    _recurring.clear();
    await _storage.saveTransactions(_transactions);
    await _storage.saveGoals(_goals);
    await _storage.saveRecurring(_recurring);
    notifyListeners();
  }

  Future<void> _persistTransactions() async {
    await _storage.saveTransactions(_transactions);
    notifyListeners();
  }
}
