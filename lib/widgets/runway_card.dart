import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'info_sheet.dart';

class RunwayCard extends StatelessWidget {
  final int runwayDays;
  final int thresholdDays;
  final double progress;
  final String statusLabel;
  final VoidCallback? onEditThreshold;

  const RunwayCard({
    super.key,
    required this.runwayDays,
    required this.thresholdDays,
    required this.progress,
    required this.statusLabel,
    this.onEditThreshold,
  });

  bool get _isHealthy => statusLabel == 'Sehat' || statusLabel == 'Aman';

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [pal.heroStart, pal.heroEnd],
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: pal.isDark
            ? const []
            : [
                BoxShadow(
                  color: pal.heroEnd.withValues(alpha: 0.28),
                  blurRadius: 24,
                  offset: const Offset(0, 12),
                ),
              ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(26),
        child: Stack(
          children: [
            Positioned(
              right: -40,
              top: -50,
              child: _Orb(size: 170, alpha: 0.07),
            ),
            Positioned(
              right: 30,
              bottom: -60,
              child: _Orb(size: 120, alpha: 0.05),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: _content(context, text),
            ),
          ],
        ),
      ),
    );
  }

  Widget _content(BuildContext context, TextTheme text) {
    return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Kas cukup untuk', style: text.bodySmall?.copyWith(color: Colors.white70, fontSize: 13)),
              IconButton(
                tooltip: 'Apa artinya?',
                visualDensity: VisualDensity.compact,
                onPressed: () => showInfoSheet(
                  context,
                  icon: Icons.water_drop_outlined,
                  title: 'Kas cukup untuk berapa hari?',
                  body: 'Perkiraan berapa hari saldo kasmu masih cukup menutup pengeluaran harian '
                      'kalau tidak ada pemasukan baru. Dihitung dari saldo kas dibagi rata-rata '
                      'pengeluaran harian.',
                ),
                icon: const Icon(Icons.help_outline, size: 18, color: Colors.white70),
              ),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _StatusPill(label: statusLabel, healthy: _isHealthy),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: '$runwayDays ', style: text.displaySmall?.copyWith(color: Colors.white, fontSize: 40)),
                  const TextSpan(text: 'hari', style: TextStyle(color: Colors.white70, fontSize: 16)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 10,
                backgroundColor: Colors.white.withValues(alpha: 0.2),
                valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Batas aman $thresholdDays hari',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ),
              if (onEditThreshold != null)
                TextButton(
                  onPressed: onEditThreshold,
                  style: TextButton.styleFrom(foregroundColor: Colors.white, visualDensity: VisualDensity.compact),
                  child: const Text('Ubah'),
                ),
            ],
          ),
        ],
      );
  }
}

class _Orb extends StatelessWidget {
  final double size;
  final double alpha;

  const _Orb({required this.size, required this.alpha});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white.withValues(alpha: alpha),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final String label;
  final bool healthy;

  const _StatusPill({required this.label, required this.healthy});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: healthy ? Colors.lightGreenAccent : Colors.orangeAccent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(label, style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
