import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../widgets/budget_progress_tile.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final categories = provider.expenseCategories.where((c) => (c.monthlyBudget ?? 0) > 0).toList();
    final totalBudget = categories.fold(0.0, (sum, c) => sum + (c.monthlyBudget ?? 0));
    final totalSpent =
        categories.fold(0.0, (sum, c) => sum + provider.categorySpentThisMonth(c.id));

    return Scaffold(
      appBar: AppBar(title: const Text('Monthly Budgets')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: const LinearGradient(
                colors: [Color(0xFF232946), Color(0xFF3A3F63)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Total Budget This Month',
                    style: TextStyle(color: Colors.white.withOpacity(0.75), fontSize: 12.5)),
                const SizedBox(height: 6),
                Text(
                  '${AppFormatters.currency(totalSpent)} of ${AppFormatters.currency(totalBudget)}',
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: totalBudget == 0 ? 0 : (totalSpent / totalBudget).clamp(0.0, 1.0),
                    minHeight: 10,
                    backgroundColor: Colors.white.withOpacity(0.15),
                    valueColor: AlwaysStoppedAnimation(
                      totalSpent > totalBudget ? Colors.red.shade300 : const Color(0xFF7C7FFF),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Text('Category Budgets', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
          const SizedBox(height: 14),
          if (categories.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Text('No budgets set yet', style: TextStyle(color: Colors.grey.shade400)),
              ),
            )
          else
            ...categories.map((c) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: GestureDetector(
                    onTap: () => _editBudget(context, provider, c.id, c.monthlyBudget ?? 0),
                    child: BudgetProgressTile(
                      category: c,
                      spent: provider.categorySpentThisMonth(c.id),
                      progress: provider.budgetProgress(c),
                    ),
                  ),
                )),
          const SizedBox(height: 8),
          Text(
            'Tap any budget to edit its monthly limit.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12, color: Colors.grey.shade400),
          ),
        ],
      ),
    );
  }

  void _editBudget(BuildContext context, TransactionProvider provider, String categoryId, double current) {
    final controller = TextEditingController(text: current.toStringAsFixed(0));
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Monthly Budget'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(prefixText: '${AppFormatters.currencySymbol} '),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          FilledButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null && value >= 0) {
                provider.updateCategoryBudget(categoryId, value);
              }
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
