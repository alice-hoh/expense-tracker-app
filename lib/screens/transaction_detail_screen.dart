import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import 'add_transaction_screen.dart';
import '../models/category.dart';

class TransactionDetailScreen extends StatelessWidget {
  final ExpenseTransaction transaction;

  const TransactionDetailScreen({super.key, required this.transaction});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final category = provider.categoryById(transaction.categoryId);
    final isIncome = transaction.type == TxType.income;
    final color = isIncome ? const Color(0xFF2EC4B6) : const Color(0xFFFF6B6B);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction Details'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => AddTransactionScreen(existing: transaction)),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Delete transaction?'),
                  content: const Text('This action cannot be undone.'),
                  actions: [
                    TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                ),
              );
              if (confirm == true) {
                await context.read<TransactionProvider>().deleteTransaction(transaction.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(color: category.color.withOpacity(0.15), shape: BoxShape.circle),
                  child: Icon(category.icon, color: category.color, size: 32),
                ),
                const SizedBox(height: 16),
                Text(
                  '${isIncome ? '+' : '-'}${AppFormatters.currency(transaction.amount)}',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.w800, color: color),
                ),
                const SizedBox(height: 4),
                Text(transaction.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Theme.of(context).cardTheme.color,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                _detailRow(context, Icons.category_rounded, 'Category', category.name),
                _divider(),
                _detailRow(context, Icons.calendar_today_rounded, 'Date', AppFormatters.fullDate(transaction.date)),
                _divider(),
                _detailRow(context, Icons.credit_card_rounded, 'Payment Method', transaction.paymentMethod.label),
                _divider(),
                _detailRow(
                  context,
                  Icons.autorenew_rounded,
                  'Recurring',
                  transaction.isRecurring ? 'Yes' : 'No',
                ),
                if (transaction.note != null && transaction.note!.isNotEmpty) ...[
                  _divider(),
                  _detailRow(context, Icons.notes_rounded, 'Note', transaction.note!),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _divider() => Divider(height: 1, indent: 54, color: Colors.grey.shade200);

  Widget _detailRow(BuildContext context, IconData icon, String label, String value) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey.shade500, size: 20),
      title: Text(label, style: TextStyle(fontSize: 12.5, color: Colors.grey.shade500)),
      subtitle: Text(value, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
    );
  }
}
