import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodel/expense_viewmodel.dart';
import 'add_expense_screen.dart';
import 'package:intl/intl.dart';

class ExpenseListScreen extends StatelessWidget {
  const ExpenseListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final vm = Provider.of<ExpenseViewModel>(context);

    return Scaffold(
      appBar: AppBar(title: const Text("Expenses")),

      body: vm.isLoading
          ? const Center(child: CircularProgressIndicator())

          : vm.expenses.isEmpty
          ? const Center(child: Text("No expenses yet"))

          : ListView.builder(
        itemCount: vm.expenses.length,
        itemBuilder: (context, index) {
          final e = vm.expenses[index];

          return Dismissible(
            key: Key(e.id.toString()),
            direction: DismissDirection.endToStart,

            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              color: Colors.red,
              child: const Icon(Icons.delete, color: Colors.white),
            ),

            confirmDismiss: (direction) async {
              return await showDialog(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text("Delete Expense?"),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text("Cancel"),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text("Delete"),
                    ),
                  ],
                ),
              );
            },

            onDismissed: (direction) {
              vm.deleteExpense(e.id!);

              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Expense deleted")),
              );
            },

            child: ListTile(
              title: Text(e.title),
              subtitle: Text(DateFormat.yMMMd().format(e.date)),
              trailing: Text("RM ${e.amount.toStringAsFixed(2)}"),
            ),
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}