import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/categories.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/widgets/box_card.dart';
import '../../../shared/widgets/section_header.dart';
import '../../../shared/widgets/stat_card.dart';
import '../../expenses/presentation/expense_provider.dart';
import '../../expenses/domain/transaction_model.dart';
import '../../savings/presentation/goal_provider.dart';
import '../../ai/ai_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  final VoidCallback? onProfileTap;
  const HomeScreen({super.key, this.onProfileTap});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  String? _aiInsight;
  bool _aiLoading = false;

  // ── Month selector state ──────────────────────────────
  late DateTime _selectedMonth;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedMonth = DateTime(now.year, now.month);
  }

  bool get _isCurrentMonth {
    final now = DateTime.now();
    return _selectedMonth.year == now.year &&
        _selectedMonth.month == now.month;
  }

  void _prevMonth() {
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month - 1);
    });
  }

  void _nextMonth() {
    if (_isCurrentMonth) return;
    setState(() {
      _selectedMonth =
          DateTime(_selectedMonth.year, _selectedMonth.month + 1);
    });
  }

  Future<void> _fetchInsight() async {
    setState(() => _aiLoading = true);
    final txs = ref.read(transactionsProvider).valueOrNull ?? [];
    final goals = ref.read(goalsProvider).valueOrNull ?? [];
    final insight = await AIService().getSpendingInsight(
      transactions: txs,
      goals: goals,
    );
    if (mounted) {
      setState(() {
        _aiInsight = insight;
        _aiLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final txs = ref.watch(transactionsProvider).valueOrNull ?? [];
    final expenses =
        txs.where((t) => t.type == TransactionType.expense).toList();
    final goals = ref.watch(goalsProvider).valueOrNull ?? [];

    // Expenses for the SELECTED month
    final monthExpenses = expenses
        .where((e) =>
            e.date.month == _selectedMonth.month &&
            e.date.year == _selectedMonth.year)
        .toList();

    final spentThisMonth =
        monthExpenses.fold<double>(0, (s, e) => s + e.amount);
    final totalSaved = goals.fold<double>(0, (s, g) => s + g.savedAmount);

    final Map<String, double> byCategory = {};
    for (final e in monthExpenses) {
      byCategory[e.category ?? 'Other'] =
          (byCategory[e.category ?? 'Other'] ?? 0) + e.amount;
    }

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.text,
          backgroundColor: AppColors.surface,
          onRefresh: () async {
            await Future.delayed(const Duration(milliseconds: 500));
          },
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
            children: [
              // ── Header ──────────────────────────────
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _greeting(),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Overview',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  GestureDetector(
                    onTap: widget.onProfileTap,
                    child: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Icon(
                        Icons.person_outline,
                        color: AppColors.text,
                        size: 20,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // ── Month selector ──────────────────────
              _MonthSelector(
                month: _selectedMonth,
                canGoNext: !_isCurrentMonth,
                onPrev: _prevMonth,
                onNext: _nextMonth,
              ),

              const SizedBox(height: 20),

              // ── Hero card ───────────────────────────
              BoxCard(
                padding: const EdgeInsets.all(22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total saved',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppFormatters.money(totalSaved),
                      style: theme.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.2,
                        fontSize: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Divider(),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _isCurrentMonth
                                    ? 'Spent this month'
                                    : 'Spent in ${AppFormatters.monthYear(_selectedMonth)}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: AppColors.textSecondary,
                                  fontSize: 12,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                AppFormatters.money(spentThisMonth),
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 1,
                          height: 34,
                          color: AppColors.border,
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(left: 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Active goals',
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.textSecondary,
                                    fontSize: 12,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${goals.where((g) => !g.isDone).length}',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // ── Stat cards ──────────────────────────
              Row(
                children: [
                  Expanded(
                    child: SizedBox(
                      height: 124,
                      child: StatCard(
                        label: _isCurrentMonth
                            ? 'This month'
                            : AppFormatters.monthYear(_selectedMonth),
                        value: AppFormatters.money(spentThisMonth),
                        icon: Icons.trending_down,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: SizedBox(
                      height: 124,
                      child: StatCard(
                        label: 'Transactions',
                        value: '${monthExpenses.length}',
                        icon: Icons.receipt_long_outlined,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 28),

              // ── Smart insight ───────────────────────
              _AIInsightCard(
                insight: _aiInsight,
                loading: _aiLoading,
                onFetch: _fetchInsight,
              ),

              const SizedBox(height: 28),

              // ── Spending breakdown ──────────────────
              if (byCategory.isNotEmpty) ...[
                SectionHeader(
                  title: _isCurrentMonth
                      ? 'Spending breakdown'
                      : 'Breakdown · ${AppFormatters.monthYear(_selectedMonth)}',
                ),
                const SizedBox(height: 12),
                BoxCard(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    height: 200,
                    child: Row(
                      children: [
                        Expanded(
                          child: PieChart(
                            PieChartData(
                              sectionsSpace: 2,
                              centerSpaceRadius: 42,
                              sections: byCategory.entries.map((entry) {
                                final idx = expenseCategories
                                    .indexWhere((c) => c.name == entry.key);
                                final color = idx >= 0
                                    ? expenseCategories[idx].color
                                    : AppColors.textMuted;
                                return PieChartSectionData(
                                  value: entry.value,
                                  color: color,
                                  title: '',
                                  radius: 46,
                                );
                              }).toList(),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: byCategory.entries.map((e) {
                            final idx = expenseCategories
                                .indexWhere((c) => c.name == e.key);
                            final color = idx >= 0
                                ? expenseCategories[idx].color
                                : AppColors.textMuted;
                            return Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    width: 8,
                                    height: 8,
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    e.key,
                                    style: theme.textTheme.bodySmall
                                        ?.copyWith(fontSize: 12),
                                  ),
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 28),
              ] else ...[
                // Empty state for month with no expenses
                BoxCard(
                  padding: const EdgeInsets.symmetric(
                      vertical: 32, horizontal: 20),
                  child: Column(
                    children: [
                      const Icon(Icons.pie_chart_outline,
                          size: 36, color: AppColors.textMuted),
                      const SizedBox(height: 10),
                      Text(
                        'No spending recorded',
                        style: theme.textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isCurrentMonth
                            ? 'Add an expense to see your breakdown.'
                            : 'Nothing logged in ${AppFormatters.monthYear(_selectedMonth)}.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall
                            ?.copyWith(color: AppColors.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
              ],

              // ── Recent activity (for selected month) ──
              const SectionHeader(title: 'Recent activity'),
              const SizedBox(height: 12),
              if (monthExpenses.isEmpty)
                _emptyActivity(theme)
              else
                BoxCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: monthExpenses
                        .take(5)
                        .map((t) => _activityTile(t, theme))
                        .toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _activityTile(Transaction t, ThemeData theme) {
    final catIdx = expenseCategories.indexWhere((c) => c.name == t.category);
    final catColor = catIdx >= 0
        ? expenseCategories[catIdx].color
        : AppColors.textSecondary;
    final icon =
        catIdx >= 0 ? expenseCategories[catIdx].icon : Icons.receipt_long_outlined;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: catColor.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 17, color: catColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t.category ?? 'Expense',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 13.5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppFormatters.date(t.date),
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontSize: 11,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '-${AppFormatters.money(t.amount)}',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w700,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyActivity(ThemeData theme) {
    return BoxCard(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
      child: Column(
        children: [
          const Icon(Icons.receipt_long_outlined,
              size: 36, color: AppColors.textMuted),
          const SizedBox(height: 10),
          Text('No activity', style: theme.textTheme.titleSmall),
          const SizedBox(height: 4),
          Text(
            _isCurrentMonth
                ? 'Add your first expense to get started.'
                : 'Nothing logged in ${AppFormatters.monthYear(_selectedMonth)}.',
            style: theme.textTheme.bodySmall
                ?.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 17) return 'Good afternoon';
    return 'Good evening';
  }
}

// ─────────────────────────────────────────────────────────
// Month selector widget
// ─────────────────────────────────────────────────────────
class _MonthSelector extends StatelessWidget {
  final DateTime month;
  final bool canGoNext;
  final VoidCallback onPrev;
  final VoidCallback onNext;

  const _MonthSelector({
    required this.month,
    required this.canGoNext,
    required this.onPrev,
    required this.onNext,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BoxCard(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      child: Row(
        children: [
          IconButton(
            onPressed: onPrev,
            icon: const Icon(Icons.chevron_left, size: 22),
            color: AppColors.text,
            splashRadius: 20,
          ),
          Expanded(
            child: Center(
              child: Text(
                AppFormatters.monthYear(month),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          IconButton(
            onPressed: canGoNext ? onNext : null,
            icon: const Icon(Icons.chevron_right, size: 22),
            color: canGoNext ? AppColors.text : AppColors.textMuted,
            splashRadius: 20,
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────
// AI Insight card (unchanged)
// ─────────────────────────────────────────────────────────
class _AIInsightCard extends StatelessWidget {
  final String? insight;
  final bool loading;
  final VoidCallback onFetch;

  const _AIInsightCard({
    required this.insight,
    required this.loading,
    required this.onFetch,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BoxCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.auto_awesome_outlined,
                  size: 16, color: AppColors.textSecondary),
              const SizedBox(width: 8),
              Text(
                'Smart insight',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              if (insight != null)
                IconButton(
                  onPressed: loading ? null : onFetch,
                  icon: const Icon(Icons.refresh,
                      size: 18, color: AppColors.textSecondary),
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                ),
            ],
          ),
          const SizedBox(height: 14),
          if (loading)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: LinearProgressIndicator(
                minHeight: 2,
                backgroundColor: AppColors.border,
                color: AppColors.text,
              ),
            )
          else if (insight != null)
            Text(
              insight!,
              style: theme.textTheme.bodyMedium?.copyWith(height: 1.5),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Get a personalized tip based on your spending and goals.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: onFetch,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size(0, 42),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  child: const Text('Analyze spending'),
                ),
              ],
            ),
        ],
      ),
    );
  }
}