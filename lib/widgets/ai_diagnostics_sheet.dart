import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ai/ai_diagnostics.dart';
import '../theme/app_theme.dart';

/// Memeriksa koneksi AI langkah demi langkah dan menampilkan penyebab
/// kegagalan beserta cara memperbaikinya.
Future<void> showAiDiagnostics(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    isScrollControlled: true,
    builder: (_) => const _DiagnosticsSheet(),
  );
}

class _DiagnosticsSheet extends StatefulWidget {
  const _DiagnosticsSheet();

  @override
  State<_DiagnosticsSheet> createState() => _DiagnosticsSheetState();
}

class _DiagnosticsSheetState extends State<_DiagnosticsSheet> {
  List<DiagStep>? _steps;
  bool _running = false;

  @override
  void initState() {
    super.initState();
    _run();
  }

  Future<void> _run() async {
    setState(() {
      _running = true;
      _steps = null;
    });
    final result = await runAiDiagnostics();
    if (!mounted) return;
    setState(() {
      _steps = result;
      _running = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final steps = _steps;
    final allOk = steps != null && steps.every((s) => s.ok);

    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Diagnosa AI', style: text.titleLarge),
              const SizedBox(height: 4),
              Text(
                'Memeriksa tiap tahap sambungan ke AI supaya penyebabnya jelas.',
                style: text.bodySmall,
              ),
              const SizedBox(height: 16),
              if (_running)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (steps != null) ...[
                if (allOk)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pal.incomeSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.check_circle, color: pal.income),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            'Semua tahap berhasil. AI siap dipakai.',
                            style: text.titleSmall?.copyWith(color: pal.income),
                          ),
                        ),
                      ],
                    ),
                  ),
                for (final s in steps) _StepTile(step: s),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: diagnosticsReport(steps)),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Laporan disalin')),
                          );
                        },
                        icon: const Icon(Icons.copy, size: 18),
                        label: const Text('Salin'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _run,
                        icon: const Icon(Icons.refresh, size: 18),
                        label: const Text('Periksa lagi'),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _StepTile extends StatelessWidget {
  final DiagStep step;

  const _StepTile({required this.step});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final color = step.ok ? pal.income : pal.expense;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: step.ok ? pal.line : color.withValues(alpha: 0.5)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(step.ok ? Icons.check_circle : Icons.error, color: color, size: 20),
              const SizedBox(width: 8),
              Expanded(child: Text(step.title, style: text.titleSmall)),
            ],
          ),
          const SizedBox(height: 6),
          SelectableText(step.detail, style: text.bodySmall),
          if (step.fix != null) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: pal.warningSoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: SelectableText(
                'Cara memperbaiki: ${step.fix}',
                style: text.bodySmall?.copyWith(color: pal.isDark ? pal.warning : pal.text),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
