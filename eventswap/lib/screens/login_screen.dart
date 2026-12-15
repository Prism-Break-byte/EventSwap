import 'package:flutter/material.dart';
import '../parts.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import 'register_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _auth = AuthService();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _isRegister = false;
  bool _busy = false;
  bool _hidden = true;
  bool _terms = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _snack(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  /// Vrne opozorilo za uporabnika ali null, če je vse v redu.
  String? _check() {
    if (_email.text.trim().isEmpty || _password.text.isEmpty) return 'Vnesi e-naslov in geslo.';
    if (!_isRegister) return null;
    if (_name.text.trim().isEmpty) return 'Vnesi vzdevek.';
    if (_password.text != _confirm.text) return 'Gesli se ne ujemata.';
    if (!_terms) return 'Potrdi pogoje uporabe.';
    return null;
  }

  /// Izvede dejanje in prikaže napako. Uspeh ne potrebuje preusmeritve, AuthGate v main.dart je sam preklopi.
  Future<void> _run(Future<void> Function() action, {String? check}) async {
    if (check != null) {
      _snack(check);
      return;
    }
    setState(() => _busy = true);
    try {
      await action();
    } catch (e) {
      if (mounted) _snack(authErrorMessage(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 420),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Center(child: LogoMark(size: 72)),
                    const SizedBox(height: 16),
                    Text(
                      _isRegister ? 'Ustvari račun' : 'EventSwap',
                      textAlign: TextAlign.center,
                      style: manrope(size: 26, weight: FontWeight.w800, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isRegister
                          ? 'Pridruži se EventSwap skupnosti in začni trgovati.'
                          : 'Dobrodošli nazaj! Varno kupujte in prodajajte vstopnice.',
                      textAlign: TextAlign.center,
                      style: manrope(size: 14, color: AppColors.muted),
                    ),
                    const SizedBox(height: 26),
                    if (_isRegister) ...[
                      const _Label('Vzdevek'),
                      TextField(
                        controller: _name,
                        decoration: fieldDecoration(hint: 'marko99', icon: Icons.person_outline),
                      ),
                      const SizedBox(height: 14),
                    ],
                    const _Label('E-pošta'),
                    TextField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: fieldDecoration(hint: 'ime@primer.si', icon: Icons.mail_outline),
                    ),
                    const SizedBox(height: 14),
                    const _Label('Geslo'),
                    TextField(
                      controller: _password,
                      obscureText: _hidden,
                      decoration: fieldDecoration(
                        icon: Icons.lock_outline,
                        suffix: IconButton(
                          icon: Icon(
                            _hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                            color: AppColors.muted,
                          ),
                          onPressed: () => setState(() => _hidden = !_hidden),
                        ),
                      ),
                    ),
                    if (_isRegister) ...[
                      const SizedBox(height: 14),
                      const _Label('Potrdi geslo'),
                      TextField(
                        controller: _confirm,
                        obscureText: true,
                        decoration: fieldDecoration(icon: Icons.lock_outline),
                      ),
                      const SizedBox(height: 4),
                      Row(children: [
                        Checkbox(value: _terms, onChanged: (v) => setState(() => _terms = v ?? false)),
                        Expanded(
                          child: Text('Strinjam se s pogoji uporabe', style: manrope(size: 13, color: AppColors.soft)),
                        ),
                      ]),
                    ] else
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _busy
                              ? null
                              : () => _run(
                                    () async {
                                      await _auth.resetPassword(_email.text.trim());
                                      if (mounted) _snack('Poslali smo povezavo za ponastavitev gesla.');
                                    },
                                    check: _email.text.trim().isEmpty ? 'Najprej vnesi e-naslov.' : null,
                                  ),
                          child: Text('Pozabljeno geslo?',
                              style: manrope(size: 13, weight: FontWeight.w600, color: AppColors.accentText)),
                        ),
                      ),
                    const SizedBox(height: 12),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.stub,
                        foregroundColor: Colors.white,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _busy
                          ? null
                          : () => _run(
                                () => _isRegister
                                    ? _auth.register(_name.text.trim(), _email.text.trim(), _password.text)
                                    : _auth.signIn(_email.text.trim(), _password.text),
                                check: _check(),
                              ),
                      child: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                            )
                          : Text(_isRegister ? 'Registriraj se' : 'Prijava',
                              style: manrope(size: 16, weight: FontWeight.w600, color: Colors.white)),
                    ),
                    const SizedBox(height: 20),
                    Row(children: [
                      Expanded(child: Divider(color: AppColors.line)),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 10),
                        child: Text(
                          _isRegister ? 'Ali se registriraj z' : 'Ali se prijavi z',
                          style: manrope(size: 12, color: AppColors.muted),
                        ),
                      ),
                      Expanded(child: Divider(color: AppColors.line)),
                    ]),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.ink,
                        backgroundColor: AppColors.surface,
                        side: const BorderSide(color: AppColors.line),
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: _busy ? null : () => _run(_auth.signInWithGoogle),
                      icon: const GoogleGlyph(size: 22),
                      label: Text(
                        _isRegister ? 'Registracija z Google' : 'Nadaljuj z Google',
                        style: manrope(size: 15, weight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Center(
                      child: Wrap(alignment: WrapAlignment.center, children: [
                        Text(_isRegister ? 'Že imaš račun? ' : 'Nimaš računa? ',
                            style: manrope(size: 14, color: AppColors.muted)),
                        GestureDetector(
                          onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => const RegisterScreen())),
                          child: Text(
                            _isRegister ? 'Prijavi se' : 'Registriraj se',
                            style: manrope(size: 14, weight: FontWeight.w700, color: AppColors.accentText),
                          ),
                        ),
                      ]),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
}

class _Label extends StatelessWidget {
  const _Label(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text, style: manrope(size: 13, weight: FontWeight.w600)),
      );
}
