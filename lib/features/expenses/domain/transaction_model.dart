import 'package:cloud_firestore/cloud_firestore.dart';

enum TransactionType { expense, deposit, withdrawal }

class Transaction {
  final String id;
  final double amount;
  final TransactionType type;
  final String? category;
  final String? goalId;
  final DateTime date;
  final String? note;

  Transaction({
    required this.id,
    required this.amount,
    required this.type,
    this.category,
    this.goalId,
    required this.date,
    this.note,
  });

  factory Transaction.fromMap(String id, Map<String, dynamic> m) {
    return Transaction(
      id: id,
      amount: (m['amount'] as num).toDouble(),
      type: TransactionType.values.firstWhere(
        (e) => e.name == (m['type'] ?? 'expense'),
        orElse: () => TransactionType.expense,
      ),
      category: m['category'] as String?,
      goalId: m['goalId'] as String?,
      date: (m['date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      note: m['note'] as String?,
    );
  }

  Map<String, dynamic> toMap() => {
        'amount': amount,
        'type': type.name,
        'category': category,
        'goalId': goalId,
        'date': Timestamp.fromDate(date),
        'note': note,
      };
}
