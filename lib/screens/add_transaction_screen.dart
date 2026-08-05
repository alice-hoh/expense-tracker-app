import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/category.dart';
import '../models/transaction.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';
import '../widgets/category_picker.dart';

class AddTransactionScreen extends StatefulWidget {
  final ExpenseTransaction? existing;

  const AddTransactionScreen({super.key, this.existing});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();

  TxType _type = TxType.expense;
  String? _categoryId;
  DateTime _date = DateTime.now();
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  bool _isRecurring = false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    if (e != null) {
      _titleController.text = e.title;
      _amountController.text = e.amount.toStringAsFixed(2);
      _noteController.text = e.note ?? '';
      _type = e.type;
      _categoryId = e.categoryId;
      _date = e.date;
      _paymentMethod = e.paymentMethod;
      _isRecurring = e.isRecurring;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();
    final categories = _type == TxType.expense ? provider.expenseCategories : provider.incomeCategories;
    if (_categoryId == null || !categories.any((c) => c.id == _categoryId)) {
      _categoryId = categories.isNotEmpty ? categories.first.id : null;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.existing == null ? 'Add Transaction' : 'Edit Transaction'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
          children: [
            // Expense / Income toggle
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Theme.of(context).cardTheme.color,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  _typeToggle('Expense', TxType.expense, const Color(0xFFFF6B6B)),
                  _typeToggle('Income', TxType.income, const Color(0xFF2EC4B6)),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // Amount
            TextFormField(
              controller: _amountController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                prefixText: '${AppFormatters.currencySymbol} ',
                prefixStyle: const TextStyle(fontSize: 32, fontWeight: FontWeight.w800),
                hintText: '0.00',
                border: InputBorder.none,
              ),
              validator: (v) {
                if (v == null || v.isEmpty) return 'Enter an amount';
                final n = double.tryParse(v);
                if (n == null || n <= 0) return 'Enter a valid amount';
                return null;
              },
            ),
            const Divider(height: 1),
            const SizedBox(height: 24),

            // Title
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                hintText: 'e.g. Grocery shopping',
                prefixIcon: Icon(Icons.edit_note_rounded),
              ),
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
            ),
            const SizedBox(height: 18),

            // Category
            Text('Category', style: TextStyle(fontWeight: FontWeight.w700, color: Colors.grey.shade700)),
            CategoryPicker(
              categories: categories,
              selectedId: _categoryId,
              onSelected: (id) => setState(() => _categoryId = id),
            ),
            const SizedBox(height: 10),

            // Date & payment method
            Row(
              children: [
                Expanded(
                  child: _PickerTile(
                    icon: Icons.calendar_today_rounded,
                    label: 'Date',
                    value: AppFormatters.fullDate(_date),
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _date,
                        firstDate: DateTime(2015),
                        lastDate: DateTime.now().add(const Duration(days: 365)),
                      );
                      if (picked != null) setState(() => _date = picked);
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _PickerTile(
                    icon: Icons.credit_card_rounded,
                    label: 'Payment',
                    value: _paymentMethod.label,
                    onTap: () async {
                      final selected = await showModalBottomSheet<PaymentMethod>(
                        context: context,
                        shape: const RoundedRectangleBorder(
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        builder: (_) => SafeArea(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: PaymentMethod.values
                                .map((m) => ListTile(
                                      title: Text(m.label),
                                      trailing: m == _paymentMethod
                                          ? const Icon(Icons.check_rounded, color: Colors.green)
                                          : null,
                                      onTap: () => Navigator.pop(context, m),
                                    ))
                                .toList(),
                          ),
                        ),
                      );
                      if (selected != null) setState(() => _paymentMethod = selected);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Note
            TextFormField(
              controller: _noteController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                prefixIcon: Icon(Icons.notes_rounded),
              ),
            ),
            const SizedBox(height: 8),

            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Recurring transaction', style: TextStyle(fontWeight: FontWeight.w600)),
              subtitle: const Text('e.g. subscriptions, rent, salary', style: TextStyle(fontSize: 12.5)),
              secondary: const Icon(Icons.autorenew_rounded),
              value: _isRecurring,
              onChanged: (v) => setState(() => _isRecurring = v),
            ),
            const SizedBox(height: 20),

            SizedBox(
              height: 54,
              child: FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                child: Text(
                  widget.existing == null ? 'Save Transaction' : 'Update Transaction',
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _typeToggle(String label, TxType type, Color color) {
    final selected = _type == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _type = type),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? color : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.white : Colors.grey,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ),
    );
  }

  void _submit() async {
    if (!_formKey.currentState!.validate() || _categoryId == null) return;

    final provider = context.read<TransactionProvider>();
    final amount = double.parse(_amountController.text);

    if (widget.existing == null) {
      await provider.addTransaction(
        title: _titleController.text.trim(),
        amount: amount,
        categoryId: _categoryId!,
        date: _date,
        type: _type,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        paymentMethod: _paymentMethod,
        isRecurring: _isRecurring,
      );
    } else {
      await provider.updateTransaction(widget.existing!.copyWith(
        title: _titleController.text.trim(),
        amount: amount,
        categoryId: _categoryId,
        date: _date,
        type: _type,
        note: _noteController.text.trim().isEmpty ? null : _noteController.text.trim(),
        paymentMethod: _paymentMethod,
        isRecurring: _isRecurring,
      ));
    }

    if (mounted) Navigator.pop(context);
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;

  const _PickerTile({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade300),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: Colors.grey.shade600),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  Text(value,
                      style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      overflow: TextOverflow.ellipsis),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
