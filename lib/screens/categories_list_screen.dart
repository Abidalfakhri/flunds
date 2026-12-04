import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../models/category.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/navigation.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/flunds_card.dart';
import 'category_form_screen.dart';

class CategoriesListScreen extends StatelessWidget {
  const CategoriesListScreen({super.key});

  Future<void> _confirmDelete(BuildContext context, Category category) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus kategori?',
      message: 'Kategori ${category.name} akan dihapus dari daftar.',
    );
    if (!confirmed) return;

    final result = appData.deleteCategory(category.id);
    if (!context.mounted) return;

    final kind = category.isIncome ? 'pemasukan' : 'pengeluaran';
    final messages = {
      DeleteCategoryResult.success: 'Kategori ${category.name} dihapus.',
      DeleteCategoryResult.inUse: 'Belum bisa dihapus karena masih dipakai transaksi. Pindahkan transaksinya ke kategori lain dulu.',
      DeleteCategoryResult.isLastOfType: 'Belum bisa dihapus karena ini satu-satunya kategori $kind.',
    };
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(messages[result]!)));
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Kategori dan anggaran')),
      body: ListenableBuilder(
        listenable: appData,
        builder: (context, _) {
          final income = appData.categoriesByType(CategoryType.income);
          final expense = appData.categoriesByType(CategoryType.expense);

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                children: [
                  FlundsCard(
                    color: pal.primarySoft,
                    borderColor: Colors.transparent,
                    radius: 14,
                    padding: const EdgeInsets.all(14),
                    child: Text(
                      'Isi anggaran bulanan di kategori pengeluaran. Flunds akan memberi peringatan saat pengeluaran mendekati batas.',
                      style: text.bodySmall?.copyWith(color: pal.primary),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Pemasukan', style: text.titleMedium),
                  const SizedBox(height: 8),
                  for (final c in income) _CategoryTile(category: c, onDelete: () => _confirmDelete(context, c)),
                  const SizedBox(height: 20),
                  Text('Pengeluaran', style: text.titleMedium),
                  const SizedBox(height: 8),
                  for (final c in expense) _CategoryTile(category: c, onDelete: () => _confirmDelete(context, c)),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-categories',
        onPressed: () => pushScreen(context, const CategoryFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Kategori baru'),
      ),
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final Category category;
  final VoidCallback onDelete;

  const _CategoryTile({required this.category, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final tone = pal.tone(category.color);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: FlundsCard(
        radius: 14,
        padding: const EdgeInsets.fromLTRB(12, 6, 4, 6),
        onTap: () => pushScreen(context, CategoryFormScreen(existing: category)),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: tone.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(category.icon, color: tone, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(category.name, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  if (category.hasBudget)
                    Text('Anggaran ${formatRupiahCompact(category.monthlyBudget!)} per bulan', style: text.bodySmall),
                ],
              ),
            ),
            IconButton(
              tooltip: 'Hapus kategori',
              icon: Icon(Icons.delete_outline, size: 20, color: pal.expense),
              onPressed: onDelete,
            ),
          ],
        ),
      ),
    );
  }
}
