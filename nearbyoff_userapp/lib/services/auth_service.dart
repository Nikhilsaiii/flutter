import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  Future<User?> signInWithGoogle() async {
    try {
      print("🚀 Starting Google Sign-In...");

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        print("⚠️ Google Sign-In cancelled by user");
        return null;
      }
      print("✅ Google user selected: ${googleUser.email}");

      // Obtain the auth details
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      print("🔑 Got Google tokens: "
          "idToken=${googleAuth.idToken != null}, "
          "accessToken=${googleAuth.accessToken != null}");

      // Create a credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in with Firebase
      final userCredential = await _auth.signInWithCredential(credential);
      print("🎉 Firebase sign-in success: ${userCredential.user?.email}");

      return userCredential.user;
    } catch (e, st) {
      print("❌ Google Sign-In failed: $e");
      print(st);
      return null;
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
      print("👋 User signed out successfully");
    } catch (e) {
      print("❌ Sign out error: $e");
    }
  }
}
