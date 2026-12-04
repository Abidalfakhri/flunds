import 'dart:async';

import 'package:firebase_ai/firebase_ai.dart';
import 'package:firebase_core/firebase_core.dart';

import 'ai_service.dart';
import 'app_check_setup.dart';

/// Satu langkah pemeriksaan.
class DiagStep {
  final String title;
  final bool ok;
  final String detail;

  /// Saran perbaikan jika langkah ini gagal.
  final String? fix;

  const DiagStep(this.title, this.ok, this.detail, {this.fix});
}

/// Menjalankan pemeriksaan berurutan supaya jelas bagian mana yang gagal:
/// Firebase, App Check, lalu panggilan Gemini sungguhan.
Future<List<DiagStep>> runAiDiagnostics() async {
  final steps = <DiagStep>[];

  // 1. Firebase
  try {
    final app = Firebase.app();
    steps.add(DiagStep('Firebase', true, 'Project ${app.options.projectId}'));
  } catch (e) {
    steps.add(DiagStep('Firebase', false, '$e',
        fix: 'Pastikan firebase_options.dart sesuai project.'));
    return steps;
  }

  // 2. App Check
  if (AppCheckInfo.activateError != null) {
    steps.add(DiagStep(
      'App Check aktif',
      false,
      AppCheckInfo.activateError!,
    ));
  }

  final (tokenOk, tokenDetail) = await checkAppCheckToken();
  steps.add(DiagStep(
    'App Check (${AppCheckInfo.modeLabel})',
    tokenOk,
    tokenOk ? tokenDetail : _short(tokenDetail),
    fix: tokenOk
        ? null
        : (AppCheckInfo.usesDebugProvider
            ? 'Buka Firebase Console > App Check > Apps > aplikasi Android > '
                'menu titik tiga > Manage debug tokens > Add debug token, '
                'lalu tempel token: ${AppCheckInfo.debugToken}'
            : 'Mode Play Integrity hanya jalan jika dipasang dari Google '
                'Play. Untuk APK manual, build dengan mode debug (bawaan).'),
  ));

  // 3. Panggilan Gemini
  final model = AiService.primaryModelName;
  try {
    final response = await FirebaseAI.googleAI()
        .generativeModel(
          model: model,
          generationConfig: GenerationConfig(maxOutputTokens: 16),
        )
        .generateContent([Content.text('Balas dengan satu kata: ok')])
        .timeout(const Duration(seconds: 25));
    final text = (response.text ?? '').trim();
    steps.add(DiagStep(
      'Panggilan Gemini ($model)',
      true,
      text.isEmpty ? 'Terhubung.' : 'Terhubung, balasan: $text',
    ));
  } on TimeoutException {
    steps.add(const DiagStep(
      'Panggilan Gemini',
      false,
      'Tidak ada balasan dalam 25 detik.',
      fix: 'Periksa koneksi internet perangkat.',
    ));
  } catch (e) {
    final raw = AiService.describeError(e);
    steps.add(DiagStep(
      'Panggilan Gemini ($model)',
      false,
      _short(raw),
      fix: _fixFor(raw.toLowerCase()),
    ));
  }

  return steps;
}

String _short(String s) {
  final oneLine = s.replaceAll(RegExp(r'\s+'), ' ').trim();
  return oneLine.length <= 280 ? oneLine : '${oneLine.substring(0, 280)}...';
}

String? _fixFor(String m) {
  if (m.contains('app check') ||
      m.contains('app_check') ||
      m.contains('appcheck') ||
      m.contains('attestation')) {
    return 'App Check ditolak. Daftarkan debug token di Firebase Console > '
        'App Check > Manage debug tokens: ${AppCheckInfo.debugToken}';
  }
  if (m.contains('blocked') && m.contains('android')) {
    return 'API key dibatasi untuk aplikasi Android tertentu. Di Google Cloud '
        'Console > APIs & Services > Credentials, buka API key Android lalu '
        'ubah ke No restrictions (atau tambahkan package dan SHA-1 APK ini).';
  }
  if (m.contains('403') ||
      m.contains('permission') ||
      m.contains('not enabled') ||
      m.contains('has not been used')) {
    return 'Akses ditolak. Pastikan Firebase AI Logic (Gemini Developer API) '
        'sudah diaktifkan di Firebase Console > AI Logic, dan API key tidak '
        'dibatasi.';
  }
  if (m.contains('404') || m.contains('not found')) {
    return 'Model tidak ditemukan. Ganti nama model di ai_service.dart atau '
        'build dengan --dart-define=AI_MODEL=gemini-3.8-flash';
  }
  if (m.contains('429') || m.contains('quota')) {
    return 'Kuota habis. Tunggu beberapa saat, aplikasi otomatis memakai '
        'model cadangan.';
  }
  return null;
}

/// Laporan teks untuk disalin.
String diagnosticsReport(List<DiagStep> steps) {
  final b = StringBuffer('Diagnosa AI Flunds\n');
  for (final s in steps) {
    b.writeln('${s.ok ? "[OK]" : "[GAGAL]"} ${s.title}: ${s.detail}');
    if (s.fix != null) b.writeln('   Saran: ${s.fix}');
  }
  return b.toString().trim();
}
