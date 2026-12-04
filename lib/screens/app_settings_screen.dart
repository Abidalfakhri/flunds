import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../ai/app_check_setup.dart';
import '../data/app_data.dart';
import '../data/app_settings.dart';
import '../data/auth_service.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../utils/summary_builder.dart';
import '../widgets/ai_diagnostics_sheet.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/info_sheet.dart';
import '../widgets/menu_group.dart';

/// Pengaturan khusus aplikasi: tampilan, privasi, AI, data, dan tentang.
class AppSettingsScreen extends StatelessWidget {
  const AppSettingsScreen({super.key});

  static const String version = '1.0.0';

  Future<void> _copySummary(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: buildCashflowSummary(appData)));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ringkasan kas disalin. Tempel ke WhatsApp atau catatanmu.')),
    );
  }

  Future<void> _reset(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus semua data?',
      message: 'Transaksi, utang dan piutang, target menabung, serta kategori '
          'tambahanmu akan dihapus. Data tidak bisa dikembalikan.',
      confirmLabel: 'Hapus semua',
    );
    if (!confirmed) return;

    auth.resetCurrentWorkspace();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Semua data dikembalikan ke kondisi awal')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan aplikasi')),
      body: ListenableBuilder(
        listenable: Listenable.merge([appSettings, themeController]),
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _SectionLabel('Tampilan'),
                    _Panel(
                      children: [
                        Text('Tema', style: text.titleSmall),
                        const SizedBox(height: 10),
                        SegmentedButton<ThemeMode>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(
                              value: ThemeMode.light,
                              label: Text('Terang'),
                              icon: Icon(Icons.light_mode_outlined, size: 18),
                            ),
                            ButtonSegment(
                              value: ThemeMode.dark,
                              label: Text('Gelap'),
                              icon: Icon(Icons.dark_mode_outlined, size: 18),
                            ),
                            ButtonSegment(
                              value: ThemeMode.system,
                              label: Text('Sistem'),
                              icon: Icon(Icons.brightness_auto_outlined, size: 18),
                            ),
                          ],
                          selected: {themeController.mode},
                          onSelectionChanged: (s) => appSettings.setThemeMode(s.first),
                        ),
                        const SizedBox(height: 18),
                        Text('Ukuran teks', style: text.titleSmall),
                        const SizedBox(height: 10),
                        SegmentedButton<TextSize>(
                          showSelectedIcon: false,
                          segments: const [
                            ButtonSegment(value: TextSize.small, label: Text('Kecil')),
                            ButtonSegment(value: TextSize.normal, label: Text('Normal')),
                            ButtonSegment(value: TextSize.large, label: Text('Besar')),
                          ],
                          selected: {appSettings.textSize},
                          onSelectionChanged: (s) => appSettings.setTextSize(s.first),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    MenuGroup(
                      title: 'Privasi',
                      rows: [
                        MenuRow(
                          icon: Icons.visibility_off_outlined,
                          title: 'Sembunyikan saldo',
                          subtitle: 'Saldo di beranda ditutup titik-titik',
                          trailing: Switch(
                            value: appSettings.hideBalance,
                            onChanged: appSettings.setHideBalance,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    MenuGroup(
                      title: 'Asisten AI',
                      rows: [
                        MenuRow(
                          icon: Icons.auto_awesome_outlined,
                          title: 'Gunakan AI online',
                          subtitle: appSettings.aiEnabled
                              ? 'Memakai Gemini lewat internet'
                              : 'Mati. Jawaban dihitung dari datamu di perangkat',
                          trailing: Switch(
                            value: appSettings.aiEnabled,
                            onChanged: appSettings.setAiEnabled,
                          ),
                        ),
                        MenuRow(
                          icon: Icons.monitor_heart_outlined,
                          title: 'Diagnosa AI',
                          subtitle: 'Periksa sambungan jika AI tidak merespons',
                          onTap: () => showAiDiagnostics(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    MenuGroup(
                      title: 'Data',
                      rows: [
                        MenuRow(
                          icon: Icons.ios_share_outlined,
                          title: 'Salin ringkasan kas',
                          subtitle: 'Untuk dikirim lewat WhatsApp atau disimpan',
                          onTap: () => _copySummary(context),
                        ),
                        MenuRow(
                          icon: Icons.restart_alt_outlined,
                          title: 'Hapus semua data',
                          subtitle: 'Mulai lagi dari catatan kosong',
                          danger: true,
                          onTap: () => _reset(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    MenuGroup(
                      title: 'Tentang',
                      rows: [
                        MenuRow(
                          icon: Icons.info_outline,
                          title: 'Tentang Flunds',
                          subtitle: 'Versi $version',
                          onTap: () => showInfoSheet(
                            context,
                            icon: Icons.account_balance_wallet_outlined,
                            title: 'Flunds $version',
                            body: 'Catatan kas, utang, dan gaji pemilik untuk usaha rumahan. '
                                'Data tersimpan di akunmu dan dianalisis oleh asisten AI '
                                'dengan angka dari catatanmu sendiri.',
                          ),
                        ),
                        MenuRow(
                          icon: Icons.shield_outlined,
                          title: 'Keamanan aplikasi',
                          subtitle: AppCheckInfo.usesDebugProvider
                              ? 'App Check: token debug'
                              : 'App Check: Play Integrity',
                          onTap: () => showInfoSheet(
                            context,
                            icon: Icons.shield_outlined,
                            title: 'Keamanan aplikasi',
                            body: 'Flunds memakai Firebase App Check agar hanya aplikasi '
                                'ini yang bisa memakai layanan AI. Mode saat ini: '
                                '${AppCheckInfo.modeLabel}.',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Text(
                        'Flunds $version',
                        style: text.bodySmall?.copyWith(color: pal.muted),
                      ),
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

class _SectionLabel extends StatelessWidget {
  final String label;

  const _SectionLabel(this.label);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        label,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(color: context.pal.muted),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  final List<Widget> children;

  const _Panel({required this.children});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: pal.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: pal.line),
        boxShadow: pal.softShadow,
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: children),
    );
  }
}
