import 'package:flutter/material.dart';
import '../../data/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/formatters.dart';
import '../../widgets/flunds_card.dart';
import 'auth_widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _business = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _balance = TextEditingController();
  final _confirm = TextEditingController();

  bool _loading = false;
  String? _error;

  bool get _upgrading => auth.isGuest;

  @override
  void dispose() {
    _name.dispose();
    _business.dispose();
    _email.dispose();
    _password.dispose();
    _balance.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    final balance =
        int.tryParse(_balance.text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final error = await auth.register(
      name: _name.text,
      businessName: _business.text,
      email: _email.text,
      password: _password.text,
      startingBalance: balance,
    );
    if (!mounted) return;

    if (error != null) {
      setState(() {
        _loading = false;
        _error = error;
      });
      return;
    }

    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pal = context.pal;

    return AuthScaffold(
      showBack: true,
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AuthHero(
                title: _upgrading ? 'Amankan catatanmu' : 'Buat akun Flunds',
                subtitle: _upgrading
                    ? 'Catatan yang sudah kamu buat sebagai tamu ikut pindah ke akun baru.'
                    : 'Gratis. Data usaha bisa kamu ubah kapan saja di menu Akun.',
                showChips: false,
              ),
              const SizedBox(height: 22),
              if (_error != null) ...[
                AuthErrorBanner(_error!),
                const SizedBox(height: 14),
              ],
              _FormSection(
                icon: Icons.person_outline,
                title: 'Tentang kamu',
                children: [
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    decoration: const InputDecoration(labelText: 'Nama kamu'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Nama wajib diisi' : null,
                  ),
                ],
              ),
              const SizedBox(height: 14),
              _FormSection(
                icon: Icons.storefront_outlined,
                title: 'Usahamu',
                children: [
                  TextFormField(
                    controller: _business,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    decoration: const InputDecoration(labelText: 'Nama usaha'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Nama usaha wajib diisi' : null,
                  ),
                  if (!_upgrading) ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _balance,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      inputFormatters: [AmountInputFormatter()],
                      decoration: const InputDecoration(
                        labelText: 'Modal awal atau saldo kas (opsional)',
                        prefixText: 'Rp ',
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 14),
              _FormSection(
                icon: Icons.lock_outline,
                title: 'Akun',
                children: [
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(
                      labelText: 'Email',
                      prefixIcon: Icon(Icons.mail_outline),
                    ),
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'Email wajib diisi';
                      if (!AuthService.isValidEmail(v)) return 'Format email belum benar';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: _password,
                    label: 'Kata sandi (minimal 6 karakter)',
                    action: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'Kata sandi wajib diisi';
                      if (v.length < 6) return 'Minimal 6 karakter';
                      return null;
                    },
                  ),
                  ListenableBuilder(
                    listenable: _password,
                    builder: (context, _) => PasswordStrengthBar(password: _password.text),
                  ),
                  const SizedBox(height: 12),
                  PasswordField(
                    controller: _confirm,
                    label: 'Ulangi kata sandi',
                    autofillHints: const [AutofillHints.newPassword],
                    onSubmitted: (_) => _submit(),
                    validator: (v) => v != _password.text ? 'Kata sandi tidak sama' : null,
                  ),
                ],
              ),
              const SizedBox(height: 22),
              LoadingButton(
                label: _upgrading ? 'Simpan ke akun' : 'Daftar dan masuk',
                loading: _loading,
                onPressed: _submit,
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Dengan mendaftar, kamu setuju catatanmu disimpan di akunmu.',
                  textAlign: TextAlign.center,
                  style: text.bodySmall?.copyWith(color: pal.muted, fontSize: 11.5),
                ),
              ),
              if (!_upgrading) ...[
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Sudah punya akun?', style: text.bodyMedium),
                    TextButton(
                      onPressed: _loading ? null : () => Navigator.pop(context),
                      child: const Text('Masuk'),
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

class _FormSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final List<Widget> children;

  const _FormSection({
    required this.icon,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final pal = context.pal;
    final text = Theme.of(context).textTheme;

    return FlundsCard(
      radius: 22,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 28,
                height: 28,
                decoration: BoxDecoration(
                  color: pal.primarySoft,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(icon, size: 16, color: pal.primary),
              ),
              const SizedBox(width: 10),
              Text(title, style: text.titleSmall),
            ],
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}
