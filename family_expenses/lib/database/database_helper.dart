import 'dart:io';

import 'package:csv/csv.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/budget.dart';
import '../models/category.dart';
import '../models/expense.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._();

  Database? _db;

  Future<Database> get database async => _db ??= await _open();

  Future<Database> _open() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(dir.path, 'family_expenses.db');
    return openDatabase(path, version: 1, onCreate: _onCreate);
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id         INTEGER PRIMARY KEY AUTOINCREMENT,
        name       TEXT    NOT NULL UNIQUE,
        is_custom  INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE expenses (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        amount      REAL    NOT NULL,
        date        TEXT    NOT NULL,
        category_id INTEGER NOT NULL,
        note        TEXT,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_expenses_date ON expenses (date)');
    await db.execute('''
      CREATE TABLE budgets (
        id          INTEGER PRIMARY KEY AUTOINCREMENT,
        month       TEXT    NOT NULL,
        category_id INTEGER,
        amount      REAL    NOT NULL
      )
    ''');

    for (final name in [
      'Groceries',
      'Utilities',
      'Transport',
      'Dining',
      'Health',
      'Kids',
      'Other',
    ]) {
      await db.insert('categories', {'name': name, 'is_custom': 0});
    }
  }

  // ── Categories ──────────────────────────────────────────────────────────────

  Future<List<Category>> getCategories() async {
    final db = await database;
    final rows =
        await db.query('categories', orderBy: 'is_custom ASC, name ASC');
    return rows.map(Category.fromMap).toList();
  }

  Future<int> insertCategory(Category c) async {
    final db = await database;
    return db.insert('categories', c.toMap());
  }

  Future<void> deleteCategory(int id) async {
    final db = await database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  // ── Expenses ─────────────────────────────────────────────────────────────────

  Future<List<Expense>> getAllExpenses() async {
    final db = await database;
    final rows = await db.query('expenses', orderBy: 'date DESC');
    return rows.map(Expense.fromMap).toList();
  }

  Future<int> insertExpense(Expense e) async {
    final db = await database;
    return db.insert('expenses', e.toMap());
  }

  Future<void> updateExpense(Expense e) async {
    final db = await database;
    await db.update('expenses', e.toMap(),
        where: 'id = ?', whereArgs: [e.id]);
  }

  Future<void> deleteExpense(int id) async {
    final db = await database;
    await db.delete('expenses', where: 'id = ?', whereArgs: [id]);
  }

  // ── Budgets ──────────────────────────────────────────────────────────────────

  Future<List<Budget>> getBudgetsForMonth(String month) async {
    final db = await database;
    final rows =
        await db.query('budgets', where: 'month = ?', whereArgs: [month]);
    return rows.map(Budget.fromMap).toList();
  }

  Future<int> insertBudget(Budget b) async {
    final db = await database;
    return db.insert('budgets', b.toMap());
  }

  Future<void> updateBudget(Budget b) async {
    final db = await database;
    await db.update('budgets', b.toMap(),
        where: 'id = ?', whereArgs: [b.id]);
  }

  Future<void> deleteBudget(int id) async {
    final db = await database;
    await db.delete('budgets', where: 'id = ?', whereArgs: [id]);
  }

  // ── Data management ──────────────────────────────────────────────────────────

  Future<void> clearAllData() async {
    final db = await database;
    await db.delete('budgets');
    await db.delete('expenses');
  }

  Future<File> exportToCsv() async {
    final db = await database;
    final rows = await db.rawQuery('''
      SELECT e.id, e.amount, e.date, c.name AS category, e.note
      FROM   expenses e
      JOIN   categories c ON e.category_id = c.id
      ORDER  BY e.date DESC
    ''');

    final data = <List<dynamic>>[
      ['ID', 'Amount', 'Date', 'Category', 'Note'],
      ...rows.map((r) => [
            r['id'],
            r['amount'],
            r['date'],
            r['category'],
            r['note'] ?? '',
          ]),
    ];

    final csv = const ListToCsvConverter().convert(data);
    final dir = await getTemporaryDirectory();
    final file = File(p.join(dir.path, 'expenses_export.csv'));
    await file.writeAsString(csv);
    return file;
  }
}
