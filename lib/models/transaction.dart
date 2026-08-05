import 'category.dart';

enum PaymentMethod { cash, card, bankTransfer, eWallet }

extension PaymentMethodLabel on PaymentMethod {
  String get label {
    switch (this) {
      case PaymentMethod.cash:
        return 'Cash';
      case PaymentMethod.card:
        return 'Card';
      case PaymentMethod.bankTransfer:
        return 'Bank Transfer';
      case PaymentMethod.eWallet:
        return 'e-Wallet';
    }
  }
}

class ExpenseTransaction {
  final String id;
  final String title;
  final double amount;
  final String categoryId;
  final DateTime date;
  final TxType type;
  final String? note;
  final PaymentMethod paymentMethod;
  final bool isRecurring;

  const ExpenseTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.categoryId,
    required this.date,
    required this.type,
    this.note,
    this.paymentMethod = PaymentMethod.cash,
    this.isRecurring = false,
  });

  ExpenseTransaction copyWith({
    String? title,
    double? amount,
    String? categoryId,
    DateTime? date,
    TxType? type,
    String? note,
    PaymentMethod? paymentMethod,
    bool? isRecurring,
  }) {
    return ExpenseTransaction(
      id: id,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      categoryId: categoryId ?? this.categoryId,
      date: date ?? this.date,
      type: type ?? this.type,
      note: note ?? this.note,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      isRecurring: isRecurring ?? this.isRecurring,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'amount': amount,
        'categoryId': categoryId,
        'date': date.toIso8601String(),
        'type': type.name,
        'note': note,
        'paymentMethod': paymentMethod.name,
        'isRecurring': isRecurring,
      };

  factory ExpenseTransaction.fromJson(Map<String, dynamic> json) {
    return ExpenseTransaction(
      id: json['id'],
      title: json['title'],
      amount: (json['amount'] as num).toDouble(),
      categoryId: json['categoryId'],
      date: DateTime.parse(json['date']),
      type: TxType.values.firstWhere((t) => t.name == json['type']),
      note: json['note'],
      paymentMethod: PaymentMethod.values
          .firstWhere((p) => p.name == (json['paymentMethod'] ?? 'cash')),
      isRecurring: json['isRecurring'] ?? false,
    );
  }
}
