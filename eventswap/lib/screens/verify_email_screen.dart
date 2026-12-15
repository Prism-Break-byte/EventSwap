import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import '../parts.dart';
import '../services/auth_service.dart';
import '../theme.dart';

/// Prikaže se prijavljenemu uporabniku, ki še ni potrdil e-naslova.
class VerifyEmailScreen extends StatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  final _auth = AuthService();
  bool _busy = false;

  void _snack(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _check() async {
    setState(() => _busy = true);
    try {
      final verified = await _auth.checkVerified();
      // Če je potrjen, AuthGate v main.dart sam pokaže HomeScreen.
      if (!verified) _snack('E-naslov še ni potrjen. Preveri e-pošto.');
    } catch (e) {
      _snack(authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend() async {
    setState(() => _busy = true);
    try {
      await _auth.resendVerification();
      _snack('Potrditvena povezava je ponovno poslana.');
    } catch (e) {
      _snack(authErrorMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = FirebaseAuth.instance.currentUser?.email ?? '';
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 72, 24, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Lockup(),
              const SizedBox(height: 40),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Potrdi e-naslov',
                      style: manrope(size: 24, weight: FontWeight.w800, letterSpacing: -0.5),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Poslali smo povezavo na $email. Klikni jo in nato tukaj pritisni "Preveri potrditev".',
                      style: manrope(size: 15, weight: FontWeight.w500, color: AppColors.soft),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Če e-pošte ni v prejetih, preveri mapo za vsiljeno pošto.',
                      style: manrope(size: 13, weight: FontWeight.w600, color: AppColors.muted),
                    ),
                    const SizedBox(height: 24),
                    FilledButton(
                      onPressed: _busy ? null : _check,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.ink,
                        foregroundColor: AppColors.bg,
                        minimumSize: const Size.fromHeight(52),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        textStyle: manrope(size: 16, weight: FontWeight.w700),
                      ),
                      child: _busy
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.bg),
                            )
                          : const Text('Preveri potrditev'),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy ? null : _resend,
                      style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                      child: Text('Ponovno pošlji e-pošto', style: manrope(size: 15, weight: FontWeight.w700)),
                    ),
                    TextButton(
                      onPressed: () => AuthService().signOut(),
                      style: TextButton.styleFrom(foregroundColor: AppColors.ink),
                      child: Text('Odjava', style: manrope(size: 15, weight: FontWeight.w700)),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
