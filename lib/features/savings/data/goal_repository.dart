import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../domain/savings_goal.dart';

class GoalRepository {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String get _uid => _auth.currentUser!.uid;

  CollectionReference<Map<String, dynamic>> get _goalRef =>
      _db.collection('users').doc(_uid).collection('goals');

  CollectionReference<Map<String, dynamic>> get _txRef =>
      _db.collection('users').doc(_uid).collection('transactions');

  Future<void> createGoal({
    required String title,
    required double targetAmount,
    DateTime? deadline,
    required String emoji,
  }) async {
    final goal = _goalRef.doc();
    await goal.set({
      'title': title,
      'targetAmount': targetAmount,
      'savedAmount': 0,
      'deadline': deadline == null ? null : Timestamp.fromDate(deadline),
      'emoji': emoji,
      'isCompleted': false,
    });
  }

  Future<void> addGoal(SavingsGoal goal) async {
    await _goalRef.doc(goal.id).set(goal.toMap());
  }

  Future<void> updateGoal(SavingsGoal goal) async {
    await _goalRef.doc(goal.id).set(goal.toMap(), SetOptions(merge: true));
  }

  Future<void> deleteGoal(String id) async {
    await _goalRef.doc(id).delete();
  }

  Future<void> deposit({
    required String goalId,
    required double amount,
  }) async {
    await _adjustSavedAmount(
      goalId: goalId,
      amount: amount,
      transactionType: 'deposit',
    );
  }

  Future<void> withdraw({
    required String goalId,
    required double amount,
  }) async {
    await _adjustSavedAmount(
      goalId: goalId,
      amount: amount,
      transactionType: 'withdrawal',
    );
  }

  Future<void> _adjustSavedAmount({
    required String goalId,
    required double amount,
    required String transactionType,
  }) async {
    final goalDoc = _goalRef.doc(goalId);
    final snapshot = await goalDoc.get();
    if (!snapshot.exists) return;

    final goal = SavingsGoal.fromMap(snapshot.id, snapshot.data()!);
    final delta = transactionType == 'withdrawal' ? -amount : amount;
    final savedAmount =
        (goal.savedAmount + delta).clamp(0.0, double.infinity).toDouble();
    final isCompleted = savedAmount >= goal.targetAmount;

    final batch = _db.batch();
    batch.update(goalDoc, {
      'savedAmount': savedAmount,
      'isCompleted': isCompleted,
    });
    batch.set(_txRef.doc(), {
      'amount': amount,
      'type': transactionType,
      'category': goal.title,
      'goalId': goalId,
      'date': Timestamp.now(),
      'note': null,
      'createdAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
  }

  Stream<List<SavingsGoal>> watchAll() {
    return _goalRef.snapshots().map(
          (snapshot) => snapshot.docs
              .map((doc) => SavingsGoal.fromMap(doc.id, doc.data()))
              .toList(),
        );
  }

  Stream<SavingsGoal?> watchOne(String id) {
    return _goalRef.doc(id).snapshots().map(
          (snapshot) => snapshot.exists
              ? SavingsGoal.fromMap(snapshot.id, snapshot.data()!)
              : null,
        );
  }
}
