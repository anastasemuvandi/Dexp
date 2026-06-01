import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/expense_tile.dart';
import 'add_expense_screen.dart';

class ExpensesScreen extends StatefulWidget {
  const ExpensesScreen({super.key});

  @override
  State<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends State<ExpensesScreen> {
  String _search = '';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final filtered = _search.isEmpty
        ? provider.expenses
        : provider.expenses.where((e) {
            final cat = provider.categoryById(e.categoryId);
            final catName = cat?.name.toLowerCase() ?? '';
            final note = e.note?.toLowerCase() ?? '';
            final q = _search.toLowerCase();
            return catName.contains(q) || note.contains(q);
          }).toList();

    final grouped = _groupByDate(filtered);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Expenses'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: TextField(
              onChanged: (v) => setState(() => _search = v),
              decoration: const InputDecoration(
                hintText: 'Search by category or note…',
                prefixIcon: Icon(Icons.search, size: 20),
                isDense: true,
              ),
            ),
          ),
        ),
      ),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : filtered.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.receipt_long_outlined,
                          size: 64, color: kTextSecondary.withOpacity(0.4)),
                      const SizedBox(height: 12),
                      const Text('No expenses yet',
                          style: TextStyle(
                              color: kTextSecondary, fontSize: 16)),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: grouped.length,
                  itemBuilder: (ctx, i) {
                    final entry = grouped[i];
                    if (entry is _DateHeader) {
                      return Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                        child: Row(
                          children: [
                            Text(entry.label,
                                style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: kTextSecondary,
                                    letterSpacing: 0.5)),
                            const SizedBox(width: 8),
                            Expanded(
                                child: Divider(
                                    color: kDivider, thickness: 1)),
                            const SizedBox(width: 8),
                            Text(
                              formatCurrency(entry.total),
                              style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: kTextSecondary),
                            ),
                          ],
                        ),
                      );
                    } else {
                      final expense = (entry as _ExpenseItem).expense;
                      return Dismissible(
                        key: Key('exp_${expense.id}'),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: kDanger,
                          child: const Icon(Icons.delete_outline,
                              color: Colors.white),
                        ),
                        confirmDismiss: (_) async {
                          return await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              title: const Text('Delete expense?'),
                              content: const Text(
                                  'This expense will be permanently removed.'),
                              actions: [
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, false),
                                    child: const Text('Cancel')),
                                TextButton(
                                    onPressed: () =>
                                        Navigator.pop(ctx, true),
                                    child: const Text('Delete',
                                        style:
                                            TextStyle(color: kDanger))),
                              ],
                            ),
                          );
                        },
                        onDismissed: (_) =>
                            context.read<ExpenseProvider>().deleteExpense(
                                expense.id!),
                        child: ExpenseTile(
                          expense: expense,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) =>
                                      AddExpenseScreen(expense: expense)),
                            );
                          },
                        ),
                      );
                    }
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
        ),
        child: const Icon(Icons.add),
      ),
    );
  }

  List<Object> _groupByDate(List<Expense> expenses) {
    final result = <Object>[];
    String? currentKey;
    double dayTotal = 0;
    int headerInsertIndex = 0;

    for (int i = 0; i < expenses.length; i++) {
      final e = expenses[i];
      final key = DateFormat('yyyy-MM-dd').format(e.date);

      if (key != currentKey) {
        if (i > 0) {
          // patch the previously inserted header with total
          result[headerInsertIndex] =
              (_DateHeader.fromItem(result[headerInsertIndex] as _DateHeader,
                  dayTotal));
        }
        currentKey = key;
        dayTotal = 0;
        headerInsertIndex = result.length;
        result.add(_DateHeader(label: _dateLabel(e.date), total: 0));
      }
      dayTotal += e.amount;
      result.add(_ExpenseItem(expense: e));

      if (i == expenses.length - 1) {
        result[headerInsertIndex] =
            _DateHeader.fromItem(result[headerInsertIndex] as _DateHeader,
                dayTotal);
      }
    }
    return result;
  }

  String _dateLabel(DateTime d) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final target = DateTime(d.year, d.month, d.day);
    final diff = today.difference(target).inDays;
    if (diff == 0) return 'TODAY';
    if (diff == 1) return 'YESTERDAY';
    return DateFormat('EEE, MMM d').format(d).toUpperCase();
  }
}

class _DateHeader {
  final String label;
  final double total;
  const _DateHeader({required this.label, required this.total});
  factory _DateHeader.fromItem(_DateHeader h, double total) =>
      _DateHeader(label: h.label, total: total);
}

class _ExpenseItem {
  final Expense expense;
  const _ExpenseItem({required this.expense});
}
