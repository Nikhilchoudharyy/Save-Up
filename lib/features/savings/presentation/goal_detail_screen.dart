import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:confetti/confetti.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/box_card.dart';
import '../../ai/ai_service.dart';
import '../domain/savings_goal.dart';
import 'goal_provider.dart';

class GoalDetailScreen extends ConsumerStatefulWidget {
  final String goalId;
  const GoalDetailScreen({super.key, required this.goalId});

  @override
  ConsumerState<GoalDetailScreen> createState() => _GoalDetailScreenState();
}

class _GoalDetailScreenState extends ConsumerState<GoalDetailScreen> {
  late final ConfettiController _confetti =
      ConfettiController(duration: const Duration(seconds: 2));

  String? _aiPlan;
  bool _aiLoading = false;
  bool _wasCompleted = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final goal = ref.read(goalByIdProvider(widget.goalId)).valueOrNull;
      if (goal != null) _wasCompleted = goal.isDone;
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    super.dispose();
  }

  IconData _iconForKey(String key) {
    switch (key) {
      case 'phone':
        return Icons.smartphone_outlined;
      case 'laptop':
        return Icons.laptop_mac_outlined;
      case 'travel':
        return Icons.flight_outlined;
      case 'home':
        return Icons.home_outlined;
      case 'car':
        return Icons.directions_car_outlined;
      case 'education':
        return Icons.school_outlined;
      case 'gift':
        return Icons.card_giftcard_outlined;
      case 'camera':
        return Icons.camera_alt_outlined;
      default:
        return Icons.flag_outlined;
    }
  }

  Future<void> _openAmountSheet({required bool isDeposit}) async {
    final goal = ref.read(goalByIdProvider(widget.goalId)).valueOrNull;
    if (goal == null) return;

    final ctrl = TextEditingController();
    double? quick;

    final amount = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
            left: 20,
            right: 20,
            top: 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Text(
                    isDeposit ? 'Add to goal' : 'Withdraw',
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close,
                        color: AppColors.textSecondary),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                isDeposit
                    ? 'How much are you adding?'
                    : 'Available: ${AppFormatters.money(goal.savedAmount)}',
                style: Theme.of(ctx).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),

              // Quick-pick amounts
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [100.0, 500.0, 1000.0, 2000.0].map((v) {
                  final selected = quick == v;
                  return GestureDetector(
                    onTap: () {
                      setSheetState(() => quick = v);
                      ctrl.text = v.toStringAsFixed(0);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.text.withValues(alpha: 0.1)
                            : AppColors.surfaceLight,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected
                              ? AppColors.text.withValues(alpha: 0.4)
                              : AppColors.border,
                        ),
                      ),
                      child: Text(
                        AppFormatters.money(v),
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                          color: selected
                              ? AppColors.text
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              TextField(
                controller: ctrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Custom amount',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () {
                  final v = double.tryParse(ctrl.text.trim());
                  if (v == null || v <= 0) return;
                  if (!isDeposit && v > goal.savedAmount) {
                    ScaffoldMessenger.of(ctx).showSnackBar(
                      const SnackBar(
                          content: Text('Cannot withdraw more than saved')),
                    );
                    return;
                  }
                  Navigator.pop(ctx, v);
                },
                child: Text(isDeposit ? 'Deposit' : 'Withdraw'),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );

    if (amount == null) return;

    try {
      final repo = ref.read(goalRepositoryProvider);
      if (isDeposit) {
        await repo.deposit(goalId: widget.goalId, amount: amount);
      } else {
        await repo.withdraw(goalId: widget.goalId, amount: amount);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    }
  }

  Future<void> _fetchAiPlan(SavingsGoal goal) async {
    setState(() => _aiLoading = true);
    final plan = await AIService().getGoalPlan(goal);
    if (mounted) {
      setState(() {
        _aiPlan = plan;
        _aiLoading = false;
      });
    }
  }

  Future<void> _confirmDelete() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Delete goal?'),
        content: const Text(
            'This removes the goal. Deposits remain in your transaction history.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(goalRepositoryProvider).deleteGoal(widget.goalId);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final goalAsync = ref.watch(goalByIdProvider(widget.goalId));

    return Scaffold(
      body: Stack(
        children: [
          goalAsync.when(
            loading: () => const Center(
              child: CircularProgressIndicator(color: AppColors.text),
            ),
            error: (e, _) => Center(child: Text('Error: $e')),
            data: (goal) {
              if (goal == null) {
                return const Center(child: Text('Goal not found'));
              }

              if (goal.isDone && !_wasCompleted) {
                _wasCompleted = true;
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  _confetti.play();
                });
              }

              return _buildBody(goal, Theme.of(context));
            },
          ),
          Align(
            alignment: Alignment.topCenter,
            child: ConfettiWidget(
              confettiController: _confetti,
              blastDirectionality: BlastDirectionality.explosive,
              emissionFrequency: 0.05,
              numberOfParticles: 25,
              gravity: 0.2,
              colors: const [
                Colors.white,
                AppColors.success,
                AppColors.textSecondary,
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(SavingsGoal goal, ThemeData theme) {
    final percent = (goal.progress * 100).toStringAsFixed(0);
    final icon = _iconForKey(goal.emoji);

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: _confirmDelete,
              ),
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Icon + title
                  Center(
                    child: Column(
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: AppColors.surface,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Icon(icon,
                              size: 30, color: AppColors.text),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          goal.title,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 6),
                        if (goal.isDone)
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.success.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(Icons.check_circle,
                                    size: 14, color: AppColors.success),
                                SizedBox(width: 4),
                                Text(
                                  'Completed',
                                  style: TextStyle(
                                    color: AppColors.success,
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (goal.daysLeft != null)
                          Text(
                            goal.daysLeft! < 0
                                ? 'Overdue by ${goal.daysLeft!.abs()} days'
                                : '${goal.daysLeft} days left',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Progress card
                  BoxCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              'Progress',
                              style: theme.textTheme.titleSmall,
                            ),
                            const Spacer(),
                            Text(
                              '$percent%',
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.5,
                                color: goal.isDone
                                    ? AppColors.success
                                    : AppColors.text,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Container(
                            height: 10,
                            color: AppColors.border,
                            child: FractionallySizedBox(
                              alignment: Alignment.centerLeft,
                              widthFactor: goal.progress.clamp(0.0, 1.0),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: goal.isDone
                                      ? AppColors.success
                                      : AppColors.text,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _infoCol(
                                  theme,
                                  'Saved',
                                  AppFormatters.money(goal.savedAmount),
                                  AppColors.text),
                            ),
                            Expanded(
                              child: _infoCol(
                                  theme,
                                  'Target',
                                  AppFormatters.money(goal.targetAmount),
                                  AppColors.textSecondary),
                            ),
                            Expanded(
                              child: _infoCol(
                                  theme,
                                  'Remaining',
                                  AppFormatters.money(goal.remaining),
                                  AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Buttons
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: goal.isDone
                              ? null
                              : () => _openAmountSheet(isDeposit: true),
                          icon: const Icon(Icons.add, size: 18),
                          label: const Text('Deposit'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: goal.savedAmount <= 0
                              ? null
                              : () => _openAmountSheet(isDeposit: false),
                          icon: const Icon(Icons.remove, size: 18),
                          label: const Text('Withdraw'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // AI coach card
                  BoxCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.auto_awesome_outlined,
                                size: 16, color: AppColors.textSecondary),
                            const SizedBox(width: 8),
                            Text(
                              'Goal coach',
                              style: theme.textTheme.titleSmall
                                  ?.copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        if (_aiLoading)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 4),
                            child: LinearProgressIndicator(
                              minHeight: 2,
                              backgroundColor: AppColors.border,
                              color: AppColors.text,
                            ),
                          )
                        else if (_aiPlan != null)
                          Text(
                            _aiPlan!,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(height: 1.5),
                          )
                        else
                          Text(
                            'Get a personalized plan to reach this goal faster.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: AppColors.textSecondary,
                              height: 1.5,
                            ),
                          ),
                        const SizedBox(height: 14),
                        FilledButton(
                          onPressed:
                              _aiLoading ? null : () => _fetchAiPlan(goal),
                          style: FilledButton.styleFrom(
                            minimumSize: const Size(0, 42),
                            padding:
                                const EdgeInsets.symmetric(horizontal: 16),
                          ),
                          child: Text(_aiPlan == null ? 'Get plan' : 'Refresh'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCol(
      ThemeData theme, String label, String value, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.bodySmall
              ?.copyWith(color: AppColors.textMuted, fontSize: 11),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            fontSize: 13,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}