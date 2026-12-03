import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/reports_dao.dart';
import '../database/settings_dao.dart';
import '../models/category.dart';
import '../widgets/money.dart';

enum _ReportPeriod { thisMonth, allTime }

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key, this.reportsDao});

  final ReportsDao? reportsDao;

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  _ReportPeriod _period = _ReportPeriod.thisMonth;
  bool _loading = true;
  String? _error;
  List<CategoryTotal> _categories = const [];
  NecessaryVsDiscretionary _breakdown = const NecessaryVsDiscretionary(
    necessary: 0,
    discretionary: 0,
  );
  List<MonthlyTotal> _months = const [];
  double _expectedMonthlyIncome = 0;

  ReportsDao get _dao => widget.reportsDao ?? ReportsDao();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final now = DateTime.now();
      final start = _period == _ReportPeriod.thisMonth
          ? DateTime(now.year, now.month)
          : null;
      final end = _period == _ReportPeriod.thisMonth
          ? DateTime(now.year, now.month + 1)
              .subtract(const Duration(milliseconds: 1))
          : null;
      final categories = await _dao.getTotalsByCategory(start: start, end: end);
      final breakdown = await _dao.getNecessaryVsDiscretionary(
        start: start,
        end: end,
      );
      final months = await _dao.getMonthlyTotals(months: 6);
      final expectedMonthlyIncome = await SettingsDao().getMonthlyIncome();
      if (!mounted) return;
      setState(() {
        _categories = categories;
        _breakdown = breakdown;
        _months = months;
        _expectedMonthlyIncome = expectedMonthlyIncome;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Reports could not be loaded. Pull down to try again.';
        _loading = false;
      });
    }
  }

  void _setPeriod(_ReportPeriod period) {
    if (_period == period) return;
    setState(() => _period = period);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(_error!, textAlign: TextAlign.center),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    children: [
                      SegmentedButton<_ReportPeriod>(
                        segments: const [
                          ButtonSegment(
                            value: _ReportPeriod.thisMonth,
                            label: Text('This month'),
                            icon: Icon(Icons.calendar_month),
                          ),
                          ButtonSegment(
                            value: _ReportPeriod.allTime,
                            label: Text('All time'),
                            icon: Icon(Icons.all_inclusive),
                          ),
                        ],
                        selected: {_period},
                        onSelectionChanged: (selection) =>
                            _setPeriod(selection.first),
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Spending summary',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      _SummaryCard(
                        title: 'Necessary spending',
                        value: _breakdown.necessary,
                        color: Colors.blue,
                        icon: Icons.check_circle_outline,
                      ),
                      const SizedBox(height: 10),
                      _SummaryCard(
                        title: 'Discretionary spending',
                        value: _breakdown.discretionary,
                        color: Colors.deepOrange,
                        icon: Icons.shopping_bag_outlined,
                      ),
                      const SizedBox(height: 10),
                      _SummaryCard(
                        title: 'Total spending',
                        value: _breakdown.total,
                        color: theme.colorScheme.primary,
                        icon: Icons.account_balance_wallet_outlined,
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Spending by category',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (_categories.isEmpty || _breakdown.total == 0)
                        const _EmptyReport(
                          message: 'No spending recorded for this period yet.',
                        )
                      else
                        ..._categories.map((category) => _CategoryRow(
                              category: category,
                              maxTotal: _categories.fold<double>(
                                0,
                                (max, item) => item.total > max ? item.total : max,
                              ),
                            )),
                      const SizedBox(height: 28),
                      Text(
                        'Monthly spending',
                        style: theme.textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Expense totals for the latest six calendar months.',
                        style: theme.textTheme.bodySmall,
                      ),
                      const SizedBox(height: 10),
                      _MonthlyTotals(months: _months),
                      if (_expectedMonthlyIncome > 0) ...[
                        const SizedBox(height: 16),
                        Card(
                          child: ListTile(
                            leading: const Icon(Icons.savings_outlined),
                            title: const Text('Expected monthly income'),
                            subtitle: const Text(
                              'Planning estimate from first-run setup; not a transaction.',
                            ),
                            trailing: Text(
                              formatMoney(_expectedMonthlyIncome),
                              style: const TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String title;
  final double value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          foregroundColor: color,
          child: Icon(icon),
        ),
        title: Text(title),
        trailing: Text(
          formatMoney(value),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({required this.category, required this.maxTotal});

  final CategoryTotal category;
  final double maxTotal;

  @override
  Widget build(BuildContext context) {
    final color = category.categoryType == CategoryType.necessary
        ? Colors.blue
        : Colors.deepOrange;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(category.categoryName)),
              Text(
                formatMoney(category.total),
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ],
          ),
          const SizedBox(height: 6),
          LinearProgressIndicator(
          value: maxTotal <= 0
              ? 0.0
              : (category.total / maxTotal).clamp(0.0, 1.0).toDouble(),
            color: color,
            backgroundColor: color.withValues(alpha: 0.12),
            minHeight: 6,
            borderRadius: BorderRadius.circular(8),
          ),
        ],
      ),
    );
  }
}

class _MonthlyTotals extends StatelessWidget {
  const _MonthlyTotals({required this.months});

  final List<MonthlyTotal> months;

  @override
  Widget build(BuildContext context) {
    if (months.isEmpty) {
      return const _EmptyReport(message: 'Monthly totals are not available.');
    }
    final maxTotal = months.fold<double>(
      0,
      (max, month) => month.total > max ? month.total : max,
    );
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: months.map((month) {
            final ratio = maxTotal <= 0 ? 0.0 : month.total / maxTotal;
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 7),
              child: Row(
                children: [
                  SizedBox(
                    width: 58,
                    child: Text(DateFormat('MMM yy').format(month.month)),
                  ),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 8,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  const SizedBox(width: 12),
                  SizedBox(
                    width: 86,
                    child: Text(
                      formatMoney(month.total),
                      textAlign: TextAlign.end,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}

class _EmptyReport extends StatelessWidget {
  const _EmptyReport({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Text(message, textAlign: TextAlign.center),
      ),
    );
  }
}
