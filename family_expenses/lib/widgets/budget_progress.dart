import 'package:flutter/material.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';

class BudgetProgressCard extends StatelessWidget {
  final String label;
  final double spent;
  final double budget;

  const BudgetProgressCard({
    super.key,
    required this.label,
    required this.spent,
    required this.budget,
  });

  @override
  Widget build(BuildContext context) {
    final ratio = budget > 0 ? (spent / budget).clamp(0.0, 1.0) : 0.0;
    final over = spent > budget && budget > 0;
    final near = ratio >= 0.75 && !over;
    final barColor = over ? kDanger : near ? kWarning : kSuccess;
    final remaining = budget - spent;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(label,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                          color: kTextPrimary)),
                ),
                if (budget > 0)
                  Text(
                    over
                        ? 'Over by ${formatCurrency(spent - budget)}'
                        : '${formatCurrency(remaining)} left',
                    style: TextStyle(
                        fontSize: 12,
                        color: over ? kDanger : kTextSecondary,
                        fontWeight:
                            over ? FontWeight.w600 : FontWeight.normal),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            if (budget > 0) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: ratio,
                  backgroundColor: const Color(0xFFE9ECEF),
                  valueColor: AlwaysStoppedAnimation(barColor),
                  minHeight: 8,
                ),
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(formatCurrency(spent),
                      style: const TextStyle(
                          fontSize: 12, color: kTextSecondary)),
                  Text(formatCurrency(budget),
                      style: const TextStyle(
                          fontSize: 12, color: kTextSecondary)),
                ],
              ),
            ] else
              const Text('No budget set',
                  style: TextStyle(fontSize: 12, color: kTextSecondary)),
          ],
        ),
      ),
    );
  }
}
