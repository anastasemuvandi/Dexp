import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/expense.dart';
import '../providers/expense_provider.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/period_selector.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Period _period = Period.month;
  late DateTime _anchor;

  @override
  void initState() {
    super.initState();
    _anchor = DateTime.now();
  }

  DateTimeRange _range() {
    switch (_period) {
      case Period.day:
        final d = DateTime(_anchor.year, _anchor.month, _anchor.day);
        return DateTimeRange(start: d, end: d);
      case Period.week:
        final wd = _anchor.weekday;
        final start = _anchor.subtract(Duration(days: wd - 1));
        final s = DateTime(start.year, start.month, start.day);
        return DateTimeRange(start: s, end: s.add(const Duration(days: 6)));
      case Period.month:
        final s = DateTime(_anchor.year, _anchor.month, 1);
        final e = DateTime(_anchor.year, _anchor.month + 1, 0);
        return DateTimeRange(start: s, end: e);
    }
  }

  void _prev() {
    setState(() {
      switch (_period) {
        case Period.day:
          _anchor = _anchor.subtract(const Duration(days: 1));
        case Period.week:
          _anchor = _anchor.subtract(const Duration(days: 7));
        case Period.month:
          _anchor = DateTime(_anchor.year, _anchor.month - 1, 1);
      }
    });
  }

  void _next() {
    setState(() {
      switch (_period) {
        case Period.day:
          _anchor = _anchor.add(const Duration(days: 1));
        case Period.week:
          _anchor = _anchor.add(const Duration(days: 7));
        case Period.month:
          _anchor = DateTime(_anchor.year, _anchor.month + 1, 1);
      }
    });
  }

  String _rangeLabel(DateTimeRange r) {
    switch (_period) {
      case Period.day:
        return formatDate(r.start);
      case Period.week:
        return '${formatDateShort(r.start)} – ${formatDateShort(r.end)}';
      case Period.month:
        return formatMonth(r.start);
    }
  }

  bool get _canGoNext {
    final r = _range();
    final today = DateTime.now();
    return r.end.isBefore(DateTime(today.year, today.month, today.day));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final r = _range();
    final expenses = provider.expensesInRange(r.start, r.end);
    final total = provider.totalFor(expenses);
    final catTotals = provider.categoryTotals(expenses);
    final sortedCats = catTotals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        children: [
          // Period controls
          Row(
            children: [
              Expanded(
                child: PeriodSelector(
                  selected: _period,
                  onChanged: (p) => setState(() {
                    _period = p;
                    _anchor = DateTime.now();
                  }),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              IconButton(
                onPressed: _prev,
                icon: const Icon(Icons.chevron_left),
                padding: EdgeInsets.zero,
              ),
              Text(_rangeLabel(r),
                  style: const TextStyle(
                      fontWeight: FontWeight.w600, fontSize: 15)),
              IconButton(
                onPressed: _canGoNext ? _next : null,
                icon: const Icon(Icons.chevron_right),
                padding: EdgeInsets.zero,
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Total
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text('Total Spending',
                            style: TextStyle(
                                fontSize: 12, color: kTextSecondary)),
                        const SizedBox(height: 4),
                        Text(formatCurrency(total),
                            style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w800,
                                color: kTextPrimary,
                                letterSpacing: -0.5)),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      const Text('Transactions',
                          style: TextStyle(
                              fontSize: 12, color: kTextSecondary)),
                      const SizedBox(height: 4),
                      Text('${expenses.length}',
                          style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w700,
                              color: kTextPrimary)),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Pie chart
          if (sortedCats.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('By Category',
                        style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: kTextPrimary)),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 220,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 5,
                            child: PieChart(
                              PieChartData(
                                sections:
                                    sortedCats.asMap().entries.map((entry) {
                                  final catId = entry.value.key;
                                  final amt = entry.value.value;
                                  final idx =
                                      provider.categories.indexWhere(
                                          (c) => c.id == catId);
                                  final color =
                                      categoryColor(idx.clamp(0, 9));
                                  final pct = total > 0
                                      ? (amt / total * 100)
                                      : 0.0;
                                  return PieChartSectionData(
                                    value: amt,
                                    title: pct >= 8
                                        ? '${pct.toStringAsFixed(0)}%'
                                        : '',
                                    color: color,
                                    radius: 85,
                                    titleStyle: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white),
                                  );
                                }).toList(),
                                centerSpaceRadius: 40,
                                sectionsSpace: 2,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 4,
                            child: Column(
                              mainAxisAlignment:
                                  MainAxisAlignment.center,
                              crossAxisAlignment:
                                  CrossAxisAlignment.start,
                              children: sortedCats
                                  .take(6)
                                  .map((e) {
                                final idx =
                                    provider.categories.indexWhere(
                                        (c) => c.id == e.key);
                                final cat =
                                    provider.categoryById(e.key);
                                return Padding(
                                  padding: const EdgeInsets.only(
                                      bottom: 6),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: categoryColor(
                                              idx.clamp(0, 9)),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Expanded(
                                        child: Text(
                                          cat?.name ?? '?',
                                          style: const TextStyle(
                                              fontSize: 11,
                                              color: kTextPrimary),
                                          overflow:
                                              TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Bar chart (daily / weekly breakdown)
          if (expenses.isNotEmpty) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 16, 16, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(left: 4),
                      child: Text(
                        _period == Period.day
                            ? 'Hourly Breakdown'
                            : _period == Period.week
                                ? 'Daily Breakdown'
                                : 'Weekly Breakdown',
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: kTextPrimary),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      height: 180,
                      child: _buildBarChart(provider, expenses, r),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // Category breakdown list
          if (sortedCats.isNotEmpty) ...[
            const Text('Category Breakdown',
                style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary)),
            const SizedBox(height: 8),
            Card(
              child: Column(
                children: sortedCats.asMap().entries.map((entry) {
                  final catId = entry.value.key;
                  final amt = entry.value.value;
                  final cat = provider.categoryById(catId);
                  final idx =
                      provider.categories.indexWhere((c) => c.id == catId);
                  final color = categoryColor(idx.clamp(0, 9));
                  final pct = total > 0 ? amt / total : 0.0;
                  return Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 12),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 10,
                                  height: 10,
                                  decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                    child: Text(cat?.name ?? '?',
                                        style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight:
                                                FontWeight.w500))),
                                Text(formatCurrency(amt),
                                    style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 14)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(3),
                              child: LinearProgressIndicator(
                                value: pct,
                                backgroundColor:
                                    const Color(0xFFE9ECEF),
                                valueColor:
                                    AlwaysStoppedAnimation(color),
                                minHeight: 4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (entry.key < sortedCats.length - 1)
                        const Divider(height: 1, indent: 16),
                    ],
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 24),
          ],

          if (expenses.isEmpty)
            const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 48),
                child: Text('No expenses in this period',
                    style:
                        TextStyle(color: kTextSecondary, fontSize: 15)),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBarChart(ExpenseProvider provider, List<Expense> expenses, DateTimeRange r) {
    final Map<int, double> buckets = {};
    List<String> labels = [];

    if (_period == Period.day) {
      for (int h = 0; h < 24; h++) {
        buckets[h] = 0;
      }
      for (final e in expenses) {
        buckets[e.date.hour] = (buckets[e.date.hour] ?? 0) + e.amount;
      }
      labels = List.generate(24, (i) => i % 6 == 0 ? '$i' : '');
    } else if (_period == Period.week) {
      final days = List.generate(7, (i) => r.start.add(Duration(days: i)));
      for (int i = 0; i < 7; i++) {
        buckets[i] = 0;
      }
      for (final e in expenses) {
        final offset = e.date.difference(DateTime(
                r.start.year, r.start.month, r.start.day)).inDays;
        if (offset >= 0 && offset < 7) {
          buckets[offset] = (buckets[offset] ?? 0) + e.amount;
        }
      }
      labels = days.map((d) => dayLabel(d)).toList();
    } else {
      // Month: group by week number
      final weeksInMonth =
          ((DateTime(r.end.year, r.end.month + 1, 0).day) / 7).ceil();
      for (int i = 0; i < weeksInMonth; i++) {
        buckets[i] = 0;
      }
      for (final e in expenses) {
        final weekOffset = ((e.date.day - 1) / 7).floor();
        buckets[weekOffset] = (buckets[weekOffset] ?? 0) + e.amount;
      }
      labels = List.generate(weeksInMonth, (i) => 'W${i + 1}');
    }

    final keys = buckets.keys.toList()..sort();
    final maxY = buckets.values.fold(0.0, (m, v) => v > m ? v : m);

    if (maxY == 0) {
      return const Center(
          child: Text('No data', style: TextStyle(color: kTextSecondary)));
    }

    return BarChart(
      BarChartData(
        barGroups: keys.map((k) {
          return BarChartGroupData(
            x: k,
            barRods: [
              BarChartRodData(
                toY: buckets[k]!,
                color: kPrimary,
                width: _period == Period.day ? 6 : 18,
                borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4)),
              ),
            ],
          );
        }).toList(),
        titlesData: FlTitlesData(
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (val, _) {
                final i = val.toInt();
                if (i < 0 || i >= labels.length || labels[i].isEmpty) {
                  return const SizedBox.shrink();
                }
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(labels[i],
                      style: const TextStyle(
                          fontSize: 10, color: kTextSecondary)),
                );
              },
              reservedSize: 22,
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 44,
              getTitlesWidget: (val, meta) {
                if (val == 0 || val == meta.max) {
                  return Text('\$${val.toStringAsFixed(0)}',
                      style: const TextStyle(
                          fontSize: 10, color: kTextSecondary));
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles:
              const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        gridData: const FlGridData(
            show: true, drawVerticalLine: false),
        borderData: FlBorderData(show: false),
        maxY: maxY * 1.2,
      ),
    );
  }
}
