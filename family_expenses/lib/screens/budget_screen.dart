import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/budget.dart';
import '../providers/expense_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/budget_progress.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => _BudgetScreenState();
}

class _BudgetScreenState extends State<BudgetScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    _month = DateTime(DateTime.now().year, DateTime.now().month);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExpenseProvider>().loadBudgets(monthKey(_month));
    });
  }

  void _prevMonth() {
    setState(() =>
        _month = DateTime(_month.year, _month.month - 1));
    context.read<ExpenseProvider>().loadBudgets(monthKey(_month));
  }

  void _nextMonth() {
    final now = DateTime.now();
    if (_month.year < now.year ||
        (_month.year == now.year && _month.month < now.month)) {
      setState(() =>
          _month = DateTime(_month.year, _month.month + 1));
      context.read<ExpenseProvider>().loadBudgets(monthKey(_month));
    }
  }

  Future<void> _showBudgetDialog({
    int? categoryId,
    Budget? existing,
  }) async {
    final ctrl = TextEditingController(
        text: existing != null
            ? existing.amount.toStringAsFixed(2)
            : '');
    final provider = context.read<ExpenseProvider>();
    final mk = monthKey(_month);

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(categoryId == null
            ? 'Overall Budget'
            : '${provider.categoryById(categoryId)?.name ?? ""} Budget'),
        content: TextField(
          controller: ctrl,
          keyboardType:
              const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [
            FilteringTextInputFormatter.allow(
                RegExp(r'^\d*[.,]?\d{0,2}')),
          ],
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Monthly Budget (RWF)',
            prefixText: 'RWF ',
          ),
        ),
        actions: [
          if (existing != null)
            TextButton(
              onPressed: () async {
                Navigator.pop(ctx);
                await provider.deleteBudget(existing.id!);
              },
              child: const Text('Remove',
                  style: TextStyle(color: kDanger)),
            ),
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              final amount = double.tryParse(
                  ctrl.text.replaceAll(',', '.'));
              if (amount == null || amount <= 0) return;
              final budget = Budget(
                id: existing?.id,
                month: mk,
                categoryId: categoryId,
                amount: amount,
              );
              await provider.upsertBudget(budget);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final mk = monthKey(_month);
    final monthStart = DateTime(_month.year, _month.month, 1);
    final monthEnd = DateTime(_month.year, _month.month + 1, 0);
    final monthExpenses = provider.expensesInRange(monthStart, monthEnd);
    final spent = provider.totalFor(monthExpenses);
    final catTotals = provider.categoryTotals(monthExpenses);
    final overall = provider.overallBudget(mk);
    final now = DateTime.now();
    final canGoNext =
        _month.year < now.year ||
        (_month.year == now.year && _month.month < now.month);

    return Scaffold(
      appBar: AppBar(title: const Text('Budget')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Month navigation
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                  onPressed: _prevMonth,
                  icon: const Icon(Icons.chevron_left)),
              Text(formatMonth(_month),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700)),
              IconButton(
                  onPressed: canGoNext ? _nextMonth : null,
                  icon: const Icon(Icons.chevron_right)),
            ],
          ),
          const SizedBox(height: 12),

          // Overall budget
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Overall Budget',
                  style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary)),
              TextButton.icon(
                onPressed: () => _showBudgetDialog(existing: overall),
                icon: Icon(
                    overall == null ? Icons.add : Icons.edit_outlined,
                    size: 16),
                label: Text(overall == null ? 'Set Budget' : 'Edit'),
              ),
            ],
          ),
          BudgetProgressCard(
            label: 'Total Monthly Spending',
            spent: spent,
            budget: overall?.amount ?? 0,
          ),

          const SizedBox(height: 24),

          // Per-category budgets
          const Text('Category Budgets',
              style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary)),
          const SizedBox(height: 8),
          ...provider.categories.map((cat) {
            final catBudget = provider.categoryBudget(mk, cat.id!);
            final catSpent = catTotals[cat.id] ?? 0.0;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Stack(
                children: [
                  BudgetProgressCard(
                    label: cat.name,
                    spent: catSpent,
                    budget: catBudget?.amount ?? 0,
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: GestureDetector(
                      onTap: () => _showBudgetDialog(
                        categoryId: cat.id,
                        existing: catBudget,
                      ),
                      child: Icon(
                        catBudget == null
                            ? Icons.add_circle_outline
                            : Icons.edit_outlined,
                        size: 18,
                        color: kTextSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
