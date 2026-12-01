import 'package:flutter/material.dart';
import '../data/app_data.dart';
import '../data/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

class BusinessSettingsScreen extends StatefulWidget {
  const BusinessSettingsScreen({super.key});

  @override
  State<BusinessSettingsScreen> createState() => _BusinessSettingsScreenState();
}

class _BusinessSettingsScreenState extends State<BusinessSettingsScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _business;
  late final TextEditingController _businessType;
  late final TextEditingController _threshold;
  late final TextEditingController _startingBalance;

  late double _percentage;
  late bool _taxEstimateEnabled;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: appData.ownerName);
    _business = TextEditingController(text: appData.businessName);
    _businessType = TextEditingController(text: appData.businessType);
    _threshold = TextEditingController(text: appData.runwayThresholdDays.toString());
    _startingBalance = TextEditingController(text: groupThousands(appData.startingBalance));
    _percentage = appData.ownerCutPercentage;
    _taxEstimateEnabled = appData.taxEstimateEnabled;
  }

  @override
  void dispose() {
    _name.dispose();
    _business.dispose();
    _businessType.dispose();
    _threshold.dispose();
    _startingBalance.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_isSaving || !_formKey.currentState!.validate()) return;

    final startingBalance =
        int.tryParse(_startingBalance.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final name = _name.text.trim();
    final businessName = _business.text.trim();
    final businessType = _businessType.text.trim();
    final thresholdDays = int.parse(_threshold.text);

    setState(() => _isSaving = true);

    try {
      await auth.updateProfile(
        name: name,
        businessName: businessName,
        businessType: businessType,
        startingBalance: startingBalance,
        runwayThresholdDays: thresholdDays,
        ownerCutPercentage: _percentage,
        taxEstimateEnabled: _taxEstimateEnabled,
      );

      appData.updateProfile(
        ownerName: name,
        businessName: businessName,
        businessType: businessType,
        runwayThresholdDays: thresholdDays,
        ownerCutPercentage: _percentage,
        startingBalance: startingBalance,
        taxEstimateEnabled: _taxEstimateEnabled,
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pengaturan disimpan')),
      );
      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Pengaturan belum tersimpan: $e')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  String? _required(String? v, String message) =>
      (v == null || v.trim().isEmpty) ? message : null;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pal = context.pal;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan usaha')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
              children: [
                Text('Data usaha', style: text.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama pemilik'),
                  validator: (v) => _required(v, 'Nama wajib diisi'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _business,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Nama usaha'),
                  validator: (v) => _required(v, 'Nama usaha wajib diisi'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _businessType,
                  decoration: const InputDecoration(labelText: 'Jenis usaha'),
                  validator: (v) => _required(v, 'Jenis usaha wajib diisi'),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _startingBalance,
                  keyboardType: TextInputType.number,
                  inputFormatters: [AmountInputFormatter()],
                  decoration: const InputDecoration(labelText: 'Modal awal atau saldo kas', prefixText: 'Rp '),
                  validator: (v) {
                    final n = int.tryParse((v ?? '').replaceAll(RegExp(r'[^0-9]'), ''));
                    return (n == null || n < 0) ? 'Masukkan jumlah yang valid' : null;
                  },
                ),
                const SizedBox(height: 28),
                Text('Aturan kas', style: text.titleMedium),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _threshold,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Batas aman kas (hari)',
                    helperText: 'Kas di bawah batas ini dianggap perlu perhatian',
                  ),
                  validator: (v) {
                    final n = int.tryParse(v ?? '');
                    return (n == null || n <= 0) ? 'Masukkan jumlah hari yang valid' : null;
                  },
                ),
                const SizedBox(height: 20),
                Text('Porsi gaji pemilik: ${(_percentage * 100).round()}%', style: text.titleSmall),
                Text('Dari kelebihan kas di atas cadangan operasional', style: text.bodySmall),
                Slider(
                  value: _percentage,
                  min: 0.05,
                  max: 0.4,
                  divisions: 7,
                  label: '${(_percentage * 100).round()}%',
                  onChanged: (v) => setState(() => _percentage = v),
                ),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: pal.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: pal.line),
                  ),
                  child: SwitchListTile(
                    value: _taxEstimateEnabled,
                    onChanged: (v) => setState(() => _taxEstimateEnabled = v),
                    title: const Text('Estimasi pajak UMKM'),
                    subtitle: const Text('Tampilkan perkiraan PPh Final 0,5% di halaman Analisis'),
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: _isSaving ? null : _save,
                  child: _isSaving
                      ? SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: pal.onPrimary),
                        )
                      : const Text('Simpan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
