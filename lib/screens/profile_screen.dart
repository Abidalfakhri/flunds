import 'package:flutter/material.dart';

import '../data/app_data.dart';
import '../data/auth_service.dart';
import '../theme/app_theme.dart';
import '../utils/navigation.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/flunds_card.dart';
import '../widgets/menu_group.dart';
import 'auth/auth_widgets.dart';
import 'auth/register_screen.dart';
import 'business_settings_screen.dart';

/// Halaman profil: identitas pemilik, data usaha singkat, dan keamanan akun.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _business;
  late final TextEditingController _type;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: appData.ownerName);
    _business = TextEditingController(text: appData.businessName);
    _type = TextEditingController(text: appData.businessType);
  }

  @override
  void dispose() {
    _name.dispose();
    _business.dispose();
    _type.dispose();
    super.dispose();
  }

  bool get _changed =>
      _name.text.trim() != appData.ownerName ||
      _business.text.trim() != appData.businessName ||
      _type.text.trim() != appData.businessType;

  void _snack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final name = _name.text.trim();
    final business = _business.text.trim();
    final type = _type.text.trim().isEmpty ? 'UMKM' : _type.text.trim();

    setState(() => _saving = true);
    try {
      await auth.updateProfile(
        name: name,
        businessName: business,
        businessType: type,
        startingBalance: appData.startingBalance,
        runwayThresholdDays: appData.runwayThresholdDays,
        ownerCutPercentage: appData.ownerCutPercentage,
        taxEstimateEnabled: appData.taxEstimateEnabled,
      );
      appData.updateProfile(
        ownerName: name,
        businessName: business,
        businessType: type,
      );
      if (!mounted) return;
      setState(() => _saving = false);
      _snack('Profil disimpan');
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      _snack('Gagal menyimpan profil. Coba lagi.');
    }
  }

  Future<void> _sendReset() async {
    final email = auth.currentUser?.email ?? '';
    if (email.isEmpty) return;
    final error = await auth.sendPasswordReset(email);
    if (!mounted) return;
    _snack(error ?? 'Email pengaturan ulang dikirim ke $email');
  }

  Future<void> _deleteAccount() async {
    final isGuest = auth.isGuest;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Hapus akun?',
      message: 'Akun dan seluruh catatanmu akan dihapus permanen dan tidak '
          'bisa dikembalikan.',
      confirmLabel: 'Lanjut',
    );
    if (!confirmed || !mounted) return;

    String? password;
    if (!isGuest) {
      password = await showPasswordPrompt(
        context,
        title: 'Konfirmasi kata sandi',
        message: 'Masukkan kata sandi untuk menghapus akun.',
        confirmLabel: 'Hapus akun',
      );
      if (password == null || !mounted) return;
    }

    final error = await auth.deleteAccount(password: password);
    if (!mounted) return;
    if (error != null) {
      _snack(error);
      return;
    }
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Profil saya')),
      body: ListenableBuilder(
        listenable: Listenable.merge([auth, appData]),
        builder: (context, _) {
          final user = auth.currentUser;
          final isGuest = auth.isGuest;
          final hasPassword = !isGuest && (user?.email.isNotEmpty ?? false);

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Column(
                        children: [
                          Container(
                            width: 92,
                            height: 92,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [pal.heroStart, pal.heroEnd],
                              ),
                              boxShadow: pal.softShadow,
                            ),
                            alignment: Alignment.center,
                            child: Text(
                              appData.ownerName.trim().isEmpty
                                  ? '?'
                                  : appData.ownerName.trim()[0].toUpperCase(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 38,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            appData.ownerName.isEmpty ? 'Tanpa nama' : appData.ownerName,
                            style: text.headlineSmall,
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                            decoration: BoxDecoration(
                              color: isGuest ? pal.warningSoft : pal.primarySoft,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              isGuest ? 'Mode tamu' : (user?.email ?? ''),
                              style: text.bodySmall?.copyWith(
                                fontWeight: FontWeight.w600,
                                color: isGuest ? (pal.isDark ? pal.warning : pal.text) : pal.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (isGuest) ...[
                      const SizedBox(height: 18),
                      FlundsCard(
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
                                'Daftar agar catatanmu aman dan bisa dibuka dari perangkat lain.',
                                style: text.bodyMedium,
                              ),
                            ),
                            TextButton(
                              onPressed: () => pushScreen(context, const RegisterScreen()),
                              child: const Text('Daftar'),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: 24),
                    Padding(
                      padding: const EdgeInsets.only(left: 4, bottom: 8),
                      child: Text('Data diri', style: text.titleSmall?.copyWith(color: pal.muted)),
                    ),
                    FlundsCard(
                      padding: const EdgeInsets.all(16),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _name,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Nama kamu',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _business,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.next,
                              onChanged: (_) => setState(() {}),
                              decoration: const InputDecoration(
                                labelText: 'Nama usaha',
                                prefixIcon: Icon(Icons.storefront_outlined),
                              ),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty) ? 'Nama usaha wajib diisi' : null,
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _type,
                              textCapitalization: TextCapitalization.words,
                              textInputAction: TextInputAction.done,
                              onChanged: (_) => setState(() {}),
                              onFieldSubmitted: (_) => _save(),
                              decoration: const InputDecoration(
                                labelText: 'Jenis usaha',
                                hintText: 'Contoh: Kuliner, Fashion, Jasa',
                                prefixIcon: Icon(Icons.category_outlined),
                              ),
                            ),
                            const SizedBox(height: 16),
                            LoadingButton(
                              label: 'Simpan perubahan',
                              loading: _saving,
                              onPressed: _changed ? _save : null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                    MenuGroup(
                      title: 'Usaha',
                      rows: [
                        MenuRow(
                          icon: Icons.tune_outlined,
                          title: 'Pengaturan usaha',
                          subtitle: 'Modal awal, batas aman, gaji pemilik, pajak',
                          onTap: () => pushScreen(context, const BusinessSettingsScreen()),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    MenuGroup(
                      title: 'Keamanan',
                      rows: [
                        if (hasPassword) ...[
                          MenuRow(
                            icon: Icons.lock_outline,
                            title: 'Ubah kata sandi',
                            subtitle: 'Perlu kata sandi saat ini',
                            onTap: () => showChangePasswordSheet(context),
                          ),
                          MenuRow(
                            icon: Icons.mark_email_read_outlined,
                            title: 'Kirim email atur ulang',
                            subtitle: user?.email ?? '',
                            onTap: _sendReset,
                          ),
                        ] else
                          MenuRow(
                            icon: Icons.person_add_alt_outlined,
                            title: 'Amankan akun dengan email',
                            subtitle: 'Daftar agar punya email dan kata sandi',
                            onTap: () => pushScreen(context, const RegisterScreen()),
                          ),
                        MenuRow(
                          icon: Icons.delete_forever_outlined,
                          title: 'Hapus akun',
                          subtitle: 'Hapus akun dan semua catatan secara permanen',
                          danger: true,
                          onTap: _deleteAccount,
                        ),
                      ],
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

/// Sheet ubah kata sandi.
Future<void> showChangePasswordSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => const _ChangePasswordSheet(),
  );
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    final error = await auth.changePassword(current: _current.text, next: _next.text);
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }
    final messenger = ScaffoldMessenger.of(context);
    Navigator.pop(context);
    messenger.showSnackBar(const SnackBar(content: Text('Kata sandi diperbarui')));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;

    return Padding(
      padding: EdgeInsets.fromLTRB(
        22,
        4,
        22,
        20 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Ubah kata sandi', style: text.titleLarge),
              const SizedBox(height: 14),
              if (_error != null) ...[
                AuthErrorBanner(_error!),
                const SizedBox(height: 12),
              ],
              PasswordField(
                controller: _current,
                label: 'Kata sandi saat ini',
                action: TextInputAction.next,
                autofillHints: const [AutofillHints.password],
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 12),
              PasswordField(
                controller: _next,
                label: 'Kata sandi baru (minimal 6 karakter)',
                action: TextInputAction.next,
                autofillHints: const [AutofillHints.newPassword],
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Wajib diisi';
                  if (v.length < 6) return 'Minimal 6 karakter';
                  if (v == _current.text) return 'Harus berbeda dari yang lama';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              PasswordField(
                controller: _confirm,
                label: 'Ulangi kata sandi baru',
                autofillHints: const [AutofillHints.newPassword],
                onSubmitted: (_) => _submit(),
                validator: (v) => v != _next.text ? 'Kata sandi tidak sama' : null,
              ),
              const SizedBox(height: 18),
              LoadingButton(label: 'Simpan kata sandi', loading: _loading, onPressed: _submit),
            ],
          ),
        ),
      ),
    );
  }
}

/// Dialog satu kolom kata sandi. Mengembalikan teks, atau null jika dibatalkan.
Future<String?> showPasswordPrompt(
  BuildContext context, {
  required String title,
  required String message,
  required String confirmLabel,
}) {
  final controller = TextEditingController();
  return showDialog<String>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(message),
          const SizedBox(height: 12),
          PasswordField(
            controller: controller,
            onSubmitted: (v) => Navigator.pop(dialogContext, v),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(dialogContext),
          child: const Text('Batal'),
        ),
        TextButton(
          onPressed: () => Navigator.pop(dialogContext, controller.text),
          style: TextButton.styleFrom(foregroundColor: dialogContext.pal.expense),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
}
