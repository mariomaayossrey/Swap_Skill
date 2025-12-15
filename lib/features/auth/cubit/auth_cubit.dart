import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:swapskill/features/auth/models/user_model.dart';

import '../../../core/services/firebase_auth_service.dart';
import '../../../core/services/firebase_user_service.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuthService _authService;
  final FirebaseUserService _userService;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthCubit({
    required FirebaseAuthService authService,
    required FirebaseUserService userService,
  })  : _authService = authService,
        _userService = userService,
        super(AuthInitial());

  Future<void> signIn(String email, String password) async {
    try {
      emit(AuthLoading('email'));
      print('🔄 Starting sign in process...');

      final User? user = await _authService.signInWithEmailAndPassword(email, password);

      if (user != null) {
        print('✅ Firebase Authentication successful! User ID: ${user.uid}');

        // 🔥 CHECK EMAIL VERIFICATION FIRST
        if (!user.emailVerified) {
          print('❌ Email not verified!');
          await _authService.signOut(); // Sign out unverified user
          emit(AuthError('Please verify your email before logging in. Check your inbox for the verification link.'));
          return;
        }

        UserModel? userModel;
        try {
          userModel = await _userService.getUser(user.uid);
          print('🔍 Firestore query completed');
        } catch (e) {
          print('⚠️ Firestore error: $e');
        }

        if (userModel != null) {
          emit(AuthAuthenticated(userModel));
        } else {
          final newUserModel = UserModel(
            id: user.uid,
            email: user.email ?? email,
            username: user.displayName ?? _getNameFromEmail(email),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await _userService.createUser(newUserModel);
          emit(AuthAuthenticated(newUserModel));
        }
      } else {
        emit(AuthError('Sign in failed - no user returned'));
      }
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_getErrorMessage(e)));
    } catch (e) {
      emit(AuthError('Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    try {
      emit(AuthLoading('register'));
      print('🔄 Starting registration process...');

      // Register user
      final User? user = await _authService.signUpWithEmailAndPassword(email, password);

      if (user == null) {
        emit(AuthError('Registration failed - no user returned'));
        return;
      }

      // Send email verification
      await user.sendEmailVerification();
      print("📩 Verification email sent!");

      // Save user model
      final userModel = UserModel(
        id: user.uid,
        email: email,
        username: name.isNotEmpty ? name : _getNameFromEmail(email),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _userService.createUser(userModel);

      // 🔥 SIGN OUT USER AFTER REGISTRATION - Don't let them stay logged in
      await _authService.signOut();

      // 🔥 Send state to show verification dialog
      emit(AuthEmailVerificationSent(email: email));

    } on FirebaseAuthException catch (e) {
      emit(AuthError(_getErrorMessage(e)));
    } catch (e) {
      emit(AuthError('Unexpected error: ${e.toString()}'));
    }
  }

  Future<void> checkEmailVerification() async {
    User? user = FirebaseAuth.instance.currentUser;
    await user?.reload();  // refresh user data

    if (user != null && user.emailVerified) {
      print("Email verified");
    } else {
      print("Email NOT verified");
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      emit(AuthLoading('google'));
      print('Starting Google Sign-In process...');

      final User? user = await _authService.signInWithGoogle();

      if (user != null) {
        print('Google Sign-In successful! User ID: ${user.uid}');
        UserModel? userModel;

        try {
          userModel = await _userService.getUser(user.uid);
        } catch (e) {
          print('Firestore error: $e');
        }

        if (userModel == null) {
          userModel = UserModel(
            id: user.uid,
            email: user.email!,
            username: user.displayName ?? _getNameFromEmail(user.email!),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          await _userService.createUser(userModel);
          print('✅ New Google user document created!');
        }

        emit(AuthAuthenticated(userModel));
      } else {
        emit(AuthError('Google sign in failed - no user returned'));
      }
    } catch (e) {
      print('❌ Google Sign-In error: $e');
      emit(AuthError('Google sign in failed: ${e.toString()}'));
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError('Sign out failed'));
    }
  }


  Future<void> deleteAccount() async {
    try {
      emit(AuthLoading('delete_account'));

      await _authService.deleteAccount();

      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError('Delete account failed, please re-login'));
    }
  }




  Future<void> getCurrentUser() async {
    try {
      final User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        if (!user.emailVerified) {
          await _authService.signOut();
          emit(AuthUnauthenticated());
          return;
        }

        final UserModel? userModel = await _userService.getUser(user.uid);
        if (userModel != null) {
          emit(AuthAuthenticated(userModel));
        } else {
          emit(AuthUnauthenticated());
        }
      } else {
        emit(AuthUnauthenticated());
      }
    } catch (e) {
      emit(AuthUnauthenticated());
    }
  }

  Future<void> testFirestoreConnection() async {
    try {
      print('🧪 Testing Firestore connection...');
      await _firestore.collection('test_connection').doc('test').set({
        'timestamp': FieldValue.serverTimestamp(),
        'message': 'Testing Firestore connection',
      });
      print('✅ Firestore connection successful!');
      await _firestore.collection('test_connection').doc('test').delete();
    } catch (e) {
      print('Firestore connection failed: $e');
    }
  }







  String _getNameFromEmail(String email) => email.split('@')[0];

  String _getErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email';
      case 'wrong-password':
        return 'Wrong password provided';
      case 'email-already-in-use':
        return 'Email already in use';
      case 'weak-password':
        return 'Password is too weak';
      case 'invalid-email':
        return 'Invalid email address';
      case 'user-disabled':
        return 'This user has been disabled';
      case 'network-request-failed':
        return 'Network error. Please check your connection';
      default:
        return e.message ?? 'An error occurred';
    }
  }
}