import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../database/category_dao.dart';
import '../database/expense_dao.dart';
import '../database/income_dao.dart';
import '../models/category.dart';
import '../models/income.dart';
import '../widgets/money.dart';

enum _TransactionKind { all, income, expenses }

class TransactionHistoryScreen extends StatefulWidget {
  const TransactionHistoryScreen({super.key});

  @override
  State<TransactionHistoryScreen> createState() =>
      _TransactionHistoryScreenState();
}

class _TransactionHistoryScreenState extends State<TransactionHistoryScreen> {
  final _searchController = TextEditingController();
  _TransactionKind _kind = _TransactionKind.all;
  int _categoryId = 0;
  DateTimeRange? _dateRange;
  List<Category> _categories = const [];
  List<_HistoryEntry> _entries = const [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_applyFilters);
    _load();
  }

  @override
  void dispose() {
    _searchController
      ..removeListener(_applyFilters)
      ..dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final allStart = DateTime(1900);
      final allEnd = DateTime(2100, 12, 31, 23, 59, 59, 999);
      final rangeStart = _dateRange == null
          ? allStart
          : DateTime(
              _dateRange!.start.year,
              _dateRange!.start.month,
              _dateRange!.start.day,
            );
      final rangeEnd = _dateRange == null
          ? allEnd
          : DateTime(
              _dateRange!.end.year,
              _dateRange!.end.month,
              _dateRange!.end.day,
              23,
              59,
              59,
              999,
            );

      final categories = await CategoryDao().getAllCategories();
      final expenses = await ExpenseDao().getExpensesWithCategoryInRange(
        rangeStart,
        rangeEnd,
      );
      final incomes = await IncomeDao().getIncomeInRange(rangeStart, rangeEnd);
      final entries = <_HistoryEntry>[
        for (final income in incomes) _HistoryEntry.fromIncome(income),
        for (final expense in expenses) _HistoryEntry.fromExpense(expense),
      ]..sort((a, b) => b.date.compareTo(a.date));

      if (!mounted) return;
      setState(() {
        _categories = categories;
        _entries = entries;
        _loading = false;
      });
      _applyFilters();
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Transaction history could not be loaded. Pull down to retry.';
        _loading = false;
      });
    }
  }

  void _applyFilters() {
    if (!mounted || _loading) return;
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _visibleEntries = _entries.where((entry) {
        final matchesKind = switch (_kind) {
          _TransactionKind.all => true,
          _TransactionKind.income => entry.isIncome,
          _TransactionKind.expenses => !entry.isIncome,
        };
        final matchesCategory =
            _categoryId == 0 || entry.categoryId == _categoryId;
        final matchesSearch = query.isEmpty ||
            entry.searchText.toLowerCase().contains(query);
        return matchesKind && matchesCategory && matchesSearch;
      }).toList();
    });
  }

  List<_HistoryEntry> _visibleEntries = const [];

  Future<void> _chooseDateRange() async {
    final now = DateTime.now();
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
      initialDateRange: _dateRange ?? DateTimeRange(
        start: DateTime(now.year, now.month, 1),
        end: DateTime(now.year, now.month, now.day),
      ),
      helpText: 'Filter transaction dates',
    );
    if (range == null || !mounted) return;
    setState(() => _dateRange = range);
    _load();
  }

  void _clearDateRange() {
    setState(() => _dateRange = null);
    _load();
  }

  String get _dateLabel {
    final range = _dateRange;
    if (range == null) return 'All dates';
    final format = DateFormat('MMM d, yyyy');
    if (DateUtils.isSameDay(range.start, range.end)) {
      return format.format(range.start);
    }
    return '${format.format(range.start)} – ${format.format(range.end)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaction History')),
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
                      TextField(
                        controller: _searchController,
                        decoration: InputDecoration(
                          labelText: 'Search transactions',
                          hintText: 'Source, note, or category',
                          prefixIcon: const Icon(Icons.search),
                          suffixIcon: _searchController.text.isEmpty
                              ? null
                              : IconButton(
                                  onPressed: _searchController.clear,
                                  icon: const Icon(Icons.clear),
                                  tooltip: 'Clear search',
                                ),
                          border: const OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SegmentedButton<_TransactionKind>(
                        segments: const [
                          ButtonSegment(
                            value: _TransactionKind.all,
                            label: Text('All'),
                          ),
                          ButtonSegment(
                            value: _TransactionKind.income,
                            label: Text('Income'),
                          ),
                          ButtonSegment(
                            value: _TransactionKind.expenses,
                            label: Text('Expenses'),
                          ),
                        ],
                        selected: {_kind},
                        onSelectionChanged: (selection) {
                          setState(() => _kind = selection.first);
                          _applyFilters();
                        },
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<int>(
                        initialValue: _categoryId,
                        decoration: const InputDecoration(
                          labelText: 'Category',
                          border: OutlineInputBorder(),
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: 0,
                            child: Text('All categories'),
                          ),
                          ..._categories.map(
                            (category) => DropdownMenuItem<int>(
                              value: category.id,
                              child: Text(category.name),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          setState(() => _categoryId = value ?? 0);
                          _applyFilters();
                        },
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: _chooseDateRange,
                          icon: const Icon(Icons.date_range),
                          label: Text(_dateLabel),
                        ),
                      ),
                      if (_dateRange != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed: _clearDateRange,
                            icon: const Icon(Icons.clear, size: 18),
                            label: const Text('Clear date filter'),
                          ),
                        ),
                      const SizedBox(height: 12),
                      Text(
                        '${_visibleEntries.length} transaction${_visibleEntries.length == 1 ? '' : 's'}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 4),
                      if (_visibleEntries.isEmpty)
                        const Card(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: Text(
                              'No transactions match these filters.',
                              textAlign: TextAlign.center,
                            ),
                          ),
                        )
                      else
                        ..._visibleEntries.map((entry) => _EntryTile(entry: entry)),
                    ],
                  ),
                ),
    );
  }
}

class _HistoryEntry {
  const _HistoryEntry({
    required this.date,
    required this.amount,
    required this.title,
    required this.subtitle,
    required this.isIncome,
    this.categoryId,
  });

  final DateTime date;
  final double amount;
  final String title;
  final String subtitle;
  final bool isIncome;
  final int? categoryId;

  String get searchText => '$title $subtitle';

  factory _HistoryEntry.fromIncome(Income income) => _HistoryEntry(
        date: income.date,
        amount: income.amount,
        title: income.source,
        subtitle: income.recurring ? 'Recurring income' : 'One-time income',
        isIncome: true,
      );

  factory _HistoryEntry.fromExpense(ExpenseWithCategory expense) =>
      _HistoryEntry(
        date: expense.expense.date,
        amount: expense.expense.amount,
        title: (expense.expense.note?.trim().isNotEmpty ?? false)
            ? expense.expense.note!.trim()
            : expense.categoryName,
        subtitle: '${expense.categoryName} · '
            '${expense.categoryType == CategoryType.necessary.value ? 'Necessary' : 'Discretionary'}',
        isIncome: false,
        categoryId: expense.expense.categoryId,
      );
}

class _EntryTile extends StatelessWidget {
  const _EntryTile({required this.entry});

  final _HistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final color = entry.isIncome ? Colors.green : Colors.deepOrange;
    final sign = entry.isIncome ? '+' : '−';
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 5),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.12),
          foregroundColor: color,
          child: Icon(entry.isIncome ? Icons.south_west : Icons.north_east),
        ),
        title: Text(entry.title, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${entry.subtitle}\n${DateFormat('MMM d, yyyy').format(entry.date)}',
        ),
        isThreeLine: true,
        trailing: Text(
          '$sign${formatMoney(entry.amount)}',
          style: TextStyle(fontWeight: FontWeight.bold, color: color),
        ),
      ),
    );
  }
}
