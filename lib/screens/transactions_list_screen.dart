import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/transaction_item.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/navigation.dart';
import '../utils/responsive.dart';
import '../widgets/empty_state.dart';
import '../widgets/transaction_tile.dart';
import 'transaction_detail_screen.dart';

enum _Period { all, last7, thisMonth, last30 }

const _periodLabels = {
  _Period.all: 'Semua waktu',
  _Period.last7: '7 hari terakhir',
  _Period.thisMonth: 'Bulan ini',
  _Period.last30: '30 hari terakhir',
};

const _scopeLabels = {
  'Semua': 'Semua dana',
  'Bisnis': 'Bisnis',
  'Pribadi': 'Pribadi',
};

class TransactionsListScreen extends StatefulWidget {
  const TransactionsListScreen({super.key});

  @override
  State<TransactionsListScreen> createState() => _TransactionsListScreenState();
}

class _TransactionsListScreenState extends State<TransactionsListScreen> {
  String _categoryFilter = 'Semua';
  String _scope = 'Semua';
  String _query = '';
  _Period _period = _Period.all;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  int get _activeFilterCount =>
      (_categoryFilter != 'Semua' ? 1 : 0) + (_scope != 'Semua' ? 1 : 0) + (_period != _Period.all ? 1 : 0);

  bool _inPeriod(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final day = DateTime(date.year, date.month, date.day);
    return switch (_period) {
      _Period.all => true,
      _Period.thisMonth => date.year == now.year && date.month == now.month,
      _Period.last7 => !day.isAfter(today) && !day.isBefore(DateTime(today.year, today.month, today.day - 6)),
      _Period.last30 => !day.isAfter(today) && !day.isBefore(DateTime(today.year, today.month, today.day - 29)),
    };
  }

  List<TransactionItem> _apply(List<TransactionItem> items) {
    var result = items;
    if (_categoryFilter != 'Semua') {
      result = result.where((t) => appData.categoryById(t.categoryId).name == _categoryFilter).toList();
    }
    if (_scope == 'Bisnis') {
      result = result.where((t) => !t.isPersonal).toList();
    } else if (_scope == 'Pribadi') {
      result = result.where((t) => t.isPersonal).toList();
    }
    if (_period != _Period.all) {
      result = result.where((t) => _inPeriod(t.date)).toList();
    }
    final q = _query.trim().toLowerCase();
    if (q.isNotEmpty) {
      result = result.where((t) {
        final categoryName = appData.categoryById(t.categoryId).name.toLowerCase();
        return t.title.toLowerCase().contains(q) || t.note.toLowerCase().contains(q) || categoryName.contains(q);
      }).toList();
    }
    return result;
  }

  void _resetFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _categoryFilter = 'Semua';
      _scope = 'Semua';
      _period = _Period.all;
    });
  }

  void _openFilters() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheet) {
          void update(VoidCallback change) {
            setState(change);
            setSheet(() {});
          }

          final text = Theme.of(context).textTheme;
          final categories = ['Semua', ...appData.categories.map((c) => c.name)];
          final matches = _apply(appData.transactions).length;

          return SafeArea(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.85),
              child: ListView(
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                children: [
                  Text('Periode', style: text.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in _periodLabels.entries)
                        ChoiceChip(
                          label: Text(entry.value),
                          selected: _period == entry.key,
                          onSelected: (_) => update(() => _period = entry.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Jenis dana', style: text.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final entry in _scopeLabels.entries)
                        ChoiceChip(
                          label: Text(entry.value),
                          selected: _scope == entry.key,
                          onSelected: (_) => update(() => _scope = entry.key),
                        ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Text('Kategori', style: text.titleSmall),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final name in categories)
                        ChoiceChip(
                          label: Text(name),
                          selected: _categoryFilter == name,
                          onSelected: (_) => update(() => _categoryFilter = name),
                        ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      TextButton(
                        onPressed: () {
                          _resetFilters();
                          setSheet(() {});
                        },
                        child: const Text('Atur ulang'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          child: Text('Tampilkan $matches transaksi'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _activeFilterChips() {
    final chips = <Widget>[
      if (_period != _Period.all)
        _removableChip(_periodLabels[_period]!, () => setState(() => _period = _Period.all)),
      if (_scope != 'Semua') _removableChip(_scopeLabels[_scope]!, () => setState(() => _scope = 'Semua')),
      if (_categoryFilter != 'Semua')
        _removableChip(_categoryFilter, () => setState(() => _categoryFilter = 'Semua')),
    ];
    if (chips.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [for (final c in chips) Padding(padding: const EdgeInsets.only(right: 8), child: c)],
      ),
    );
  }

  Widget _removableChip(String label, VoidCallback onRemove) => InputChip(
        label: Text(label),
        onDeleted: onRemove,
        deleteButtonTooltipMessage: 'Hapus filter',
      );

  Widget _summary(BuildContext context, List<TransactionItem> filtered) {
    final pal = context.pal;
    var income = 0;
    var expense = 0;
    for (final t in filtered) {
      if (appData.categoryById(t.categoryId).isIncome) {
        income += t.amount;
      } else {
        expense += t.amount;
      }
    }

    return Row(
      children: [
        Expanded(
          child: Text.rich(
            TextSpan(
              style: Theme.of(context).textTheme.bodySmall,
              children: [
                TextSpan(text: '${filtered.length} transaksi'),
                TextSpan(
                  text: '   Masuk ${formatRupiahCompact(income)}',
                  style: TextStyle(color: pal.income, fontWeight: FontWeight.w600),
                ),
                TextSpan(
                  text: '   Keluar ${formatRupiahCompact(expense)}',
                  style: TextStyle(color: pal.expense, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (_activeFilterCount > 0 || _query.isNotEmpty)
          TextButton(
            onPressed: _resetFilters,
            style: TextButton.styleFrom(visualDensity: VisualDensity.compact),
            child: const Text('Atur ulang'),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transaksi')),
      body: ListenableBuilder(
        listenable: appData,
        builder: (context, _) {
          if (_categoryFilter != 'Semua' && !appData.categories.any((c) => c.name == _categoryFilter)) {
            _categoryFilter = 'Semua';
          }
          final filtered = _apply(appData.transactions);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _searchController,
                            onChanged: (v) => setState(() => _query = v),
                            decoration: InputDecoration(
                              hintText: 'Cari judul, catatan, atau kategori',
                              prefixIcon: const Icon(Icons.search, size: 20),
                              suffixIcon: _query.isEmpty
                                  ? null
                                  : IconButton(
                                      icon: const Icon(Icons.close, size: 18),
                                      tooltip: 'Bersihkan pencarian',
                                      onPressed: () {
                                        _searchController.clear();
                                        setState(() => _query = '');
                                      },
                                    ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: _openFilters,
                          style: OutlinedButton.styleFrom(minimumSize: const Size(0, 50)),
                          icon: Badge(
                            isLabelVisible: _activeFilterCount > 0,
                            label: Text('$_activeFilterCount'),
                            child: const Icon(Icons.tune, size: 20),
                          ),
                          label: const Text('Filter'),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: _activeFilterChips(),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
                    child: _summary(context, filtered),
                  ),
                  Expanded(
                    child: filtered.isEmpty
                        ? EmptyState(
                            icon: Icons.search_off,
                            title: 'Tidak ada transaksi',
                            message: 'Ubah kata kunci atau filter untuk melihat hasil lain.',
                            actionLabel: _activeFilterCount > 0 || _query.isNotEmpty ? 'Atur ulang filter' : null,
                            onAction: _resetFilters,
                          )
                        : ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                            itemCount: filtered.length,
                            itemBuilder: (context, i) => TransactionTile(
                              item: filtered[i],
                              showDivider: i < filtered.length - 1,
                              onTap: () => pushScreen(
                                context,
                                TransactionDetailScreen(transactionId: filtered[i].id),
                              ),
                            ),
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
