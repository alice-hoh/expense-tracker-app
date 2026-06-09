import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'viewmodel/expense_viewmodel.dart';
import 'view/expense_list_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ExpenseViewModel(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Expense Tracker MVVM',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const ExpenseListScreen(),
    );
  }
}