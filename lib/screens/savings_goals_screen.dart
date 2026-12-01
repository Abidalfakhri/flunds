import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../utils/formatters.dart';
import '../utils/navigation.dart';
import '../utils/responsive.dart';
import '../widgets/empty_state.dart';
import '../widgets/goal_card.dart';
import 'goal_form_screen.dart';

class SavingsGoalsScreen extends StatelessWidget {
  const SavingsGoalsScreen({super.key});

  Future<void> _contribute(BuildContext context, String goalId, String goalName) async {
    final controller = TextEditingController();
    final amount = await showDialog<int>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Tambah tabungan: $goalName'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          inputFormatters: [AmountInputFormatter()],
          decoration: const InputDecoration(labelText: 'Nominal', prefixText: 'Rp '),
          autofocus: true,
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Batal')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(minimumSize: const Size(0, 42)),
            onPressed: () {
              final n = int.tryParse(controller.text.replaceAll(RegExp(r'[^0-9]'), ''));
              Navigator.pop(dialogContext, n);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (amount == null || amount <= 0) return;
    final applied = appData.contributeToGoal(goalId, amount);
    if (!context.mounted) return;

    final message = applied == amount
        ? 'Tabungan bertambah ${formatRupiah(applied)}'
        : applied > 0
            ? 'Hanya ${formatRupiah(applied)} yang masuk karena target hampir penuh.'
            : 'Target sudah penuh.';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Target menabung')),
      body: ListenableBuilder(
        listenable: appData,
        builder: (context, _) {
          final goals = appData.goals;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 820),
              child: goals.isEmpty
                  ? EmptyState(
                      icon: Icons.flag_outlined,
                      title: 'Belum ada target',
                      message: 'Buat target untuk kebutuhan usaha, misalnya alat baru atau dana darurat.',
                      actionLabel: 'Buat target',
                      onAction: () => pushScreen(context, const GoalFormScreen()),
                    )
                  : GridView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: context.gridColumns,
                        mainAxisSpacing: 14,
                        crossAxisSpacing: 14,
                        childAspectRatio: 0.85,
                      ),
                      itemCount: goals.length,
                      itemBuilder: (context, i) {
                        final goal = goals[i];
                        return GoalCard(
                          goal: goal,
                          onTap: () => pushScreen(context, GoalFormScreen(existing: goal)),
                          onContribute: () => _contribute(context, goal.id, goal.name),
                        );
                      },
                    ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'fab-goals',
        onPressed: () => pushScreen(context, const GoalFormScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Target baru'),
      ),
    );
  }
}
