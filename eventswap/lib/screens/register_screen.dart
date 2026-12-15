import 'package:flutter/material.dart';
import '../parts.dart';
import '../services/auth_service.dart';
import '../theme.dart';
import 'terms_screen.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _auth = AuthService();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _busy = false;
  bool _hidePass = true;
  bool _hideConfirm = true;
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
    if (_name.text.trim().isEmpty) return 'Vnesi vzdevek.';
    if (_email.text.trim().isEmpty) return 'Vnesi e-naslov.';
    if (_password.text.length < 6) return 'Geslo mora imeti vsaj 6 znakov.';
    if (_password.text != _confirm.text) return 'Gesli se ne ujemata.';
    if (!_terms) return 'Potrdi pogoje uporabe.';
    return null;
  }

  Future<void> _run(Future<void> Function() action, {String? check}) async {
    if (check != null) {
      _snack(check);
      return;
    }
    setState(() => _busy = true);
    try {
      await action();
      // Uspeh: AuthGate v main.dart pokaže naslednji zaslon, registracijo zato zapremo.
      if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
    } catch (e) {
      if (mounted) _snack(authErrorMessage(e));
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _openTerms() async {
    final accepted = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => const TermsScreen()),
    );
    if (accepted == true && mounted) setState(() => _terms = true);
  }

  InputDecoration _deco(String label, IconData icon, {Widget? suffix}) => InputDecoration(
    labelText: label,
    labelStyle: manrope(size: 14, color: AppColors.muted),
    prefixIcon: Icon(icon, color: AppColors.muted, size: 20),
    suffixIcon: suffix,
    filled: true,
    fillColor: AppColors.surface,
    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.line),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: const BorderSide(color: AppColors.stub, width: 1.5),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      leading: const BackButton(),
      centerTitle: true,
      title: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const LogoMark(size: 24),
          const SizedBox(width: 6),
          Text('EventSwap', style: manrope(size: 17, weight: FontWeight.w800)),
        ],
      ),
    ),
    body: SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Ustvari račun',
                  textAlign: TextAlign.center,
                  style: manrope(size: 26, weight: FontWeight.w800, letterSpacing: -0.5),
                ),
                const SizedBox(height: 6),
                Text(
                  'Pridruži se EventSwap skupnosti in začni trgovati.',
                  textAlign: TextAlign.center,
                  style: manrope(size: 14, color: AppColors.muted),
                ),
                const SizedBox(height: 26),
                TextField(
                  controller: _name,
                  decoration: _deco('Vzdevek (Nickname)', Icons.local_offer_outlined),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: _deco('E-pošta', Icons.mail_outline),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _password,
                  obscureText: _hidePass,
                  decoration: _deco(
                    'Geslo',
                    Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        _hidePass ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.muted,
                      ),
                      onPressed: () => setState(() => _hidePass = !_hidePass),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _confirm,
                  obscureText: _hideConfirm,
                  decoration: _deco(
                    'Potrdi geslo',
                    Icons.lock_outline,
                    suffix: IconButton(
                      icon: Icon(
                        _hideConfirm ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                        color: AppColors.muted,
                      ),
                      onPressed: () => setState(() => _hideConfirm = !_hideConfirm),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Row(children: [
                  Checkbox(value: _terms, onChanged: (v) => setState(() => _terms = v ?? false)),
                  Expanded(
                    child: Wrap(children: [
                      Text('Strinjam se s ', style: manrope(size: 13, color: AppColors.soft)),
                      GestureDetector(
                        onTap: _openTerms,
                        child: Text(
                          'pogoji uporabe',
                          style: manrope(size: 13, weight: FontWeight.w600, color: AppColors.stub)
                              .copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                    ]),
                  ),
                ]),
                const SizedBox(height: 16),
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
                        () => _auth.register(_name.text.trim(), _email.text.trim(), _password.text),
                    check: _check(),
                  ),
                  child: _busy
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                  )
                      : Text('Registriraj se',
                      style: manrope(size: 16, weight: FontWeight.w600, color: Colors.white)),
                ),
                const SizedBox(height: 22),
                Row(children: [
                  Expanded(child: Divider(color: AppColors.line)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    child: Text('Ali se registriraj z', style: manrope(size: 12, color: AppColors.muted)),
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
                  label: Text('Registracija z Google', style: manrope(size: 15, weight: FontWeight.w600)),
                ),
                const SizedBox(height: 22),
                Center(
                  child: Wrap(children: [
                    Text('Že imaš račun? ', style: manrope(size: 14, color: AppColors.muted)),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: Text(
                        'Prijavi se',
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