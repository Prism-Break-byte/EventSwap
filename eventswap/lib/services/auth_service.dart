import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _db = FirebaseFirestore.instance;

  Future<void> signIn(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email, password: password);

  Future<void> register(String name, String email, String password) async {
    final cred = await _auth.createUserWithEmailAndPassword(email: email, password: password);
    final user = cred.user!;
    await user.updateDisplayName(name);
    // Profil z vlogo "user" ustvarimo najprej, nato pošljemo potrditev e-pošte.
    await _db.collection('users').doc(user.uid).set({'name': name, 'email': email, 'role': 'user'});
    await user.sendEmailVerification();
  }

  /// Prijava z Googlom. Na spletu odpre okno Googla, na telefonu uporabi GoogleSignIn.
  Future<void> signInWithGoogle() async {
    final UserCredential cred;
    if (kIsWeb) {
      cred = await _auth.signInWithPopup(GoogleAuthProvider());
    } else {
      final account = await GoogleSignIn().signIn();
      if (account == null) return; // uporabnik je prekinil prijavo
      final tokens = await account.authentication;
      cred = await _auth.signInWithCredential(
        GoogleAuthProvider.credential(accessToken: tokens.accessToken, idToken: tokens.idToken),
      );
    }
    final user = cred.user!;
    final ref = _db.collection('users').doc(user.uid);
    if (!(await ref.get()).exists) {
      await ref.set({'name': user.displayName ?? '', 'email': user.email ?? '', 'role': 'user'});
    }
  }

  Future<void> resetPassword(String email) => _auth.sendPasswordResetEmail(email: email);

  Future<void> resendVerification() async {
    await _auth.currentUser?.sendEmailVerification();
  }

  /// Osveži račun in vrne true, če je e-naslov potrjen.
  Future<bool> checkVerified() async {
    final user = _auth.currentUser;
    if (user == null) return false;
    await user.reload();
    await _auth.currentUser?.getIdToken(true);
    return _auth.currentUser?.emailVerified ?? false;
  }

  Future<void> signOut() async {
    if (!kIsWeb) await GoogleSignIn().signOut();
    await _auth.signOut();
  }
}

String authErrorMessage(Object e) {
  if (e is FirebaseAuthException) {
    switch (e.code) {
      case 'invalid-email':
        return 'Neveljaven e-naslov.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Napačen e-naslov ali geslo.';
      case 'email-already-in-use':
        return 'Ta e-naslov je že registriran.';
      case 'weak-password':
        return 'Geslo mora imeti vsaj 6 znakov.';
      case 'too-many-requests':
        return 'Preveč poskusov. Počakaj nekaj minut.';
      case 'network-request-failed':
        return 'Ni povezave z internetom.';
      case 'popup-closed-by-user':
      case 'cancelled-popup-request':
        return 'Prijava z Googlom je bila prekinjena.';
      case 'operation-not-allowed':
        return 'Ta način prijave ni vklopljen v Firebase konzoli.';
    }
  }
  return 'Prišlo je do napake. Poskusi znova.';
}
