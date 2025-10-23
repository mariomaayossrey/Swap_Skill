import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;


  Future<void> initializeGoogleSignIn() async {
    await GoogleSignIn.instance.initialize(
      serverClientId:
      '882413005979-vnjdang26q76radrgrrbg2mi67ul9t09.apps.googleusercontent.com',
    );
  }

  Future<User?> signInWithGoogle() async {
    try {

      await initializeGoogleSignIn();

      final googleUser = await GoogleSignIn.instance.authenticate();
      if (googleUser == null) return null;

      final googleAuth = googleUser.authentication;

      final credential = GoogleAuthProvider.credential(
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print('FirebaseAuth error: ${e.message}');
      return null;
    } on GoogleSignInException catch (e) {
      print('GoogleSignIn error: ${e.code}, ${e}');
      return null;
    } catch (e) {
      print('Unknown error: $e');
      return null;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    await GoogleSignIn.instance.signOut();
    await _auth.signOut();
  }
}
