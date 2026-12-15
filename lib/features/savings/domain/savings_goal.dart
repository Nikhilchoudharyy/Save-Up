import 'package:cloud_firestore/cloud_firestore.dart';

class SavingsGoal {
  final String id;
  final String title;
  final double targetAmount;
  final double savedAmount;
  final DateTime? deadline;
  final String emoji;
  final bool isCompleted;

  SavingsGoal({
    required this.id,
    required this.title,
    required this.targetAmount,
    required this.savedAmount,
    this.deadline,
    required this.emoji,
    this.isCompleted = false,
  });

  double get progress =>
      targetAmount == 0 ? 0 : (savedAmount / targetAmount).clamp(0.0, 1.0);

  double get remaining =>
      (targetAmount - savedAmount).clamp(0, double.infinity);

  bool get isDone => savedAmount >= targetAmount;

  int? get daysLeft => deadline?.difference(DateTime.now()).inDays;

  factory SavingsGoal.fromMap(String id, Map<String, dynamic> m) {
    return SavingsGoal(
      id: id,
      title: m['title'] ?? '',
      targetAmount: (m['targetAmount'] as num?)?.toDouble() ?? 0,
      savedAmount: (m['savedAmount'] as num?)?.toDouble() ?? 0,
      deadline: (m['deadline'] as Timestamp?)?.toDate(),
      emoji: m['emoji'] ?? '🎯',
      isCompleted: m['isCompleted'] as bool? ?? false,
    );
  }

  Map<String, dynamic> toMap() => {
        'title': title,
        'targetAmount': targetAmount,
        'savedAmount': savedAmount,
        'deadline': deadline == null ? null : Timestamp.fromDate(deadline!),
        'emoji': emoji,
        'isCompleted': isCompleted,
      };
}
