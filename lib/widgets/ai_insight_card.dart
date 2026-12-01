import 'package:flutter/material.dart';

import '../ai/ai_context.dart';
import '../ai/ai_service.dart';
import '../ai/local_advisor.dart';
import '../data/app_data.dart';
import '../screens/ai_assistant_screen.dart';
import '../theme/app_theme.dart';
import '../utils/navigation.dart';
import 'flunds_card.dart';

class AiInsightCard extends StatefulWidget {
  const AiInsightCard({super.key});

  @override
  State<AiInsightCard> createState() => _AiInsightCardState();
}

class _AiInsightCardState extends State<AiInsightCard> {
  // Hasil disimpan sebentar agar pindah tab tidak memanggil AI lagi.
  static String? _cachedText;
  static String? _cachedSig;
  static DateTime? _cachedAt;
  static const _cacheTtl = Duration(minutes: 30);

  String? _result;
  String? _note;
  bool _loading = false;
  int _runId = 0;

  String get _signature =>
      '${appData.currentBalance}|${appData.monthIncome}|${appData.monthExpense}'
      '|${appData.transactions.length}';

  @override
  void initState() {
    super.initState();
    final at = _cachedAt;
    if (_cachedText != null &&
        _cachedSig == _signature &&
        at != null &&
        DateTime.now().difference(at) < _cacheTtl) {
      _result = _cachedText;
    }
  }

  @override
  void dispose() {
    _runId++;
    super.dispose();
  }

  Future<void> _generate() async {
    if (_loading) return;
    final myRun = ++_runId;

    setState(() {
      _loading = true;
      _note = null;
      _result = null;
    });

    try {
      final stream = AiService.instance.askStream(
        systemInstruction: '$kAssistantSystemPrompt\n\n${buildFinancialContext(appData)}',
        prompt: 'Buat analisis singkat kondisi kas usaha ini bulan ini. Format: '
            '1 kalimat kesimpulan, lalu tepat 3 saran konkret bernomor 1. 2. 3. '
            'Maksimal 90 kata. Jangan pakai tanda kutip dua atau tanda strip.',
      );

      var last = '';
      await for (final partial in stream) {
        if (!mounted || myRun != _runId) return;
        last = AiService.tidy(partial);
        setState(() => _result = last);
      }
      _cachedText = last;
      _cachedSig = _signature;
      _cachedAt = DateTime.now();
    } on AiException catch (e) {
      _useOffline(myRun, e.message);
    } catch (_) {
      _useOffline(myRun, 'Terjadi kendala saat menghubungi AI. Coba lagi sebentar.');
    } finally {
      if (mounted && myRun == _runId) setState(() => _loading = false);
    }
  }

  void _useOffline(int myRun, String reason) {
    if (!mounted || myRun != _runId) return;
    setState(() {
      _result = LocalAdvisor.insight(appData);
      _note = reason;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return FlundsCard(
      color: pal.primarySoft,
      borderColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.auto_awesome, size: 18, color: pal.primary),
              const SizedBox(width: 8),
              Expanded(child: Text('Analisis kas dari AI', style: text.titleMedium)),
              if (_result != null && !_loading)
                IconButton(
                  tooltip: _note != null ? 'Coba AI lagi' : 'Perbarui analisis',
                  visualDensity: VisualDensity.compact,
                  onPressed: _generate,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (_loading && _result == null)
            Row(
              children: [
                const SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 10),
                _StatusText('Menganalisis kas', style: text.bodyMedium),
              ],
            )
          else if (_result != null)
            Text(_result!, style: text.bodyMedium?.copyWith(height: 1.5))
          else
            Text('Ringkasan kondisi kas bulan ini beserta tiga saran.', style: text.bodySmall),
          if (_note != null && !_loading) ...[
            const SizedBox(height: 8),
            Text('${LocalAdvisor.offlineLabel}: $_note', style: text.bodySmall),
          ],
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (_result == null && !_loading)
                ElevatedButton.icon(
                  onPressed: _generate,
                  style: ElevatedButton.styleFrom(minimumSize: const Size(0, 44)),
                  icon: const Icon(Icons.auto_awesome, size: 16),
                  label: const Text('Buat analisis'),
                ),
              OutlinedButton.icon(
                onPressed: () => pushScreen(context, const AiAssistantScreen()),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size(0, 44),
                  backgroundColor: pal.surface,
                ),
                icon: const Icon(Icons.chat_bubble_outline, size: 16),
                label: const Text('Tanya AI'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Teks yang mengikuti status AiService, mis. model yang sedang dicoba.
class _StatusText extends StatelessWidget {
  final String fallback;
  final TextStyle? style;

  const _StatusText(this.fallback, {this.style});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String?>(
      valueListenable: AiService.instance.status,
      builder: (_, value, _) => Text(value ?? fallback, style: style),
    );
  }
}
