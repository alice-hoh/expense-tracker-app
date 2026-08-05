import 'package:flutter/material.dart';

enum TxType { expense, income }

/// A spending/income category. Icons & colors are stored as lookup keys
/// (iconKey / colorValue) so the whole object is trivially JSON-serializable
/// for local persistence.
class ExpenseCategory {
  final String id;
  final String name;
  final String iconKey;
  final int colorValue;
  final TxType type;
  final double? monthlyBudget; // only meaningful for expense categories

  const ExpenseCategory({
    required this.id,
    required this.name,
    required this.iconKey,
    required this.colorValue,
    required this.type,
    this.monthlyBudget,
  });

  Color get color => Color(colorValue);

  IconData get icon => CategoryIcons.map[iconKey] ?? Icons.category_rounded;

  ExpenseCategory copyWith({
    String? name,
    String? iconKey,
    int? colorValue,
    double? monthlyBudget,
  }) {
    return ExpenseCategory(
      id: id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      type: type,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'iconKey': iconKey,
        'colorValue': colorValue,
        'type': type.name,
        'monthlyBudget': monthlyBudget,
      };

  factory ExpenseCategory.fromJson(Map<String, dynamic> json) {
    return ExpenseCategory(
      id: json['id'],
      name: json['name'],
      iconKey: json['iconKey'],
      colorValue: json['colorValue'],
      type: TxType.values.firstWhere((t) => t.name == json['type']),
      monthlyBudget: (json['monthlyBudget'] as num?)?.toDouble(),
    );
  }
}

/// Central icon registry so icons survive JSON round-trips as plain strings.
class CategoryIcons {
  static const Map<String, IconData> map = {
    'food': Icons.restaurant_rounded,
    'transport': Icons.directions_car_filled_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'bills': Icons.receipt_long_rounded,
    'entertainment': Icons.movie_filter_rounded,
    'health': Icons.local_hospital_rounded,
    'education': Icons.school_rounded,
    'travel': Icons.flight_takeoff_rounded,
    'home': Icons.home_rounded,
    'groceries': Icons.local_grocery_store_rounded,
    'coffee': Icons.local_cafe_rounded,
    'fitness': Icons.fitness_center_rounded,
    'gifts': Icons.card_giftcard_rounded,
    'pets': Icons.pets_rounded,
    'salary': Icons.payments_rounded,
    'freelance': Icons.laptop_mac_rounded,
    'investment': Icons.trending_up_rounded,
    'gift_income': Icons.redeem_rounded,
    'other': Icons.category_rounded,
    'other_income': Icons.attach_money_rounded,
  };
}

/// Default categories seeded on first launch.
List<ExpenseCategory> defaultCategories() => [
      const ExpenseCategory(
          id: 'c_food',
          name: 'Food & Dining',
          iconKey: 'food',
          colorValue: 0xFFFF6B6B,
          type: TxType.expense,
          monthlyBudget: 400),
      const ExpenseCategory(
          id: 'c_transport',
          name: 'Transport',
          iconKey: 'transport',
          colorValue: 0xFF4D96FF,
          type: TxType.expense,
          monthlyBudget: 150),
      const ExpenseCategory(
          id: 'c_shopping',
          name: 'Shopping',
          iconKey: 'shopping',
          colorValue: 0xFFFFB84D,
          type: TxType.expense,
          monthlyBudget: 250),
      const ExpenseCategory(
          id: 'c_bills',
          name: 'Bills & Utilities',
          iconKey: 'bills',
          colorValue: 0xFF9B5DE5,
          type: TxType.expense,
          monthlyBudget: 300),
      const ExpenseCategory(
          id: 'c_entertainment',
          name: 'Entertainment',
          iconKey: 'entertainment',
          colorValue: 0xFF00C2A8,
          type: TxType.expense,
          monthlyBudget: 100),
      const ExpenseCategory(
          id: 'c_health',
          name: 'Health',
          iconKey: 'health',
          colorValue: 0xFFFF5D8F,
          type: TxType.expense,
          monthlyBudget: 120),
      const ExpenseCategory(
          id: 'c_groceries',
          name: 'Groceries',
          iconKey: 'groceries',
          colorValue: 0xFF6BCB77,
          type: TxType.expense,
          monthlyBudget: 300),
      const ExpenseCategory(
          id: 'c_coffee',
          name: 'Coffee',
          iconKey: 'coffee',
          colorValue: 0xFFB08968,
          type: TxType.expense,
          monthlyBudget: 60),
      const ExpenseCategory(
          id: 'c_education',
          name: 'Education',
          iconKey: 'education',
          colorValue: 0xFF3D5A80,
          type: TxType.expense,
          monthlyBudget: 100),
      const ExpenseCategory(
          id: 'c_other_exp',
          name: 'Other',
          iconKey: 'other',
          colorValue: 0xFF8D99AE,
          type: TxType.expense,
          monthlyBudget: 100),
      const ExpenseCategory(
          id: 'c_salary',
          name: 'Salary',
          iconKey: 'salary',
          colorValue: 0xFF2EC4B6,
          type: TxType.income),
      const ExpenseCategory(
          id: 'c_freelance',
          name: 'Freelance',
          iconKey: 'freelance',
          colorValue: 0xFF5390D9,
          type: TxType.income),
      const ExpenseCategory(
          id: 'c_investment',
          name: 'Investment',
          iconKey: 'investment',
          colorValue: 0xFFF4A261,
          type: TxType.income),
      const ExpenseCategory(
          id: 'c_other_inc',
          name: 'Other Income',
          iconKey: 'other_income',
          colorValue: 0xFF80ED99,
          type: TxType.income),
    ];
