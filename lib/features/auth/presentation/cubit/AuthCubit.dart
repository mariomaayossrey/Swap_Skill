// lib/features/auth/presentation/cubit/AuthCubit.dart
import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/services/firebase_auth_service.dart';
import '../../../../core/services/firebase_user_service.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../../core/storage/biometric_storage.dart';
import '../../../../core/entities/UserEntity.dart';
import 'AuthState.dart';

class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuthService _authService;
  final FirebaseUserService _userService;
  final BiometricService _biometricService;
  final BiometricStorage biometricStorage;

  String? _currentPassword;
  String? _currentEmail;
  UserEntity? _currentUserEntity;

  AuthCubit({
    required FirebaseAuthService authService,
    required FirebaseUserService userService,
    required BiometricService biometricService,
    required this.biometricStorage,
  })  : _authService = authService,
        _userService = userService,
        _biometricService = biometricService,
        super(AuthInitial());

  Future<bool> isBiometricEnabledForCurrentUser() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return false;

      final credentials = await biometricStorage.getCredentials();
      if (credentials == null) return false;

      final storedUserId = credentials['userId'];
      final currentUserId = user.uid;

      final isEnabled = await biometricStorage.isEnabled();
      return isEnabled && storedUserId == currentUserId;
    } catch (e) {
      return false;
    }
  }

  Future<void> _setBiometricPreference(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('biometric_enabled_pref', value);
    } catch (e) {
      print('Failed to save biometric preference: $e');
    }
  }

  Future<bool> _getBiometricPreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getBool('biometric_enabled_pref') ?? false;
    } catch (e) {
      print('Failed to load biometric preference: $e');
      return false;
    }
  }

  Future<void> _setLoggedInFlag(bool value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('isLoggedIn', value);
    } catch (e) {
      print('Failed to write isLoggedIn: $e');
    }
  }

  Future<void> enableBiometric() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        emit(AuthError('You must be logged in first'));
        return;
      }

      if (!await _biometricService.isAvailable()) {
        emit(AuthError('Fingerprint not available on your device'));
        return;
      }

      final authenticated = await _biometricService.authenticate();
      if (!authenticated) {
        emit(AuthError('Fingerprint verification failed'));
        return;
      }

      if (_currentEmail != null && _currentPassword != null) {
        await biometricStorage.enable(
          email: _currentEmail!,
          userId: user.uid,
          password: _currentPassword!,
        );

        await _setBiometricPreference(true);
        emit(AuthSuccess('Fingerprint login enabled!'));

        _currentPassword = null;
        _currentEmail = null;
      } else {
        emit(AuthError('Cannot enable fingerprint. Please login again.'));
      }
    } catch (e) {
      emit(AuthError('Failed to enable fingerprint'));
    }
  }

  Future<void> disableBiometric() async {
    try {
      await biometricStorage.disable();
      await _setBiometricPreference(false);
    } catch (e) {
      print('Failed to disable biometric: $e');
    }
  }

  Future<void> loginWithBiometric() async {
    try {
      emit(AuthLoading('biometric'));

      final isEnabled = await biometricStorage.isEnabled();
      if (!isEnabled) {
        emit(AuthError('Please enable fingerprint from settings first'));
        return;
      }

      final authenticated = await _biometricService.authenticate();
      if (!authenticated) {
        emit(AuthError('Fingerprint verification failed'));
        return;
      }

      final credentials = await biometricStorage.getCredentials();
      if (credentials == null) {
        emit(AuthError('No saved credentials'));
        return;
      }

      final email = credentials['email']!;
      final password = credentials['password']!;
      final storedUserId = credentials['userId']!;

      final User? user = await _authService.signInWithEmailAndPassword(
          email, password);

      if (user == null) {
        emit(AuthError('Login failed'));
        return;
      }

      if (user.uid != storedUserId) {
        await biometricStorage.disable();
        emit(AuthError(
            'Fingerprint data mismatch. Please enable fingerprint again.'));
        return;
      }

      final userEntity = await _userService.getUser(user.uid);
      if (userEntity == null) {
        emit(AuthError('User data not found'));
        return;
      }

      _currentPassword = password;
      _currentEmail = email;

      emit(AuthAuthenticated(userEntity));
      await _setLoggedInFlag(true);
    } catch (e) {
      emit(AuthError('Fingerprint login failed'));
    }
  }

  Future<bool> getBiometricStatus() async {
    try {
      final prefStatus = await _getBiometricPreference();
      final storageStatus = await biometricStorage.isEnabled();

      if (prefStatus != storageStatus) {
        await _setBiometricPreference(storageStatus);
        return storageStatus;
      }

      return prefStatus;
    } catch (e) {
      print('Failed to get biometric status: $e');
      return false;
    }
  }

  Future<void> signIn(String email, String password) async {
    try {
      emit(AuthLoading('email'));

      final User? user =
      await _authService.signInWithEmailAndPassword(email, password);

      if (user == null) {
        emit(AuthError('Sign in failed'));
        return;
      }

      if (!user.emailVerified) {
        await _authService.signOut();
        emit(AuthError('Please verify your email before logging in'));
        return;
      }

      UserEntity? userEntity = await _userService.getUser(user.uid);

      if (userEntity == null) {
        userEntity = UserEntity(
          id: user.uid,
          email: user.email ?? email,
          name: _getNameFromEmail(email),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _userService.createUser(userEntity);
      }

      _currentPassword = password;
      _currentEmail = email;
      _currentUserEntity = userEntity;

      emit(AuthAuthenticated(userEntity));
      await _setLoggedInFlag(true);
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_getErrorMessage(e)));
    } catch (e) {
      emit(AuthError('Unexpected error occurred'));
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    try {
      emit(AuthLoading('register'));

      final User? user =
      await _authService.signUpWithEmailAndPassword(email, password);

      if (user == null) {
        emit(AuthError('Registration failed'));
        return;
      }

      await user.sendEmailVerification();

      final String? deviceToken = await FirebaseMessaging.instance.getToken();

      final userEntity = UserEntity(
        id: user.uid,
        email: email,
        name: name.isNotEmpty ? name : _getNameFromEmail(email),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        deviceToken: deviceToken,
      );

      await _userService.createUser(userEntity);
      await _authService.signOut();

      emit(AuthEmailVerificationSent(email: email));
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_getErrorMessage(e)));
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      emit(AuthLoading('google'));

      final User? user = await _authService.signInWithGoogle();

      if (user == null) {
        emit(AuthError('Google sign in failed'));
        return;
      }

      UserEntity? userEntity = await _userService.getUser(user.uid);

      if (userEntity == null) {
        userEntity = UserEntity(
          id: user.uid,
          email: user.email!,
          name: user.displayName ?? _getNameFromEmail(user.email!),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _userService.createUser(userEntity);
      }

      _currentEmail = user.email;
      _currentUserEntity = userEntity;

      emit(AuthAuthenticated(userEntity));
      await _setLoggedInFlag(true);
    } catch (e) {
      emit(AuthError('Google sign in failed'));
    }
  }

  Future<void> signOut() async {
    try {
      await _authService.signOut();
      emit(AuthUnauthenticated());
      await _setLoggedInFlag(false);

      _currentPassword = null;
      _currentEmail = null;
    } catch (e) {
      emit(AuthError('Sign out failed'));
    }
  }

  Future<void> deleteAccount() async {
    try {
      emit(AuthLoading('delete_account'));
      await _authService.deleteAccount();

      await biometricStorage.disable();
      await _setBiometricPreference(false);

      emit(AuthUnauthenticated());
      await _setLoggedInFlag(false);

      _currentPassword = null;
      _currentEmail = null;
      _currentUserEntity = null;
    } catch (e) {
      emit(AuthError('Delete account failed'));
    }
  }

  Future<void> getCurrentUser() async {
    try {
      final User? user = FirebaseAuth.instance.currentUser;

      if (user == null || !user.emailVerified) {
        emit(AuthUnauthenticated());
        await _setLoggedInFlag(false);
        return;
      }

      final UserEntity? userEntity = await _userService.getUser(user.uid);

      if (userEntity != null) {
        _currentUserEntity = userEntity;
        emit(AuthAuthenticated(userEntity));
        await _setLoggedInFlag(true);
      } else {
        emit(AuthUnauthenticated());
        await _setLoggedInFlag(false);
      }
    } catch (e) {
      emit(AuthUnauthenticated());
      await _setLoggedInFlag(false);
    }
  }

  String _getNameFromEmail(String email) => email.split('@').first;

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
        return e.message ?? 'Authentication error';
    }
  }
}