import '../expenses/domain/transaction_model.dart';
import '../savings/domain/savings_goal.dart';

class AIService {
  Future<String> getSpendingInsight({
    required List<Transaction> transactions,
    required List<SavingsGoal> goals,
  }) async {
    await Future.delayed(const Duration(milliseconds: 800));
    if (transactions.isEmpty) {
      return 'Add a few expenses to unlock personalized insights. 📊';
    }
    final foodTotal = transactions
        .where((t) => t.category == 'Food')
        .fold<double>(0, (s, t) => s + t.amount);
    if (foodTotal > 1000) {
      return 'You spent ₹${foodTotal.toStringAsFixed(0)} on food. '
          'Cooking twice a week could save you ₹${(foodTotal * 0.3).toStringAsFixed(0)} — enough to boost your goals!';
    }
    return 'Nice tracking! Keep logging expenses to spot patterns '
        'and reach your savings goals faster. 💪';
  }

  Future<String> getGoalPlan(SavingsGoal goal) async {
    await Future.delayed(const Duration(milliseconds: 800));
    final days = goal.daysLeft ?? 30;
    final remaining = goal.remaining;
    if (remaining <= 0) {
      return '🎉 You did it! Consider creating a new goal to keep the momentum.';
    }
    final perDay = remaining / (days > 0 ? days : 30);
    return 'To save ₹${remaining.toStringAsFixed(0)} in $days days, '
        'set aside about ₹${perDay.toStringAsFixed(0)} per day. '
        'Start small — even ₹100/day adds up fast! 🚀';
  }
}