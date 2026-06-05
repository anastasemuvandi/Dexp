import 'dart:io';

import 'package:flutter/foundation.dart' hide Category;

import '../database/database_helper.dart';
import '../models/budget.dart';
import '../models/category.dart';
import '../models/expense.dart';

class ExpenseProvider extends ChangeNotifier {
  final _db = DatabaseHelper();

  List<Expense> _expenses = [];
  List<Category> _categories = [];
  List<Budget> _budgets = [];
  bool _loading = false;

  List<Expense> get expenses => _expenses;
  List<Category> get categories => _categories;
  List<Budget> get budgets => _budgets;
  bool get loading => _loading;

  // ── Init ─────────────────────────────────────────────────────────────────────

  Future<void> loadAll() async {
    _loading = true;
    notifyListeners();
    _expenses = await _db.getAllExpenses();
    _categories = await _db.getCategories();
    _loading = false;
    notifyListeners();
  }

  Future<void> loadBudgets(String month) async {
    _budgets = await _db.getBudgetsForMonth(month);
    notifyListeners();
  }

  // ── Expenses ──────────────────────────────────────────────────────────────────

  Future<void> addExpense(Expense expense) async {
    final id = await _db.insertExpense(expense);
    _expenses = [expense.copyWith(id: id), ..._expenses];
    notifyListeners();
  }

  Future<void> updateExpense(Expense expense) async {
    await _db.updateExpense(expense);
    final i = _expenses.indexWhere((e) => e.id == expense.id);
    if (i != -1) _expenses[i] = expense;
    notifyListeners();
  }

  Future<void> deleteExpense(int id) async {
    await _db.deleteExpense(id);
    _expenses.removeWhere((e) => e.id == id);
    notifyListeners();
  }

  // ── Categories ────────────────────────────────────────────────────────────────

  Future<void> addCategory(String name) async {
    final cat = Category(name: name, isCustom: true);
    final id = await _db.insertCategory(cat);
    _categories.add(cat.copyWith(id: id));
    notifyListeners();
  }

  Future<void> deleteCategory(int id) async {
    await _db.deleteCategory(id);
    _categories.removeWhere((c) => c.id == id);
    notifyListeners();
  }

  Category? categoryById(int id) {
    try {
      return _categories.firstWhere((c) => c.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── Budgets ───────────────────────────────────────────────────────────────────

  Future<void> upsertBudget(Budget budget) async {
    if (budget.id != null) {
      await _db.updateBudget(budget);
      final i = _budgets.indexWhere((b) => b.id == budget.id);
      if (i != -1) _budgets[i] = budget;
    } else {
      final id = await _db.insertBudget(budget);
      _budgets.add(budget.copyWith(id: id));
    }
    notifyListeners();
  }

  Future<void> deleteBudget(int id) async {
    await _db.deleteBudget(id);
    _budgets.removeWhere((b) => b.id == id);
    notifyListeners();
  }

  Budget? overallBudget(String month) {
    try {
      return _budgets.firstWhere((b) => b.month == month && b.categoryId == null);
    } catch (_) {
      return null;
    }
  }

  Budget? categoryBudget(String month, int categoryId) {
    try {
      return _budgets.firstWhere(
          (b) => b.month == month && b.categoryId == categoryId);
    } catch (_) {
      return null;
    }
  }

  // ── Analytics ─────────────────────────────────────────────────────────────────

  List<Expense> expensesInRange(DateTime from, DateTime to) {
    final start = DateTime(from.year, from.month, from.day);
    final end = DateTime(to.year, to.month, to.day, 23, 59, 59);
    return _expenses
        .where((e) => !e.date.isBefore(start) && !e.date.isAfter(end))
        .toList();
  }

  double totalFor(List<Expense> list) =>
      list.fold(0.0, (s, e) => s + e.amount);

  Map<int, double> categoryTotals(List<Expense> list) {
    final m = <int, double>{};
    for (final e in list) {
      m[e.categoryId] = (m[e.categoryId] ?? 0) + e.amount;
    }
    return m;
  }

  Map<int, int> categoryFrequencies(List<Expense> list) {
    final m = <int, int>{};
    for (final e in list) {
      m[e.categoryId] = (m[e.categoryId] ?? 0) + 1;
    }
    return m;
  }

  // ── Data management ────────────────────────────────────────────────────────────

  Future<void> clearAll() async {
    await _db.clearAllData();
    _expenses = [];
    _budgets = [];
    notifyListeners();
  }

  Future<File> exportCsv() => _db.exportToCsv();
}
