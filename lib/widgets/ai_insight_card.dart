import 'package:flutter/material.dart';

import '../ai/ai_context.dart';
import '../ai/ai_service.dart';
import '../ai/local_advisor.dart';
import '../data/app_data.dart';
import '../data/app_settings.dart';
import '../theme/app_theme.dart';
import 'ai_diagnostics_sheet.dart';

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
  bool _noteDiagnosable = false;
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

    if (!appSettings.aiEnabled) {
      setState(() {
        _result = LocalAdvisor.insight(appData);
        _note = 'AI online dimatikan di Pengaturan aplikasi.';
        _noteDiagnosable = false;
      });
      return;
    }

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
      _useOffline(myRun, e.message, diagnosable: e.diagnosable);
    } catch (_) {
      _useOffline(myRun, 'Terjadi kendala saat menghubungi AI. Coba lagi sebentar.');
    } finally {
      if (mounted && myRun == _runId) setState(() => _loading = false);
    }
  }

  void _useOffline(int myRun, String reason, {bool diagnosable = false}) {
    if (!mounted || myRun != _runId) return;
    setState(() {
      _result = LocalAdvisor.insight(appData);
      _note = reason;
      _noteDiagnosable = diagnosable;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final offline = _note != null;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [pal.primarySoft, pal.surface],
        ),
        border: Border.all(color: pal.primary.withValues(alpha: 0.18)),
        boxShadow: pal.softShadow,
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  gradient: LinearGradient(colors: [pal.heroStart, pal.heroEnd]),
                ),
                child: const Icon(Icons.auto_awesome, size: 17, color: Colors.white),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Analisis kas dari AI', style: text.titleMedium),
                    if (_result != null && !_loading)
                      Text(
                        offline ? 'Dihitung dari datamu (offline)' : 'Dibuat oleh Gemini',
                        style: text.bodySmall?.copyWith(fontSize: 11),
                      ),
                  ],
                ),
              ),
              if (_result != null && !_loading)
                IconButton(
                  tooltip: offline ? 'Coba AI lagi' : 'Perbarui analisis',
                  visualDensity: VisualDensity.compact,
                  onPressed: _generate,
                  icon: const Icon(Icons.refresh, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 12),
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
            Text(_result!, style: text.bodyMedium?.copyWith(height: 1.55))
          else
            Text('Ringkasan kondisi kas bulan ini beserta tiga saran.', style: text.bodySmall),
          if (_note != null && !_loading) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: pal.warningSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _note!,
                    style: text.bodySmall?.copyWith(color: pal.isDark ? pal.warning : pal.text),
                  ),
                  if (_noteDiagnosable)
                    TextButton.icon(
                      onPressed: () => showAiDiagnostics(context),
                      style: TextButton.styleFrom(
                        visualDensity: VisualDensity.compact,
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 32),
                      ),
                      icon: const Icon(Icons.monitor_heart_outlined, size: 16),
                      label: const Text('Diagnosa masalahnya'),
                    ),
                ],
              ),
            ),
          ],
          if (_result == null && !_loading) ...[
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: _generate,
              style: ElevatedButton.styleFrom(minimumSize: const Size(0, 46)),
              icon: const Icon(Icons.auto_awesome, size: 16),
              label: const Text('Buat analisis'),
            ),
          ],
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
