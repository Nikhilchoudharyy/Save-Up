import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'package:firebase_auth/firebase_auth.dart';
import 'package:save_up/features/expenses/domain/transaction_model.dart';

class ExpenseRepository {
  final _db = FirebaseFirestore.instance;
  final _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _txRef =>
      _db.collection('users').doc(_uid).collection('transactions');

  Future<void> addExpense({
    required double amount,
    required String category,
    required DateTime date,
    String? note,
  }) async {
    await _txRef.add({
      'amount': amount,
      'type': TransactionType.expense.name,
      'category': category,
      'goalId': null,
      'date': Timestamp.fromDate(date),
      'note': note,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Stream<List<Transaction>> watchAll() {
    return _txRef.orderBy('date', descending: true).snapshots().map((snap) =>
        snap.docs.map((d) => Transaction.fromMap(d.id, d.data())).toList());
  }

  Future<void> delete(String id) => _txRef.doc(id).delete();
}
