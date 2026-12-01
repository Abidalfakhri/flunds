import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_data.dart';
import '../data/auth_service.dart';
import '../models/insight.dart';
import '../theme/app_theme.dart';
import '../theme/theme_controller.dart';
import '../utils/navigation.dart';
import '../utils/summary_builder.dart';
import '../widgets/nav_destinations.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/flunds_card.dart';
import 'ai_assistant_screen.dart';
import 'auth/register_screen.dart';
import 'business_settings_screen.dart';
import 'categories_list_screen.dart';
import 'notifications_screen.dart';
import 'savings_goals_screen.dart';
import 'simulation_screen.dart';

class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

  Future<void> _shareSummary(BuildContext context) async {
    await Clipboard.setData(ClipboardData(text: buildCashflowSummary(appData)));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Ringkasan kas disalin. Tempel ke WhatsApp atau catatanmu.')),
    );
  }

  Future<void> _confirmReset(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus semua data?',
      message: 'Transaksi, utang dan piutang, target menabung, serta kategori tambahanmu akan dihapus. '
          'Data tidak bisa dikembalikan.',
      confirmLabel: 'Hapus semua',
    );
    if (!confirmed) return;

    auth.resetCurrentWorkspace();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Semua data dikembalikan ke kondisi awal')),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final isGuest = auth.isGuest;

    final confirmed = await showConfirmDialog(
      context,
      title: 'Keluar dari akun?',
      message: isGuest
          ? 'Kamu memakai mode tamu, jadi semua catatan akan hilang setelah keluar. '
              'Daftar dulu kalau ingin menyimpannya.'
          : 'Kamu bisa masuk lagi kapan saja dengan email dan kata sandi.',
      confirmLabel: 'Keluar',
      isDestructive: isGuest,
    );
    if (!confirmed) return;

    await auth.signOut();
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: ListenableBuilder(
        listenable: Listenable.merge([appData, auth, themeController]),
        builder: (context, _) {
          final unpaid = appData.debts.where((d) => !d.isPaid).length;
          final alerts = appData.insights.where((i) => i.level != InsightLevel.info).length;

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProfileCard(onTap: () => pushScreen(context, const BusinessSettingsScreen())),
                    if (auth.isGuest) ...[
                      const SizedBox(height: 12),
                      const _GuestBanner(),
                    ],
                    const SizedBox(height: 24),
                    _MenuGroup(
                      title: 'Fitur',
                      rows: [
                        _MenuRow(
                          icon: Icons.auto_awesome_outlined,
                          title: 'Asisten AI',
                          subtitle: 'Tanya soal kas, utang, dan target',
                          onTap: () => pushScreen(context, const AiAssistantScreen()),
                        ),
                        _MenuRow(
                          icon: Icons.science_outlined,
                          title: 'Simulasi pengeluaran',
                          subtitle: 'Lihat dampaknya ke kas sebelum membeli',
                          onTap: () => pushScreen(context, const SimulationScreen()),
                        ),
                        _MenuRow(
                          icon: Icons.flag_outlined,
                          title: 'Target menabung',
                          subtitle: '${appData.goals.length} target',
                          onTap: () => pushScreen(context, const SavingsGoalsScreen()),
                        ),
                        _MenuRow(
                          icon: Icons.category_outlined,
                          title: 'Kategori dan anggaran',
                          subtitle: '${appData.categories.length} kategori',
                          onTap: () => pushScreen(context, const CategoriesListScreen()),
                        ),
                        _MenuRow(
                          icon: Icons.notifications_outlined,
                          title: 'Pemberitahuan',
                          subtitle: alerts == 0 ? 'Tidak ada yang perlu dicek' : '$alerts perlu dicek',
                          onTap: () => pushScreen(context, const NotificationsScreen()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _MenuGroup(
                      title: 'Usaha',
                      rows: [
                        _MenuRow(
                          icon: Icons.storefront_outlined,
                          title: 'Pengaturan usaha',
                          subtitle: 'Nama, modal awal, batas aman, gaji pemilik, pajak',
                          onTap: () => pushScreen(context, const BusinessSettingsScreen()),
                        ),
                        _MenuRow(
                          icon: Icons.handshake_outlined,
                          title: 'Utang dan piutang',
                          subtitle: '$unpaid catatan belum lunas',
                          onTap: () => goToTab(context, tabDebts),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 8),
                      child: Text('Tampilan', style: text.titleSmall?.copyWith(color: pal.muted)),
                    ),
                    SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(value: ThemeMode.light, label: Text('Terang'), icon: Icon(Icons.light_mode_outlined, size: 18)),
                        ButtonSegment(value: ThemeMode.dark, label: Text('Gelap'), icon: Icon(Icons.dark_mode_outlined, size: 18)),
                        ButtonSegment(value: ThemeMode.system, label: Text('Otomatis'), icon: Icon(Icons.brightness_auto_outlined, size: 18)),
                      ],
                      selected: {themeController.mode},
                      onSelectionChanged: (s) => themeController.setMode(s.first),
                    ),
                    const SizedBox(height: 20),
                    _MenuGroup(
                      title: 'Data',
                      rows: [
                        _MenuRow(
                          icon: Icons.ios_share_outlined,
                          title: 'Salin ringkasan kas',
                          subtitle: 'Untuk dikirim lewat WhatsApp atau disimpan',
                          onTap: () => _shareSummary(context),
                        ),
                        _MenuRow(
                          icon: Icons.restart_alt_outlined,
                          title: 'Hapus semua data',
                          subtitle: 'Mulai lagi dari catatan kosong',
                          danger: true,
                          onTap: () => _confirmReset(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    _MenuGroup(
                      title: 'Akun',
                      rows: [
                        _MenuRow(
                          icon: Icons.logout,
                          title: 'Keluar',
                          subtitle: auth.isGuest ? 'Catatan mode tamu akan hilang' : (auth.currentUser?.email ?? ''),
                          danger: true,
                          onTap: () => _confirmSignOut(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Text(
                        'Flunds 1.0.0\nCatatan kas untuk usaha rumahan',
                        textAlign: TextAlign.center,
                        style: text.bodySmall,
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

class _GuestBanner extends StatelessWidget {
  const _GuestBanner();

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return FlundsCard(
      color: pal.warningSoft,
      borderColor: Colors.transparent,
      radius: 16,
      padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: pal.warning, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Kamu memakai mode tamu. Daftar agar catatanmu tidak hilang.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          TextButton(
            onPressed: () => pushScreen(context, const RegisterScreen()),
            child: const Text('Daftar'),
          ),
        ],
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  final VoidCallback onTap;

  const _ProfileCard({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final user = auth.currentUser;
    final accountLabel = user?.kind == AccountKind.guest ? 'Mode tamu' : (user?.email ?? '');

    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [pal.heroStart, pal.heroEnd]),
          borderRadius: BorderRadius.circular(22),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(
                    appData.ownerName.isEmpty ? '?' : appData.ownerName[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(appData.ownerName, style: text.titleLarge?.copyWith(color: Colors.white)),
                      const SizedBox(height: 2),
                      Text(
                        '${appData.businessName}, ${appData.businessType}',
                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      if (accountLabel.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(color: Colors.white24, borderRadius: BorderRadius.circular(20)),
                          child: Text(
                            accountLabel,
                            style: const TextStyle(color: Colors.white, fontSize: 11.5, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.edit_outlined, color: Colors.white70, size: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuGroup extends StatelessWidget {
  final String title;
  final List<_MenuRow> rows;

  const _MenuGroup({required this.title, required this.rows});

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 8),
          child: Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(color: pal.muted)),
        ),
        FlundsCard(
          padding: EdgeInsets.zero,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) Divider(height: 1, indent: 62, color: pal.line),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _MenuRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool danger;

  const _MenuRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.danger = false,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;
    final color = danger ? pal.expense : pal.primary;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(color: color.withValues(alpha: 0.14), borderRadius: BorderRadius.circular(11)),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: text.bodyLarge?.copyWith(fontWeight: FontWeight.w600)),
                  if (subtitle.isNotEmpty) Text(subtitle, style: text.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: pal.muted),
          ],
        ),
      ),
    );
  }
}
