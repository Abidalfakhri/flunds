import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/responsive.dart';
import '../widgets/empty_state.dart';
import '../widgets/scenario_card.dart';

class SimulationScreen extends StatelessWidget {
  const SimulationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Simulasi pengeluaran')),
      body: const SimulationTabView(),
    );
  }
}

class SimulationTabView extends StatefulWidget {
  const SimulationTabView({super.key});

  @override
  State<SimulationTabView> createState() => _SimulationTabViewState();
}

class _Scenario {
  final String label;
  final int runwayBefore;
  final int runwayAfter;

  const _Scenario(this.label, this.runwayBefore, this.runwayAfter);
}

class _SimulationTabViewState extends State<SimulationTabView> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  DateTime _date = DateTime.now();
  final List<_Scenario> _scenarios = [];

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 10),
    );
    if (picked != null) setState(() => _date = picked);
  }

  void _run() {
    if (!_formKey.currentState!.validate()) return;

    final amount = int.parse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), ''));
    final runwayNow = appData.runwayDays;
    final newBalance = appData.currentBalance - amount;
    final burn = appData.averageDailyBurn;
    final runwayAfter = burn <= 0 ? 0 : (newBalance / burn).clamp(0, 999).round();
    final name = _titleController.text.trim();
    final label = name.isEmpty
        ? 'Pengeluaran ${formatRupiahCompact(amount)} pada ${formatDateFull(_date)}'
        : '$name, ${formatRupiahCompact(amount)}';

    setState(() {
      _scenarios.insert(0, _Scenario(label, runwayNow, runwayAfter));
      _titleController.clear();
      _amountController.clear();
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Saldo setelah pengeluaran: ${formatRupiahCompact(newBalance)}')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: appData,
      builder: (context, _) {
        final sidePadding = context.isExpanded ? 32.0 : 18.0;

        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(sidePadding, 16, sidePadding, 40),
          child: ContentBounds(
            maxWidth: context.isExpanded ? 980 : 720,
            child: context.isExpanded
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(child: _buildForm(context)),
                      const SizedBox(width: 20),
                      Expanded(child: _buildResults(context)),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildForm(context),
                      const SizedBox(height: 24),
                      _buildResults(context),
                    ],
                  ),
          ),
        );
      },
    );
  }

  Widget _buildForm(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cek dampak pengeluaran besar ke kas sebelum uangnya keluar, misalnya beli alat atau sewa tempat.',
            style: text.bodySmall,
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: pal.primarySoft, borderRadius: BorderRadius.circular(14)),
            child: Text(
              'Kas cukup untuk ${appData.runwayDays} hari. Saldo ${formatRupiahCompact(appData.currentBalance)}.',
              style: text.titleSmall?.copyWith(color: pal.primary),
            ),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _titleController,
            decoration: const InputDecoration(labelText: 'Nama rencana (opsional)'),
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _amountController,
            keyboardType: TextInputType.number,
            inputFormatters: [AmountInputFormatter()],
            decoration: const InputDecoration(labelText: 'Nominal pengeluaran', prefixText: 'Rp '),
            validator: (v) {
              final n = int.tryParse((v ?? '').replaceAll(RegExp(r'[^0-9]'), ''));
              return (n == null || n <= 0) ? 'Masukkan nominal yang valid' : null;
            },
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_today_outlined, size: 16),
            label: Text('Rencana tanggal ${formatDateFull(_date)}'),
          ),
          const SizedBox(height: 12),
          ElevatedButton(onPressed: _run, child: const Text('Hitung dampak')),
        ],
      ),
    );
  }

  Widget _buildResults(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Hasil simulasi', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        if (_scenarios.isEmpty)
          const EmptyState(
            icon: Icons.insights_outlined,
            title: 'Belum ada simulasi',
            message: 'Isi nominal pengeluaran, lalu tekan Hitung dampak.',
          )
        else
          for (final s in _scenarios)
            ScenarioCard(label: s.label, runwayBefore: s.runwayBefore, runwayAfter: s.runwayAfter),
      ],
    );
  }
}
