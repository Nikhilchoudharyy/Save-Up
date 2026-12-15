import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/expense_repository.dart';
import '../domain/transaction_model.dart';
import '../../auth/presentation/auth_provider.dart';

final expenseRepositoryProvider = Provider((_) => ExpenseRepository());

final transactionsProvider = StreamProvider<List<Transaction>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(expenseRepositoryProvider).watchAll();
});

/// Synchronous list of only expenses (filters deposits/withdrawals).
/// Falls back to empty list while loading.
final expensesOnlyProvider = Provider<List<Transaction>>((ref) {
  final async = ref.watch(transactionsProvider);
  return async.maybeWhen(
    data: (txs) =>
        txs.where((t) => t.type == TransactionType.expense).toList(),
    orElse: () => const [],
  );
});