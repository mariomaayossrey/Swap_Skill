import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class FirebaseAuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;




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

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;

    if (user == null) {
      throw Exception('No user logged in');
    }

    final String uid = user.uid;
    await _firestore.collection('users').doc(uid).delete();
    await user.delete();
  }

  User? get currentUser => _auth.currentUser;
}