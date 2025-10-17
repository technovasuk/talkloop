import 'package:firebase_auth/firebase_auth.dart' as fa;
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class FirebaseAuthRepository {
  final fa.FirebaseAuth _auth = fa.FirebaseAuth.instance;

  Stream<fa.User?> authState() => _auth.authStateChanges();

  Future<fa.UserCredential> signInWithGoogle() async {
    // Trigger the authentication flow
    final GoogleSignInAccount? gUser = await GoogleSignIn().signIn();
    if (gUser == null) {
      throw Exception('Google sign-in was cancelled');
    }

    // Obtain the auth details from the request
    final GoogleSignInAuthentication gAuth = await gUser.authentication;

    // Create a new credential
    final credential = fa.GoogleAuthProvider.credential(
      accessToken: gAuth.accessToken,
      idToken: gAuth.idToken,
    );

    // Once signed in, return the UserCredential
    return await _auth.signInWithCredential(credential);
  }

  // Microsoft via generic OAuthProvider (configured in Firebase Console)
  Future<fa.UserCredential> signInWithMicrosoft() async {
    final microsoft = fa.OAuthProvider("microsoft.com");
    microsoft.setCustomParameters({'tenant': 'common'});
    microsoft.addScope('User.Read');
    return _auth.signInWithProvider(microsoft);
  }

  Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }
}

final firebaseAuthRepositoryProvider = Provider<FirebaseAuthRepository>((ref) {
  return FirebaseAuthRepository();
});

final authStateProvider = StreamProvider<fa.User?>((ref) {
  final authRepo = ref.read(firebaseAuthRepositoryProvider);
  return authRepo.authState();
});
