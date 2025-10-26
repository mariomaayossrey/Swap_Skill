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

  // Sign in with email and password
  Future<void> signIn(String email, String password) async {
    try {
      emit(AuthLoading('email'));
      print('🔄 Starting sign in process...');

      final User? user = await _authService.signInWithEmailAndPassword(
        email,
        password,
      );

      if (user != null) {
        print('✅ Firebase Authentication successful! User ID: ${user.uid}');

        // Try to get user data from Firestore
        UserModel? userModel;
        try {
          userModel = await _userService.getUser(user.uid);
          print('🔍 Firestore query completed');
        } catch (e) {
          print('⚠️ Firestore error (might be expected if no collection): $e');
        }

        if (userModel != null) {
          print('✅ User data found in Firestore');
          emit(AuthAuthenticated(userModel));
        } else {
          print('🔄 User data not found, creating new user document...');

          // Create new user data
          final newUserModel = UserModel(
            id: user.uid,
            email: user.email ?? email,
            name: user.displayName ?? _getNameFromEmail(email),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          try {
            await _userService.createUser(newUserModel);
            print('✅ New user document created successfully!');
            emit(AuthAuthenticated(newUserModel));
          } catch (e) {
            print('❌ Failed to create user document: $e');
            // Even if Firestore fails, we can still proceed with auth
            print('🔄 Proceeding with authentication only (no Firestore data)');
            emit(AuthAuthenticated(newUserModel));
          }
        }
      } else {
        emit(AuthError('Sign in failed - no user returned'));
      }
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      emit(AuthError(_getErrorMessage(e)));
    } catch (e) {
      print('❌ Unexpected error: $e');
      emit(AuthError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  // Helper method to extract name from email
  String _getNameFromEmail(String email) {
    return email.split('@')[0];
  }

  // Sign up with email and password
  // In your AuthCubit - update the signUp method:
  Future<void> signUp(String email, String password, String name) async {
    try {
      emit(AuthLoading('register'));
      print('🔄 Starting registration process...');

      final User? user = await _authService.signUpWithEmailAndPassword(
        email,
        password,
      );

      if (user != null) {
        print('✅ Firebase Auth registration successful! User ID: ${user.uid}');

        // Create user model
        final userModel = UserModel(
          id: user.uid,
          email: email,
          name: name.isNotEmpty ? name : email.split('@')[0],
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        print('🔄 Creating user document in Firestore...');
        try {
          await _userService.createUser(userModel);
          print('✅ User document created successfully in Firestore!');
          emit(AuthAuthenticated(userModel));
        } catch (e) {
          print('❌ Failed to create user document: $e');
          // Even if Firestore fails, we create a local user model
          // This allows the user to proceed while we fix Firestore issues
          print('🔄 Registration completed with local user data');
          final localUserModel = UserModel(
            id: user.uid,
            email: email,
            name: name.isNotEmpty ? name : email.split('@')[0],
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );
          emit(AuthAuthenticated(localUserModel));
        }
      } else {
        emit(AuthError('Registration failed - no user returned'));
      }
    } on FirebaseAuthException catch (e) {
      print('❌ Firebase Auth Error: ${e.code} - ${e.message}');
      emit(AuthError(_getErrorMessage(e)));
    } catch (e) {
      print('❌ Unexpected error: $e');
      emit(AuthError('An unexpected error occurred: ${e.toString()}'));
    }
  }

  // Test method to check Firestore connection
  Future<void> testFirestoreConnection() async {
    try {
      print('🧪 Testing Firestore connection...');

      // Try to create a test document
      await _firestore.collection('test_connection').doc('test').set({
        'timestamp': FieldValue.serverTimestamp(),
        'message': 'Testing Firestore connection',
      });

      print('✅ Firestore connection successful!');

      // Clean up test document
      await _firestore.collection('test_connection').doc('test').delete();

    } catch (e) {
      print('Firestore connection failed: $e');
    }
  }

  // Rest of your methods (signInWithGoogle, signOut, etc.) remain the same...
  Future<void> signInWithGoogle() async {
    try {
      emit(AuthLoading('google'));
      print('Starting Google Sign-In process...');

      final User? user = await _authService.signInWithGoogle();

      if (user != null) {
        print('Google Sign-In successful! User ID: ${user.uid}');

        // Check if user exists in Firestore
        UserModel? userModel;
        try {
          userModel = await _userService.getUser(user.uid);
        } catch (e) {
          print('Firestore error: $e');
        }

        if (userModel == null) {
          print('Creating new user document for Google user...');
          userModel = UserModel(
            id: user.uid,
            email: user.email!,
            name: user.displayName ?? _getNameFromEmail(user.email!),
            createdAt: DateTime.now(),
            updatedAt: DateTime.now(),
          );

          try {
            await _userService.createUser(userModel);
            print('✅ New Google user document created!');
          } catch (e) {
            print('❌ Failed to create Google user document: $e');
          }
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

  // ... keep your existing signOut, getCurrentUser, and error message methods
  Future<void> signOut() async {
    try {
      await _authService.signOut();
      emit(AuthUnauthenticated());
    } catch (e) {
      emit(AuthError('Sign out failed'));
    }
  }

  Future<void> getCurrentUser() async {
    try {
      final User? user = FirebaseAuth.instance.currentUser;
      if (user != null) {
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