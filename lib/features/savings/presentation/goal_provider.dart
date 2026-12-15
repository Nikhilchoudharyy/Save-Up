import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/goal_repository.dart';
import '../domain/savings_goal.dart';
import '../../auth/presentation/auth_provider.dart';

final goalRepositoryProvider = Provider((_) => GoalRepository());

final goalsProvider = StreamProvider<List<SavingsGoal>>((ref) {
  ref.watch(authStateProvider);
  return ref.watch(goalRepositoryProvider).watchAll();
});

final goalByIdProvider = StreamProvider.family<SavingsGoal?, String>((ref, id) {
  return ref.watch(goalRepositoryProvider).watchOne(id);
});
