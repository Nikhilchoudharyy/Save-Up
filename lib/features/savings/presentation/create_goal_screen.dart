import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'goal_provider.dart';

class _GoalIcon {
  final String key;
  final IconData icon;
  const _GoalIcon(this.key, this.icon);
}

const _goalIcons = [
  _GoalIcon('phone', Icons.smartphone_outlined),
  _GoalIcon('laptop', Icons.laptop_mac_outlined),
  _GoalIcon('travel', Icons.flight_outlined),
  _GoalIcon('home', Icons.home_outlined),
  _GoalIcon('car', Icons.directions_car_outlined),
  _GoalIcon('education', Icons.school_outlined),
  _GoalIcon('gift', Icons.card_giftcard_outlined),
  _GoalIcon('camera', Icons.camera_alt_outlined),
  _GoalIcon('goal', Icons.flag_outlined),
];

class CreateGoalScreen extends ConsumerStatefulWidget {
  const CreateGoalScreen({super.key});

  @override
  ConsumerState<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends ConsumerState<CreateGoalScreen> {
  final _titleCtrl = TextEditingController();
  final _targetCtrl = TextEditingController();
  String _iconKey = 'goal';
  DateTime? _deadline;
  bool _loading = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    _targetCtrl.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final title = _titleCtrl.text.trim();
    final target = double.tryParse(_targetCtrl.text.trim());
    if (title.isEmpty || target == null || target <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a title and valid target')),
      );
      return;
    }
    setState(() => _loading = true);
    try {
      // Store icon key in emoji field (backward-compatible with model)
      await ref.read(goalRepositoryProvider).createGoal(
            title: title,
            targetAmount: target,
            deadline: _deadline,
            emoji: _iconKey,
          );
      if (mounted) Navigator.pop(context);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('New goal')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Goal name',
                  hintText: 'e.g. New phone',
                ),
                autofocus: true,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: _targetCtrl,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Target amount',
                  prefixText: '₹ ',
                ),
              ),
              const SizedBox(height: 20),

              Text('Icon', style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _goalIcons.map((gi) {
                  final selected = gi.key == _iconKey;
                  return GestureDetector(
                    onTap: () => setState(() => _iconKey = gi.key),
                    child: Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: selected
                            ? AppColors.text.withValues(alpha: 0.1)
                            : AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: selected
                              ? AppColors.text.withValues(alpha: 0.5)
                              : AppColors.border,
                        ),
                      ),
                      child: Icon(
                        gi.icon,
                        size: 22,
                        color: selected
                            ? AppColors.text
                            : AppColors.textSecondary,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),

              // Deadline
              GestureDetector(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate:
                        DateTime.now().add(const Duration(days: 30)),
                    firstDate: DateTime.now(),
                    lastDate: DateTime.now().add(const Duration(days: 3650)),
                  );
                  if (picked != null) setState(() => _deadline = picked);
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.md),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_today_outlined,
                          color: AppColors.textSecondary, size: 18),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Deadline (optional)',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: AppColors.textMuted,
                                fontSize: 11,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _deadline == null
                                  ? 'No deadline'
                                  : '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}',
                              style: theme.textTheme.titleSmall,
                            ),
                          ],
                        ),
                      ),
                      if (_deadline != null)
                        IconButton(
                          icon: const Icon(Icons.close,
                              size: 18, color: AppColors.textSecondary),
                          onPressed: () => setState(() => _deadline = null),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        )
                      else
                        const Icon(Icons.chevron_right,
                            color: AppColors.textSecondary, size: 20),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              FilledButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const SizedBox(
                        height: 18,
                        width: 18,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.bg,
                        ),
                      )
                    : const Text('Create goal'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}