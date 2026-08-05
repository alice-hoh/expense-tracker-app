import 'package:flutter/material.dart';
import '../models/category.dart';
import '../utils/formatters.dart';

class BudgetProgressTile extends StatelessWidget {
  final ExpenseCategory category;
  final double spent;
  final double progress; // 0.0 - 1.0+

  const BudgetProgressTile({
    super.key,
    required this.category,
    required this.spent,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final overBudget = progress > 1.0;
    final clamped = progress.clamp(0.0, 1.0);
    final barColor = overBudget
        ? Colors.red.shade400
        : progress > 0.8
            ? Colors.orange.shade400
            : category.color;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: category.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(category.icon, color: category.color, size: 17),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(category.name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
              ),
              Text(
                '${AppFormatters.currency(spent)} / ${AppFormatters.currency(category.monthlyBudget ?? 0)}',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: overBudget ? Colors.red.shade400 : Colors.grey.shade600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: clamped,
              minHeight: 8,
              backgroundColor: barColor.withOpacity(0.15),
              valueColor: AlwaysStoppedAnimation(barColor),
            ),
          ),
          if (overBudget) ...[
            const SizedBox(height: 6),
            Text(
              'Over budget by ${AppFormatters.currency(spent - (category.monthlyBudget ?? 0))}',
              style: TextStyle(fontSize: 11.5, color: Colors.red.shade400, fontWeight: FontWeight.w500),
            ),
          ],
        ],
      ),
    );
  }
}
