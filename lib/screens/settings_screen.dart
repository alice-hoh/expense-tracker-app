import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/transaction_provider.dart';
import '../utils/formatters.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  static const _currencies = {
    '\$': 'US Dollar',
    '€': 'Euro',
    '£': 'British Pound',
    '¥': 'Japanese Yen',
    '₹': 'Indian Rupee',
    'RM': 'Malaysian Ringgit',
    'A\$': 'Australian Dollar',
  };

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
        children: [
          _sectionLabel('Appearance'),
          _card(
            context,
            children: [
              _radioTile(context, 'System default', ThemeMode.system, provider),
              _radioTile(context, 'Light', ThemeMode.light, provider),
              _radioTile(context, 'Dark', ThemeMode.dark, provider),
            ],
          ),
          const SizedBox(height: 24),
          _sectionLabel('Currency'),
          _card(
            context,
            children: [
              ListTile(
                title: const Text('Currency symbol'),
                subtitle: Text(_currencies[provider.currencySymbol] ?? 'Custom'),
                trailing: Text(provider.currencySymbol,
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16)),
                onTap: () => _pickCurrency(context, provider),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionLabel('Data'),
          _card(
            context,
            children: [
              ListTile(
                leading: const Icon(Icons.category_rounded),
                title: const Text('Manage Categories'),
                subtitle: Text('${provider.categories.length} categories'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () => _showCategoryManager(context, provider),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionLabel('About'),
          _card(
            context,
            children: const [
              ListTile(
                leading: Icon(Icons.info_outline_rounded),
                title: Text('Expense Tracker'),
                subtitle: Text('Version 1.0.0 · Built with Flutter'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _sectionLabel(String text) => Padding(
        padding: const EdgeInsets.only(left: 4, bottom: 10, top: 4),
        child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.grey.shade500)),
      );

  Widget _card(BuildContext context, {required List<Widget> children}) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardTheme.color,
        borderRadius: BorderRadius.circular(18),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }

  Widget _radioTile(BuildContext context, String label, ThemeMode mode, TransactionProvider provider) {
    return RadioListTile<ThemeMode>(
      title: Text(label),
      value: mode,
      groupValue: provider.themeMode,
      onChanged: (m) {
        if (m != null) provider.setThemeMode(m);
      },
    );
  }

  void _pickCurrency(BuildContext context, TransactionProvider provider) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: _currencies.entries
              .map((e) => ListTile(
                    title: Text(e.value),
                    trailing: Text(e.key, style: const TextStyle(fontWeight: FontWeight.w700)),
                    onTap: () {
                      AppFormatters.currencySymbol = e.key;
                      provider.setCurrencySymbol(e.key);
                      Navigator.pop(context);
                    },
                  ))
              .toList(),
        ),
      ),
    );
  }

  void _showCategoryManager(BuildContext context, TransactionProvider provider) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        expand: false,
        builder: (context, scrollController) => ListView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          children: [
            const Text('All Categories', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),
            ...provider.categories.map((c) => ListTile(
                  leading: Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(color: c.color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
                    child: Icon(c.icon, color: c.color, size: 18),
                  ),
                  title: Text(c.name),
                  subtitle: Text(c.type.name == 'expense' ? 'Expense category' : 'Income category'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent),
                    onPressed: () => provider.deleteCategory(c.id),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
