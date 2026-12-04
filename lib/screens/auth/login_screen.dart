import 'package:flutter/material.dart';
import '../../data/auth_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/flunds_card.dart';
import 'auth_widgets.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

enum _Busy { none, login, guest }

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  _Busy _busy = _Busy.none;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = _Busy.login;
      _error = null;
    });
    final error = await auth.signIn(_email.text, _password.text);
    if (!mounted) return;

    setState(() {
      _busy = _Busy.none;
      _error = error;
    });
  }

  Future<void> _guest() async {
    setState(() {
      _busy = _Busy.guest;
      _error = null;
    });
    final error = await auth.continueAsGuest();
    if (!mounted) return;
    setState(() {
      _busy = _Busy.none;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final pal = context.pal;
    final idle = _busy == _Busy.none;

    return AuthScaffold(
      child: AutofillGroup(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const AuthHero(
                title: 'Kas usaha, lebih tenang',
                subtitle: 'Lihat kas, utang, dan gaji pemilik usahamu dalam satu tempat.',
              ),
              const SizedBox(height: 22),
              FlundsCard(
                padding: const EdgeInsets.all(20),
                radius: 24,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Masuk', style: text.titleLarge),
                    const SizedBox(height: 4),
                    Text('Selamat datang kembali.', style: text.bodySmall),
                    const SizedBox(height: 18),
                    if (_error != null) ...[
                      AuthErrorBanner(_error!),
                      const SizedBox(height: 14),
                    ],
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
                      onSubmitted: (_) => _login(),
                      validator: (v) =>
                          (v == null || v.isEmpty) ? 'Kata sandi wajib diisi' : null,
                    ),
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        onPressed: idle
                            ? () => showForgotPasswordSheet(
                                  context,
                                  initialEmail: _email.text.trim(),
                                )
                            : null,
                        child: const Text('Lupa kata sandi?'),
                      ),
                    ),
                    LoadingButton(
                      label: 'Masuk',
                      loading: _busy == _Busy.login,
                      onPressed: idle ? _login : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const _OrDivider(),
              const SizedBox(height: 16),
              OutlinedButton.icon(
                onPressed: idle ? _guest : null,
                icon: _busy == _Busy.guest
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2.2),
                      )
                    : const Icon(Icons.person_outline, size: 20),
                label: const Text('Coba sebagai tamu'),
              ),
              const SizedBox(height: 6),
              Center(
                child: Text(
                  'Tanpa daftar. Bisa diamankan ke akun nanti.',
                  style: text.bodySmall?.copyWith(color: pal.muted),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Belum punya akun?', style: text.bodyMedium),
                  TextButton(
                    onPressed: idle
                        ? () => Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => const RegisterScreen()),
                            )
                        : null,
                    child: const Text('Daftar'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  const _OrDivider();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Expanded(child: Divider()),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Text('atau', style: Theme.of(context).textTheme.bodySmall),
        ),
        const Expanded(child: Divider()),
      ],
    );
  }
}
