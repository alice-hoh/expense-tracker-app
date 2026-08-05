import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/category.dart';
import '../models/transaction.dart';

enum DateFilter { today, thisWeek, thisMonth, last3Months, thisYear, all, custom }

class TransactionProvider extends ChangeNotifier {
  static const _kTxKey = 'transactions_v1';
  static const _kCatKey = 'categories_v1';
  static const _kThemeKey = 'theme_mode_v1';
  static const _kCurrencyKey = 'currency_symbol_v1';
  static const _uuid = Uuid();

  List<ExpenseTransaction> _transactions = [];
  List<ExpenseCategory> _categories = [];
  ThemeMode _themeMode = ThemeMode.system;
  String _currencySymbol = '\$';
  bool _isLoaded = false;

  DateFilter _activeFilter = DateFilter.thisMonth;
  DateTimeRange? _customRange;
  String _searchQuery = '';
  String? _categoryFilterId;

  bool get isLoaded => _isLoaded;
  List<ExpenseTransaction> get allTransactions => List.unmodifiable(_transactions);
  List<ExpenseCategory> get categories => List.unmodifiable(_categories);
  ThemeMode get themeMode => _themeMode;
  String get currencySymbol => _currencySymbol;
  DateFilter get activeFilter => _activeFilter;
  DateTimeRange? get customRange => _customRange;
  String get searchQuery => _searchQuery;
  String? get categoryFilterId => _categoryFilterId;

  List<ExpenseCategory> get expenseCategories =>
      _categories.where((c) => c.type == TxType.expense).toList();
  List<ExpenseCategory> get incomeCategories =>
      _categories.where((c) => c.type == TxType.income).toList();

  // ---------------------------------------------------------------------
  // Persistence
  // ---------------------------------------------------------------------
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();

    final txRaw = prefs.getString(_kTxKey);
    if (txRaw != null) {
      final list = jsonDecode(txRaw) as List;
      _transactions = list
          .map((e) => ExpenseTransaction.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      _transactions = _seedTransactions();
    }

    final catRaw = prefs.getString(_kCatKey);
    if (catRaw != null) {
      final list = jsonDecode(catRaw) as List;
      _categories = list
          .map((e) => ExpenseCategory.fromJson(e as Map<String, dynamic>))
          .toList();
    } else {
      _categories = defaultCategories();
    }

    final themeRaw = prefs.getString(_kThemeKey);
    _themeMode = ThemeMode.values.firstWhere(
      (m) => m.name == themeRaw,
      orElse: () => ThemeMode.system,
    );

    _currencySymbol = prefs.getString(_kCurrencyKey) ?? '\$';

    _isLoaded = true;
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
        _kTxKey, jsonEncode(_transactions.map((t) => t.toJson()).toList()));
    await prefs.setString(
        _kCatKey, jsonEncode(_categories.map((c) => c.toJson()).toList()));
    await prefs.setString(_kThemeKey, _themeMode.name);
    await prefs.setString(_kCurrencyKey, _currencySymbol);
  }

  // ---------------------------------------------------------------------
  // Seed data so the app looks alive on first run / in a demo
  // ---------------------------------------------------------------------
  List<ExpenseTransaction> _seedTransactions() {
    final now = DateTime.now();
    DateTime d(int daysAgo) => now.subtract(Duration(days: daysAgo));
    return [
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'Monthly Salary',
          amount: 4200,
          categoryId: 'c_salary',
          date: d(3),
          type: TxType.income,
          paymentMethod: PaymentMethod.bankTransfer),
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'Whole Foods',
          amount: 68.40,
          categoryId: 'c_groceries',
          date: d(1),
          type: TxType.expense,
          paymentMethod: PaymentMethod.card),
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'Uber to airport',
          amount: 34.20,
          categoryId: 'c_transport',
          date: d(2),
          type: TxType.expense,
          paymentMethod: PaymentMethod.eWallet),
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'Netflix subscription',
          amount: 15.99,
          categoryId: 'c_entertainment',
          date: d(4),
          type: TxType.expense,
          paymentMethod: PaymentMethod.card,
          isRecurring: true),
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'Blue Bottle Coffee',
          amount: 6.50,
          categoryId: 'c_coffee',
          date: d(0),
          type: TxType.expense,
          paymentMethod: PaymentMethod.cash),
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'Freelance web project',
          amount: 650,
          categoryId: 'c_freelance',
          date: d(6),
          type: TxType.income,
          paymentMethod: PaymentMethod.bankTransfer),
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'Electric bill',
          amount: 92.10,
          categoryId: 'c_bills',
          date: d(8),
          type: TxType.expense,
          paymentMethod: PaymentMethod.bankTransfer,
          isRecurring: true),
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'New running shoes',
          amount: 89.99,
          categoryId: 'c_shopping',
          date: d(10),
          type: TxType.expense,
          paymentMethod: PaymentMethod.card),
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'Gym membership',
          amount: 45,
          categoryId: 'c_health',
          date: d(12),
          type: TxType.expense,
          paymentMethod: PaymentMethod.card,
          isRecurring: true),
      ExpenseTransaction(
          id: _uuid.v4(),
          title: 'Udemy course',
          amount: 19.99,
          categoryId: 'c_education',
          date: d(15),
          type: TxType.expense,
          paymentMethod: PaymentMethod.card),
    ];
  }

  // ---------------------------------------------------------------------
  // CRUD
  // ---------------------------------------------------------------------
  Future<void> addTransaction({
    required String title,
    required double amount,
    required String categoryId,
    required DateTime date,
    required TxType type,
    String? note,
    PaymentMethod paymentMethod = PaymentMethod.cash,
    bool isRecurring = false,
  }) async {
    _transactions.insert(
      0,
      ExpenseTransaction(
        id: _uuid.v4(),
        title: title,
        amount: amount,
        categoryId: categoryId,
        date: date,
        type: type,
        note: note,
        paymentMethod: paymentMethod,
        isRecurring: isRecurring,
      ),
    );
    _sortTransactions();
    notifyListeners();
    await _persist();
  }

  Future<void> updateTransaction(ExpenseTransaction updated) async {
    final index = _transactions.indexWhere((t) => t.id == updated.id);
    if (index != -1) {
      _transactions[index] = updated;
      _sortTransactions();
      notifyListeners();
      await _persist();
    }
  }

  Future<void> deleteTransaction(String id) async {
    _transactions.removeWhere((t) => t.id == id);
    notifyListeners();
    await _persist();
  }

  void _sortTransactions() {
    _transactions.sort((a, b) => b.date.compareTo(a.date));
  }

  // ---------------------------------------------------------------------
  // Categories & budgets
  // ---------------------------------------------------------------------
  Future<void> addCategory(ExpenseCategory category) async {
    _categories.add(category);
    notifyListeners();
    await _persist();
  }

  Future<void> updateCategoryBudget(String categoryId, double budget) async {
    final index = _categories.indexWhere((c) => c.id == categoryId);
    if (index != -1) {
      _categories[index] = _categories[index].copyWith(monthlyBudget: budget);
      notifyListeners();
      await _persist();
    }
  }

  Future<void> deleteCategory(String categoryId) async {
    _categories.removeWhere((c) => c.id == categoryId);
    _transactions.removeWhere((t) => t.categoryId == categoryId);
    notifyListeners();
    await _persist();
  }

  ExpenseCategory categoryById(String id) {
    return _categories.firstWhere(
      (c) => c.id == id,
      orElse: () => defaultCategories().last,
    );
  }

  // ---------------------------------------------------------------------
  // Settings
  // ---------------------------------------------------------------------
  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    notifyListeners();
    await _persist();
  }

  Future<void> setCurrencySymbol(String symbol) async {
    _currencySymbol = symbol;
    notifyListeners();
    await _persist();
  }

  // ---------------------------------------------------------------------
  // Filtering
  // ---------------------------------------------------------------------
  void setDateFilter(DateFilter filter, {DateTimeRange? range}) {
    _activeFilter = filter;
    _customRange = range;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setCategoryFilter(String? categoryId) {
    _categoryFilterId = categoryId;
    notifyListeners();
  }

  DateTimeRange _rangeForFilter() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    switch (_activeFilter) {
      case DateFilter.today:
        return DateTimeRange(start: today, end: today.add(const Duration(days: 1)));
      case DateFilter.thisWeek:
        final start = today.subtract(Duration(days: today.weekday - 1));
        return DateTimeRange(start: start, end: start.add(const Duration(days: 7)));
      case DateFilter.thisMonth:
        final start = DateTime(now.year, now.month, 1);
        final end = DateTime(now.year, now.month + 1, 1);
        return DateTimeRange(start: start, end: end);
      case DateFilter.last3Months:
        final start = DateTime(now.year, now.month - 2, 1);
        final end = DateTime(now.year, now.month + 1, 1);
        return DateTimeRange(start: start, end: end);
      case DateFilter.thisYear:
        return DateTimeRange(start: DateTime(now.year, 1, 1), end: DateTime(now.year + 1, 1, 1));
      case DateFilter.all:
        return DateTimeRange(start: DateTime(2000), end: DateTime(2100));
      case DateFilter.custom:
        return _customRange ??
            DateTimeRange(start: DateTime(now.year, now.month, 1), end: today.add(const Duration(days: 1)));
    }
  }

  /// Transactions after applying the active date range, search, and category filters.
  List<ExpenseTransaction> get filteredTransactions {
    final range = _rangeForFilter();
    return _transactions.where((t) {
      final inRange = !t.date.isBefore(range.start) && t.date.isBefore(range.end);
      final matchesQuery = _searchQuery.isEmpty ||
          t.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          (t.note?.toLowerCase().contains(_searchQuery.toLowerCase()) ?? false);
      final matchesCategory = _categoryFilterId == null || t.categoryId == _categoryFilterId;
      return inRange && matchesQuery && matchesCategory;
    }).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
  }

  // ---------------------------------------------------------------------
  // Analytics
  // ---------------------------------------------------------------------
  double get totalIncome => filteredTransactions
      .where((t) => t.type == TxType.income)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get totalExpense => filteredTransactions
      .where((t) => t.type == TxType.expense)
      .fold(0.0, (sum, t) => sum + t.amount);

  double get netBalance =>
      _transactions.fold(0.0, (sum, t) => sum + (t.type == TxType.income ? t.amount : -t.amount));

  double get savingsRate {
    if (totalIncome == 0) return 0;
    return ((totalIncome - totalExpense) / totalIncome).clamp(-1.0, 1.0);
  }

  /// Sum of expenses grouped by category id, for the active filter window.
  Map<String, double> get expenseByCategory {
    final map = <String, double>{};
    for (final t in filteredTransactions.where((t) => t.type == TxType.expense)) {
      map[t.categoryId] = (map[t.categoryId] ?? 0) + t.amount;
    }
    return map;
  }

  /// Daily net totals for the last [days] days, oldest first — used for the trend chart.
  List<MapEntry<DateTime, double>> dailyTrend(int days) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final result = <MapEntry<DateTime, double>>[];
    for (int i = days - 1; i >= 0; i--) {
      final day = today.subtract(Duration(days: i));
      final dayTotal = _transactions.where((t) {
        final d = DateTime(t.date.year, t.date.month, t.date.day);
        return d == day && t.type == TxType.expense;
      }).fold(0.0, (sum, t) => sum + t.amount);
      result.add(MapEntry(day, dayTotal));
    }
    return result;
  }

  /// Monthly totals (income vs expense) for the last [months] months.
  List<MonthlySummary> monthlyTrend(int months) {
    final now = DateTime.now();
    final result = <MonthlySummary>[];
    for (int i = months - 1; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final nextMonth = DateTime(now.year, now.month - i + 1, 1);
      final txs = _transactions.where((t) => !t.date.isBefore(month) && t.date.isBefore(nextMonth));
      final income = txs.where((t) => t.type == TxType.income).fold(0.0, (s, t) => s + t.amount);
      final expense = txs.where((t) => t.type == TxType.expense).fold(0.0, (s, t) => s + t.amount);
      result.add(MonthlySummary(month: month, income: income, expense: expense));
    }
    return result;
  }

  /// Budget usage percentage (0-1+) per expense category for the current month.
  double budgetProgress(ExpenseCategory category) {
    if (category.monthlyBudget == null || category.monthlyBudget == 0) return 0;
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);
    final spent = _transactions
        .where((t) =>
            t.categoryId == category.id &&
            t.type == TxType.expense &&
            !t.date.isBefore(start) &&
            t.date.isBefore(end))
        .fold(0.0, (sum, t) => sum + t.amount);
    return spent / category.monthlyBudget!;
  }

  double categorySpentThisMonth(String categoryId) {
    final now = DateTime.now();
    final start = DateTime(now.year, now.month, 1);
    final end = DateTime(now.year, now.month + 1, 1);
    return _transactions
        .where((t) =>
            t.categoryId == categoryId &&
            t.type == TxType.expense &&
            !t.date.isBefore(start) &&
            t.date.isBefore(end))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  ExpenseCategory? get topSpendingCategory {
    final map = expenseByCategory;
    if (map.isEmpty) return null;
    final topId = map.entries.reduce((a, b) => a.value > b.value ? a : b).key;
    return categoryById(topId);
  }
}

class MonthlySummary {
  final DateTime month;
  final double income;
  final double expense;
  const MonthlySummary({required this.month, required this.income, required this.expense});
}
