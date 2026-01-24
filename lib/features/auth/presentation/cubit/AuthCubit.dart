import 'package:bloc/bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/entities/UserEntity.dart';
import '../../../../core/services/firebase_auth_service.dart';
import '../../../../core/services/firebase_user_service.dart';
import '../../../../core/services/biometric_service.dart';
import '../../../../core/storage/biometric_storage.dart';
import '../../domain/use_cases/CheckAuthStatusUseCase.dart';
import '../../domain/use_cases/DeleteAccountUseCase.dart';
import '../../domain/use_cases/LogoutUseCase.dart';
import '../../domain/use_cases/RegisterUseCase.dart';
import '../../domain/use_cases/LoginUseCase.dart';
import 'AuthState.dart';


class AuthCubit extends Cubit<AuthState> {
  final FirebaseAuthService _authService;
  final FirebaseUserService _userService;
  final BiometricService _biometricService;
  final BiometricStorage biometricStorage;
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final CheckAuthStatusUseCase _checkAuthStatusUseCase;
  final LogoutUseCase _logoutUseCase;
  final DeleteAccountUseCase _deleteAccountUseCase;

  String? _currentPassword;
  String? _currentEmail;
  UserEntity? _currentUser;

  AuthCubit({
    required FirebaseAuthService authService,
    required FirebaseUserService userService,
    required BiometricService biometricService,
    required this.biometricStorage,
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required CheckAuthStatusUseCase checkAuthStatusUseCase,
    required LogoutUseCase logoutUseCase,
    required DeleteAccountUseCase deleteAccountUseCase,
  })  : _authService = authService,
        _userService = userService,
        _biometricService = biometricService,
        _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _checkAuthStatusUseCase = checkAuthStatusUseCase,
        _logoutUseCase = logoutUseCase,
        _deleteAccountUseCase = deleteAccountUseCase,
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

      final result = await _loginUseCase.call(LoginParams(
        email: email,
        password: password,
      ));

      result.fold(
            (failure) => emit(AuthError(failure.message)),
            (userEntity) async {
          if (userEntity.id != storedUserId) {
            await biometricStorage.disable();
            emit(AuthError('Fingerprint data mismatch. Please enable fingerprint again.'));
            return;
          }

          _currentPassword = password;
          _currentEmail = email;
          _currentUser = userEntity;

          emit(AuthAuthenticated(userEntity));
          await _setLoggedInFlag(true);
        },
      );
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

      final result = await _loginUseCase.call(LoginParams(
        email: email,
        password: password,
      ));

      result.fold(
            (failure) => emit(AuthError(failure.message)),
            (userEntity) async {
          _currentPassword = password;
          _currentEmail = email;
          _currentUser = userEntity;

          emit(AuthAuthenticated(userEntity));
          await _setLoggedInFlag(true);
        },
      );
    } catch (e) {
      emit(AuthError('Unexpected error occurred'));
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    try {
      emit(AuthLoading('register'));

      final result = await _registerUseCase.call(RegisterParams(
        email: email,
        password: password,
        name: name,
      ));

      result.fold(
            (failure) => emit(AuthError(failure.message)),
            (email) => emit(AuthEmailVerificationSent(email: email)),
      );
    } catch (e) {
      emit(AuthError('Registration failed'));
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

      final userModel = await _userService.getUser(user.uid);

      if (userModel == null) {
        final newUser = UserEntity(
          id: user.uid,
          email: user.email!,
          name: user.displayName ?? _getNameFromEmail(user.email!),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );

        await _userService.createUser(userModel!);
        _currentUser = newUser;
      } else {
        _currentUser = userModel;
      }

      _currentEmail = user.email;
      emit(AuthAuthenticated(_currentUser!));
      await _setLoggedInFlag(true);
    } catch (e) {
      emit(AuthError('Google sign in failed'));
    }
  }

  Future<void> signOut() async {
    final result = await _logoutUseCase.call();

    result.fold(
          (failure) => emit(AuthError(failure.message)),
          (_) async {
        emit(AuthUnauthenticated());
        await _setLoggedInFlag(false);

        _currentPassword = null;
        _currentEmail = null;
      },
    );
  }

  Future<void> deleteAccount() async {
    try {
      emit(AuthLoading('delete_account'));

      final result = await _deleteAccountUseCase.call();

      result.fold(
            (failure) => emit(AuthError(failure.message)),
            (_) async {
          await biometricStorage.disable();
          await _setBiometricPreference(false);

          emit(AuthUnauthenticated());
          await _setLoggedInFlag(false);

          _currentPassword = null;
          _currentEmail = null;
          _currentUser = null;
        },
      );
    } catch (e) {
      emit(AuthError('Delete account failed'));
    }
  }

  Future<void> getCurrentUser() async {
    final result = await _checkAuthStatusUseCase.call();

    result.fold(
          (failure) async {
        emit(AuthUnauthenticated());
        await _setLoggedInFlag(false);
      },
          (userEntity) async {
        _currentUser = userEntity;
        emit(AuthAuthenticated(userEntity));
        await _setLoggedInFlag(true);
      },
    );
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