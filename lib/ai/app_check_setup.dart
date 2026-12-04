import 'dart:async';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Mode App Check.
///
/// - `debug` (bawaan): jalan di mana saja, termasuk APK yang dipasang manual
///   (sideload) tanpa Play Store. Token harus didaftarkan SEKALI di Firebase
///   Console > App Check > Apps > Android > Manage debug tokens.
/// - `playintegrity`: lebih aman, tetapi HANYA lolos jika aplikasi dipasang
///   dari Google Play. Pakai ini nanti untuk rilis resmi di Play Store.
///
/// Contoh build:
///   flutter build apk --release --dart-define=APPCHECK_DEBUG_TOKEN=uuid-anda
///   flutter build appbundle --release --dart-define=APPCHECK_MODE=playintegrity
const String _mode = String.fromEnvironment(
  'APPCHECK_MODE',
  defaultValue: 'debug',
);

/// Token debug tetap. Wajib sama dengan yang didaftarkan di Firebase Console.
/// Sebaiknya diberikan lewat --dart-define, bukan ditulis di kode.
const String _debugToken = String.fromEnvironment(
  'APPCHECK_DEBUG_TOKEN',
  defaultValue: 'f18287f2-a0bd-476e-9770-8dcabe3aaec4',
);

const String _recaptchaSiteKey = String.fromEnvironment('RECAPTCHA_SITE_KEY');

class AppCheckInfo {
  AppCheckInfo._();

  static bool get usesDebugProvider => _mode != 'playintegrity';

  static String get modeLabel =>
      usesDebugProvider ? 'Debug token (jalan di mana saja)' : 'Play Integrity (hanya dari Play Store)';

  static String get debugToken => _debugToken;

  /// Error terakhir saat mengaktifkan App Check, jika ada.
  static String? activateError;
}

Future<void> initAppCheck() async {
  final useDebug = AppCheckInfo.usesDebugProvider && _debugToken.isNotEmpty;

  try {
    await FirebaseAppCheck.instance
        .activate(
          providerWeb: useDebug
              ? WebDebugProvider(debugToken: _debugToken)
              : (_recaptchaSiteKey.isEmpty
                  ? null
                  : ReCaptchaV3Provider(_recaptchaSiteKey)),
          providerAndroid: useDebug
              ? AndroidDebugProvider(debugToken: _debugToken)
              : const AndroidPlayIntegrityProvider(),
          providerApple: useDebug
              ? AppleDebugProvider(debugToken: _debugToken)
              : const AppleDeviceCheckProvider(),
        )
        .timeout(const Duration(seconds: 10));
    debugPrint('[AppCheck] aktif (${useDebug ? "debug token" : "provider asli"}).');

    // Pemanasan token di latar belakang supaya pertanyaan AI pertama cepat.
    unawaited(
      FirebaseAppCheck.instance
          .getToken()
          .timeout(const Duration(seconds: 15))
          .then<void>((_) {})
          .catchError((Object e) {
        debugPrint('[AppCheck] pemanasan token gagal: $e');
      }),
    );
  } catch (e) {
    AppCheckInfo.activateError = e.toString();
    debugPrint('[AppCheck] gagal diaktifkan: $e');
  }
}

/// Hasil cek token App Check: (berhasil, keterangan).
Future<(bool, String)> checkAppCheckToken() async {
  try {
    final token = await FirebaseAppCheck.instance
        .getToken(true)
        .timeout(const Duration(seconds: 15));
    if (token == null || token.isEmpty) {
      return (false, 'Token kosong.');
    }
    return (true, 'Token diterima.');
  } on TimeoutException {
    return (false, 'Waktu habis saat meminta token. Periksa internet.');
  } catch (e) {
    return (false, e.toString());
  }
}

Future<String> probeAppCheck() async {
  final (ok, detail) = await checkAppCheckToken();
  return ok ? 'App Check: token OK' : 'App Check: gagal ($detail)';
}
