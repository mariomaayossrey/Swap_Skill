import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  /// Initialize Google Sign-In if needed
  Future<void> initializeGoogleSignIn() async {
    // Optionally configure scopes or hostedDomain here if necessary
    return;
  }

  /// 🔹 Sign in with Email and Password
  Future<User?> signInWithEmailAndPassword(String email, String password) async {
    try {
      print("🔑 Signing in with email: $email");

      final UserCredential userCredential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      print("✅ Email sign-in success: ${userCredential.user?.uid}");
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print("❌ Firebase Auth Exception (signIn): ${e.code} - ${e.message}");
      rethrow;
    } catch (e) {
      print("❌ Unexpected error during sign-in: $e");
      rethrow;
    }
  }

  /// 🔹 Sign up with Email and Password
  Future<User?> signUpWithEmailAndPassword(String email, String password) async {
    try {
      print("📝 Registering user with email: $email");

      final UserCredential userCredential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      print("✅ Email registration success: ${userCredential.user?.uid}");
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print("❌ Firebase Auth Exception (signUp): ${e.code} - ${e.message}");
      rethrow;
    } catch (e) {
      print("❌ Unexpected error during registration: $e");
      rethrow;
    }
  }

  /// 🔹 Sign in with Google
  Future<User?> signInWithGoogle() async {
    try {
      print("🚀 Starting Google Sign-In process...");

      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();

      if (googleUser == null) {
        print("⚠️ Google Sign-In aborted by user.");
        return null;
      }

      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final UserCredential userCredential = await _auth.signInWithCredential(credential);
      final User? user = userCredential.user;

      print("✅ Google Sign-In success: ${user?.email} (UID: ${user?.uid})");
      return user;
    } on FirebaseAuthException catch (e) {
      print("❌ Firebase Auth Exception (Google): ${e.code} - ${e.message}");
      rethrow;
    } catch (e) {
      print("❌ Unexpected error during Google Sign-In: $e");
      rethrow;
    }
  }

  /// 🔹 Sign out from both Google and Firebase
  Future<void> signOut() async {
    try {
      print("🚪 Signing out user...");

      await _googleSignIn.signOut();
      await _auth.signOut();

      print("✅ Sign-out successful!");
    } catch (e) {
      print("❌ Sign-out error: $e");
      rethrow;
    }
  }

  /// 🔹 Get the currently signed-in user
  User? get currentUser => _auth.currentUser;
}
