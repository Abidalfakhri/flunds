import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class OwnerWithdrawScreen extends StatefulWidget {
  const OwnerWithdrawScreen({super.key});

  @override
  State<OwnerWithdrawScreen> createState() => _OwnerWithdrawScreenState();
}

class _OwnerWithdrawScreenState extends State<OwnerWithdrawScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  final _noteController = TextEditingController();
  bool _overLimit = false;

  @override
  void dispose() {
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  int get _amount => int.tryParse(_amountController.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;

  void _checkLimit(String _) {
    setState(() => _overLimit = _amount > appData.ownerCutSafeAmount);
  }

  void _confirm() {
    if (!_formKey.currentState!.validate()) return;
    final amount = _amount;
    final note = _noteController.text.trim();

    appData.addTransaction(
      title: note.isEmpty ? 'Gaji pemilik' : 'Gaji pemilik: $note',
      amount: amount,
      categoryId: 'cat-owner-cut',
      date: DateTime.now(),
      isPersonal: true,
    );

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Pengambilan ${formatRupiah(amount)} dicatat')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Ambil gaji pemilik')),
      body: ListenableBuilder(
        listenable: appData,
        builder: (context, _) {
          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(color: pal.infoSoft, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Batas aman saat ini', style: text.bodySmall?.copyWith(color: pal.info)),
                          const SizedBox(height: 4),
                          Text(formatRupiah(appData.ownerCutSafeAmount), style: text.headlineSmall),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      inputFormatters: [AmountInputFormatter()],
                      onChanged: _checkLimit,
                      decoration: const InputDecoration(labelText: 'Jumlah diambil', prefixText: 'Rp '),
                      validator: (v) {
                        final n = int.tryParse((v ?? '').replaceAll(RegExp(r'[^0-9]'), ''));
                        if (n == null || n <= 0) return 'Masukkan nominal yang valid';
                        if (n > appData.currentBalance) return 'Melebihi saldo kas yang ada';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _noteController,
                      decoration: const InputDecoration(labelText: 'Keperluan (opsional)'),
                    ),
                    if (_overLimit) ...[
                      const SizedBox(height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(color: pal.expenseSoft, borderRadius: BorderRadius.circular(12)),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, size: 18, color: pal.expense),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Jumlah ini melebihi batas aman. Kas bisa turun di bawah batas ${appData.runwayThresholdDays} hari.',
                                style: TextStyle(color: pal.expense, fontSize: 12.5),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _confirm,
                      style: _overLimit
                          ? ElevatedButton.styleFrom(backgroundColor: pal.expense, foregroundColor: pal.bg)
                          : null,
                      child: Text(_overLimit ? 'Tetap catat pengambilan' : 'Catat pengambilan'),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
