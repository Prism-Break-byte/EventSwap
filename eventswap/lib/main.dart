import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'firebase_options.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'screens/verify_email_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const EventSwapApp());
}

class EventSwapApp extends StatelessWidget {
  const EventSwapApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'EventSwap',
    debugShowCheckedModeBanner: false,
    theme: buildAppTheme(),
    home: const AuthGate(),
  );
}

/// Odloča, katero stran pokazati:
/// - ni prijavljen: LoginScreen
/// - prijavljen, a e-naslov ni potrjen: VerifyEmailScreen
/// - prijavljen in potrjen: HomeScreen
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) => StreamBuilder<User?>(
    // userChanges() javi tudi, ko se stanje potrditve osveži.
    stream: FirebaseAuth.instance.userChanges(),
    builder: (context, snap) {
      if (snap.connectionState == ConnectionState.waiting) {
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
      }
      final user = snap.data;
      if (user == null) return const LoginScreen();
      if (!user.emailVerified) return const VerifyEmailScreen();
      return const HomeScreen();
    },
  );
}
