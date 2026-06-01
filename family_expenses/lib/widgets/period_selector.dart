import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

enum Period { day, week, month }

class PeriodSelector extends StatelessWidget {
  final Period selected;
  final ValueChanged<Period> onChanged;

  const PeriodSelector(
      {super.key, required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: kPrimaryLight,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(3),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: Period.values.map((p) {
          final active = p == selected;
          return GestureDetector(
            onTap: () => onChanged(p),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 150),
              padding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
              decoration: BoxDecoration(
                color: active ? kPrimary : Colors.transparent,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                p.name[0].toUpperCase() + p.name.substring(1),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: active ? Colors.white : kTextSecondary,
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
