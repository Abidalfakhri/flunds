import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/navigation.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/flunds_card.dart';
import '../widgets/menu_group.dart';
import 'app_settings_screen.dart';
import 'auth/register_screen.dart';
import 'business_settings_screen.dart';
import 'categories_list_screen.dart';
import 'profile_screen.dart';
import 'savings_goals_screen.dart';

/// Tab Akun: pintu masuk ke profil, pengaturan usaha, dan pengaturan aplikasi.
class ProfileSettingsScreen extends StatelessWidget {
  const ProfileSettingsScreen({super.key});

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
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Akun')),
      body: ListenableBuilder(
        listenable: Listenable.merge([appData, auth]),
        builder: (context, _) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ProfileCard(onTap: () => pushScreen(context, const ProfileScreen())),
                    if (auth.isGuest) ...[
                      const SizedBox(height: 12),
                      const _GuestBanner(),
                    ],
                    const SizedBox(height: 24),
                    MenuGroup(
                      title: 'Akun saya',
                      rows: [
                        MenuRow(
                          icon: Icons.person_outline,
                          title: 'Profil',
                          subtitle: 'Nama, usaha, kata sandi, hapus akun',
                          onTap: () => pushScreen(context, const ProfileScreen()),
                        ),
                        MenuRow(
                          icon: Icons.settings_outlined,
                          title: 'Pengaturan aplikasi',
                          subtitle: 'Tema, ukuran teks, privasi, AI',
                          onTap: () => pushScreen(context, const AppSettingsScreen()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    MenuGroup(
                      title: 'Kelola usaha',
                      rows: [
                        MenuRow(
                          icon: Icons.storefront_outlined,
                          title: 'Pengaturan usaha',
                          subtitle: 'Modal awal, batas aman, gaji pemilik, pajak',
                          onTap: () => pushScreen(context, const BusinessSettingsScreen()),
                        ),
                        MenuRow(
                          icon: Icons.category_outlined,
                          title: 'Kategori dan anggaran',
                          subtitle: '${appData.categories.length} kategori',
                          onTap: () => pushScreen(context, const CategoriesListScreen()),
                        ),
                        MenuRow(
                          icon: Icons.flag_outlined,
                          title: 'Target menabung',
                          subtitle: '${appData.goals.length} target',
                          onTap: () => pushScreen(context, const SavingsGoalsScreen()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    MenuGroup(
                      title: 'Sesi',
                      rows: [
                        MenuRow(
                          icon: Icons.logout,
                          title: 'Keluar',
                          subtitle: auth.isGuest
                              ? 'Catatan mode tamu akan hilang'
                              : (auth.currentUser?.email ?? ''),
                          danger: true,
                          onTap: () => _confirmSignOut(context),
                        ),
                      ],
                    ),
                    const SizedBox(height: 28),
                    Center(
                      child: Text(
                        'Flunds ${AppSettingsScreen.version}\nCatatan kas untuk usaha rumahan',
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

    return Container(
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
                  color: pal.heroEnd.withValues(alpha: 0.25),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: const BoxDecoration(color: Colors.white24, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(
                    appData.ownerName.isEmpty ? '?' : appData.ownerName[0].toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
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
                          decoration: BoxDecoration(
                            color: Colors.white24,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            accountLabel,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right, color: Colors.white70),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
