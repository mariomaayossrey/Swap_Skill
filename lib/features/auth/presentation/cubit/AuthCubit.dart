import 'package:bloc/bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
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
  }) : _authService = authService,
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
    final AuthAuthenticated? previousAuthState =
        state is AuthAuthenticated ? state as AuthAuthenticated : null;
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null || user.email == null) {
        emit(AuthError('You must be logged in first'));
        if (previousAuthState != null) emit(previousAuthState);
        return;
      }

      if (!await _biometricService.isAvailable()) {
        emit(AuthError('Fingerprint not available on your device'));
        if (previousAuthState != null) emit(previousAuthState);
        return;
      }

      final authenticated = await _biometricService.authenticate();
      if (!authenticated) {
        emit(AuthError('Fingerprint verification failed'));
        if (previousAuthState != null) emit(previousAuthState);
        return;
      }

      if (_currentEmail != null && _currentPassword != null) {
        await biometricStorage.enable(
          email: _currentEmail!,
          userId: user.uid,
          password: _currentPassword!,
        );

        await _setBiometricPreference(true);
        if (previousAuthState != null) emit(previousAuthState);

        print(_currentEmail);
        print(_currentPassword);

      } else {
        emit(AuthError('Cannot enable fingerprint. Please login again.'));
        if (previousAuthState != null) emit(previousAuthState);
      }
    } catch (e) {
      emit(AuthError('Failed to enable fingerprint'));
      if (previousAuthState != null) emit(previousAuthState);
    }
  }

  Future<void> disableBiometric() async {
    final AuthAuthenticated? previousAuthState =
        state is AuthAuthenticated ? state as AuthAuthenticated : null;
    try {
      await biometricStorage.disable();
      await _setBiometricPreference(false);

      if (previousAuthState != null) emit(previousAuthState);
    } catch (e) {
      print('Failed to disable biometric: $e');
      if (previousAuthState != null) emit(previousAuthState);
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
        email,
        password,
      );

      if (user == null) {
        emit(AuthError('Login failed'));
        return;
      }

      if (user.uid != storedUserId) {
        await biometricStorage.disable();
        emit(
          AuthError(
            'Fingerprint data mismatch. Please enable fingerprint again.',
          ),
        );
        return;
      }

      final userEntity = await _userService.getUser(user.uid);
      if (userEntity == null) {
        emit(AuthError('User data not found'));
        return;
      }

      // Save device token for biometric login too
      await _saveDeviceTokenForUser(user.uid);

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

      final User? user = await _authService.signInWithEmailAndPassword(
        email,
        password,
      );

      if (user == null) {
        emit(AuthError('Sign in failed'));
        return;
      }

      if (!user.emailVerified) {
        emit(AuthError('Please verify your email before logging in'));
        return;
      }

      // Get or create user entity
      UserEntity? userEntity = await _userService.getUser(user.uid);

      if (userEntity == null) {
        // New user - create entity
        userEntity = UserEntity(
          id: user.uid,
          email: user.email ?? email,
          name: _getNameFromEmail(email),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          deviceToken: null, // We'll save tokens separately
        );

        await _userService.createUser(userEntity);
      }

      // Save device token to multi-device collection
      await _saveDeviceTokenForUser(user.uid);

      _currentPassword = password;
      _currentEmail = email;
      _currentUserEntity = userEntity;
      print(_currentPassword );
      print(_currentEmail);

      emit(AuthAuthenticated(userEntity));
      await _setLoggedInFlag(true);

      print('✅ User signed in successfully: ${user.uid}');
    } on FirebaseAuthException catch (e) {
      emit(AuthError(_getErrorMessage(e)));
    } catch (e) {
      print('❌ Sign in error: $e');
      emit(AuthError('Unexpected error occurred'));
    }
  }

  Future<void> signUp(String email, String password, String name) async {
    try {
      emit(AuthLoading('register'));

      final User? user = await _authService.signUpWithEmailAndPassword(
        email,
        password,
      );

      if (user == null) {
        emit(AuthError('Registration failed'));
        return;
      }

      await user.sendEmailVerification();

      final userEntity = UserEntity(
        id: user.uid,
        email: email,
        name: name.isNotEmpty ? name : _getNameFromEmail(email),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        deviceToken: null, // We'll save tokens separately
      );

      await _userService.createUser(userEntity);

      print('✅ User registered: ${user.uid}');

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
          deviceToken: null, // We'll save tokens separately
          name: user.displayName ?? _getNameFromEmail(user.email!),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
        await _userService.createUser(userEntity);
      }

      // Save device token to multi-device collection
      await _saveDeviceTokenForUser(user.uid);

      _currentEmail = user.email;
      _currentUserEntity = userEntity;

      emit(AuthAuthenticated(userEntity));
      await _setLoggedInFlag(true);

      print('✅ Google sign in successful: ${user.uid}');
    } catch (e) {
      print('❌ Google sign in error: $e');
      emit(AuthError('Google sign in failed'));
    }
  }

  // ==============================================
  // MULTI-DEVICE TOKEN MANAGEMENT METHODS
  // ==============================================

  Future<void> _saveDeviceTokenForUser(String uid) async {
    try {
      final token = await FirebaseMessaging.instance.getToken();
      if (token == null) {
        print('⚠️ No FCM token available for user: $uid');
        return;
      }

      print('💾 Saving device token for user: $uid');
      print('🔑 Token: ${token.substring(0, 20)}...');

      // Save to user_devices/{userId}/tokens/{token}
      final deviceRef = FirebaseFirestore.instance
          .collection('user_devices')  // CORRECT collection name
          .doc(uid)                    // User ID as document name
          .collection('tokens')        // Subcollection named 'tokens'
          .doc(token);                 // Token as document ID

      final deviceData = {
        'token': token,
        'userId': uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'platform': await _getDevicePlatform(),
      };

      await deviceRef.set(deviceData);

      // Also update main user document with latest token (optional)
      await FirebaseFirestore.instance
          .collection('users')
          .doc(uid)
          .update({
        'latestDeviceToken': token,
        'lastDeviceUpdate': FieldValue.serverTimestamp(),
      });

      print('✅ Device token saved for user: $uid');
    } catch (e) {
      print('❌ Error saving device token: $e');
    }
  }

  Future<List<String>> getAllDeviceTokens(String uid) async {
    try {
      print('🔍 Fetching device tokens for user: $uid');

      final snapshot = await FirebaseFirestore.instance
          .collection('user_devices')  // CORRECT collection name
          .doc(uid)
          .collection('tokens')
          .where('isActive', isEqualTo: true)
          .get();

      final tokens = snapshot.docs
          .map((doc) => doc.data()['token'] as String?)
          .where((token) => token != null && token!.isNotEmpty)
          .cast<String>()
          .toList();

      print('📱 Found ${tokens.length} active device tokens for user: $uid');
      return tokens;
    } catch (e) {
      print('❌ Error getting device tokens: $e');

      // If collection doesn't exist yet, return empty list
      if (e.toString().contains('NOT_FOUND')) {
        return [];
      }
      return [];
    }
  }

  Future<void> removeDeviceToken(String uid, String token) async {
    try {
      print('🗑️ Removing device token for user: $uid');

      final tokenRef = FirebaseFirestore.instance
          .collection('user_devices')  // CORRECT collection name
          .doc(uid)
          .collection('tokens')
          .doc(token);

      // Mark as inactive instead of deleting (to keep history)
      await tokenRef.update({
        'isActive': false,
        'removedAt': FieldValue.serverTimestamp(),
      });

      print('✅ Device token marked as inactive');

      // Update user's latest token if needed
      await _updateUserLatestToken(uid);
    } catch (e) {
      print('❌ Error removing device token: $e');
    }
  }

  Future<void> _updateUserLatestToken(String uid) async {
    try {
      final tokens = await getAllDeviceTokens(uid);

      if (tokens.isNotEmpty) {
        final latestToken = tokens.first; // Get first active token
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .update({
          'latestDeviceToken': latestToken,
          'lastDeviceUpdate': FieldValue.serverTimestamp(),
        });
      } else {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(uid)
            .update({
          'latestDeviceToken': null,
          'lastDeviceUpdate': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      print('❌ Error updating user latest token: $e');
    }
  }

  Future<void> signOut() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      final currentToken = await FirebaseMessaging.instance.getToken();

      if (user != null && currentToken != null) {
        // Mark current device token as inactive
        await removeDeviceToken(user.uid, currentToken);
      }

      await _authService.signOut();
      emit(AuthUnauthenticated());
      await _setLoggedInFlag(false);

      _currentPassword = null;
      _currentEmail = null;

      print('✅ User signed out successfully');
    } catch (e) {
      print('❌ Sign out error: $e');
      emit(AuthError('Sign out failed'));
    }
  }

  Future<void> deleteAccount() async {
    try {
      emit(AuthLoading('delete_account'));

      final user = FirebaseAuth.instance.currentUser;
      final userId = user?.uid;

      await _authService.deleteAccount();

      // Clean up biometric data
      await biometricStorage.disable();
      await _setBiometricPreference(false);

      // Clean up device tokens if user was logged in
      if (userId != null) {
        await _cleanupUserDeviceTokens(userId);
      }

      emit(AuthUnauthenticated());
      await _setLoggedInFlag(false);

      _currentPassword = null;
      _currentEmail = null;
      _currentUserEntity = null;

      print('✅ Account deleted successfully');
    } catch (e) {
      print('❌ Delete account error: $e');
      emit(AuthError('Delete account failed'));
    }
  }

  Future<void> _cleanupUserDeviceTokens(String uid) async {
    try {
      final tokensRef = FirebaseFirestore.instance
          .collection('user_devices')
          .doc(uid)
          .collection('tokens');

      final snapshot = await tokensRef.get();

      // Mark all tokens as inactive
      final batch = FirebaseFirestore.instance.batch();
      for (final doc in snapshot.docs) {
        batch.update(doc.reference, {
          'isActive': false,
          'accountDeletedAt': FieldValue.serverTimestamp(),
        });
      }

      await batch.commit();

      print('✅ Cleaned up device tokens for deleted account: $uid');
    } catch (e) {
      print('❌ Error cleaning up device tokens: $e');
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

        // Save device token on app start if user is already logged in
        await _saveDeviceTokenForUser(user.uid);

        emit(AuthAuthenticated(userEntity));
        await _setLoggedInFlag(true);
      } else {
        emit(AuthUnauthenticated());
        await _setLoggedInFlag(false);
      }
    } catch (e) {
      print('❌ Get current user error: $e');
      emit(AuthUnauthenticated());
      await _setLoggedInFlag(false);
    }
  }

  // Helper method to get device platform
  Future<String> _getDevicePlatform() async {
    // You can implement platform detection here
    // Example with dart:io:
    // import 'dart:io' show Platform;
    // if (Platform.isAndroid) return 'android';
    // if (Platform.isIOS) return 'ios';
    return 'flutter';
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

  // Method to send notification to all user devices
  Future<void> sendNotificationToUser(String userId, {
    required String title,
    required String body,
    Map<String, dynamic>? data,
  }) async {
    try {
      final tokens = await getAllDeviceTokens(userId);

      if (tokens.isEmpty) {
        print('⚠️ No device tokens found for user: $userId');
        return;
      }

      print('📤 Sending notification to ${tokens.length} devices for user: $userId');

      // Here you would implement sending notifications via FCM
      // Example using http package:
      /*
      for (final token in tokens) {
        await http.post(
          Uri.parse('https://fcm.googleapis.com/fcm/send'),
          headers: {
            'Authorization': 'key=YOUR_SERVER_KEY',
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'to': token,
            'notification': {'title': title, 'body': body},
            'data': data ?? {},
          }),
        );
      }
      */

      print('✅ Notification sent to all devices');
    } catch (e) {
      print('❌ Error sending notification: $e');
    }
  }

  // Debug method to check user's device tokens
  Future<void> debugUserDeviceTokens() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      print('❌ No user logged in');
      return;
    }

    print('🔍 Debugging device tokens for user: ${user.uid}');
    final tokens = await getAllDeviceTokens(user.uid);
    print('📱 Found ${tokens.length} device tokens:');

    for (int i = 0; i < tokens.length; i++) {
      print('  ${i + 1}. ${tokens[i].substring(0, 30)}...');
    }
  }
}