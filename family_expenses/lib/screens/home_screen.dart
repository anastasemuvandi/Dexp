import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/expense_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/budget_progress.dart';
import '../widgets/expense_tile.dart';
import 'add_expense_screen.dart';
import 'budget_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final now = DateTime.now();
      context.read<ExpenseProvider>().loadBudgets(monthKey(now));
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final now = DateTime.now();
    final monthStart = DateTime(now.year, now.month, 1);
    final monthExpenses = provider.expensesInRange(monthStart, now);
    final spent = provider.totalFor(monthExpenses);
    final mk = monthKey(now);
    final overall = provider.overallBudget(mk);
    final recent = provider.expenses.take(5).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Family Expenses'),
        actions: [
          IconButton(
            icon: const Icon(Icons.account_balance_wallet_outlined),
            tooltip: 'Budget',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const BudgetScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () => provider.loadAll(),
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Month summary card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF3B5BDB), Color(0xFF4C6EF5)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(formatMonth(now),
                      style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                          fontWeight: FontWeight.w500)),
                  const SizedBox(height: 4),
                  Text(formatCurrency(spent),
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 36,
                          fontWeight: FontWeight.w800,
                          letterSpacing: -1)),
                  const SizedBox(height: 4),
                  Text('spent this month',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 13)),
                  if (overall != null) ...[
                    const SizedBox(height: 16),
                    const Divider(color: Colors.white24),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Budget',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 11)),
                              Text(formatCurrency(overall.amount),
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Remaining',
                                  style: TextStyle(
                                      color: Colors.white70, fontSize: 11)),
                              Text(
                                formatCurrency(overall.amount - spent),
                                style: TextStyle(
                                    color: (overall.amount - spent) < 0
                                        ? const Color(0xFFFF8787)
                                        : Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: overall.amount > 0
                                  ? (spent / overall.amount).clamp(0, 1)
                                  : 0,
                              backgroundColor: Colors.white24,
                              valueColor:
                                  AlwaysStoppedAnimation(Colors.white),
                              minHeight: 6,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Budget progress (if set)
            if (overall != null) ...[
              BudgetProgressCard(
                label: 'Overall Monthly Budget',
                spent: spent,
                budget: overall.amount,
              ),
              const SizedBox(height: 24),
            ],

            // Recent expenses
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Recent Expenses',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary)),
                if (provider.expenses.isNotEmpty)
                  Text('${provider.expenses.length} total',
                      style: const TextStyle(
                          fontSize: 12, color: kTextSecondary)),
              ],
            ),
            const SizedBox(height: 8),
            if (recent.isEmpty)
              Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: kSurface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: kDivider),
                ),
                child: Column(
                  children: [
                    Icon(Icons.receipt_outlined,
                        size: 48,
                        color: kTextSecondary.withOpacity(0.4)),
                    const SizedBox(height: 8),
                    const Text('No expenses yet',
                        style: TextStyle(
                            color: kTextSecondary, fontSize: 14)),
                    const SizedBox(height: 4),
                    const Text('Tap + to add your first expense',
                        style: TextStyle(
                            color: kTextSecondary, fontSize: 12)),
                  ],
                ),
              )
            else
              Card(
                child: Column(
                  children: recent.asMap().entries.map((e) {
                    return Column(
                      children: [
                        ExpenseTile(
                          expense: e.value,
                          onTap: () async {
                            await Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => AddExpenseScreen(
                                      expense: e.value)),
                            );
                          },
                        ),
                        if (e.key < recent.length - 1)
                          const Divider(height: 1, indent: 64),
                      ],
                    );
                  }).toList(),
                ),
              ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Add Expense',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}
