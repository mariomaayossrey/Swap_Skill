import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import '../../../../core/entities/UserEntity.dart';
import '../../../../core/errors/Failure.dart';
import '../../../../core/services/firebase_auth_service.dart';
import '../../../../core/services/firebase_user_service.dart';
import '../../domain/repositories/AuthRepositoryInterface.dart';


class AuthRepositoryImpl implements AuthRepositoryInterface {
  final FirebaseAuthService _authService;
  final FirebaseUserService _userService;

  AuthRepositoryImpl({
    required FirebaseAuthService authService,
    required FirebaseUserService userService,
  })  : _authService = authService,
        _userService = userService;

  @override
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final User? user = await _authService.signInWithEmailAndPassword(
        email,
        password,
      );

      if (user == null) {
        return Left(AuthFailure('Sign in failed'));
      }

      if (!user.emailVerified) {
        await _authService.signOut();
        return Left(AuthFailure('Please verify your email before logging in'));
      }

      final userModel = await _userService.getUser(user.uid);

      if (userModel == null) {
        // Create new user if doesn't exist
        final newUser = UserEntity(
          id: user.uid,
          email: user.email ?? email,
          name: _getNameFromEmail(email),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          deviceToken: userModel!.deviceToken
        );

        await _userService.createUser(newUser);
        return Right(newUser);
      }

      return Right(userModel);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_getErrorMessage(e)));
    } catch (e) {
      return Left(AuthFailure('Unexpected error occurred'));
    }
  }

  @override
  Future<Either<Failure, String>> register({
    required String email,
    required String password,
    required String name,
  }) async {
    try {
      final User? user = await _authService.signUpWithEmailAndPassword(
        email,
        password,
      );

      if (user == null) {
        return Left(AuthFailure('Registration failed'));
      }

      await user.sendEmailVerification();

      final String? deviceToken = await FirebaseMessaging.instance.getToken();

      final userEntity = UserEntity(
        id: user.uid,
        email: email,
        name: name.isNotEmpty ? name : _getNameFromEmail(email),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        deviceToken: deviceToken!,
      );

      await _userService.createUser(userEntity);
      await _authService.signOut();

      return Right(email);
    } on FirebaseAuthException catch (e) {
      return Left(AuthFailure(_getErrorMessage(e)));
    } catch (e) {
      return Left(AuthFailure('Registration failed'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> loginWithGoogle() async {
    try {
      final User? user = await _authService.signInWithGoogle();

      if (user == null) {
        return Left(AuthFailure('Google sign in failed'));
      }

      final userModel = await _userService.getUser(user.uid);

      if (userModel == null) {
        final newUser = UserEntity(
          id: user.uid,
          email: user.email!,
          name: user.displayName ?? _getNameFromEmail(user.email!),
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          deviceToken: userModel!.deviceToken
        );

        await _userService.createUser(newUser);
        return Right(newUser);
      }

      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure('Google sign in failed'));
    }
  }

  @override
  Future<Either<Failure, void>> logout() async {
    try {
      await _authService.signOut();
      return Right(null);
    } catch (e) {
      return Left(AuthFailure('Sign out failed'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteAccount() async {
    try {
      await _authService.deleteAccount();
      return Right(null);
    } catch (e) {
      return Left(AuthFailure('Delete account failed'));
    }
  }

  @override
  Future<Either<Failure, UserEntity?>> getCurrentUser() async {
    try {
      final User? user = FirebaseAuth.instance.currentUser;

      if (user == null || !user.emailVerified) {
        return Right(null);
      }

      final userModel = await _userService.getUser(user.uid);
      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure('Failed to get current user'));
    }
  }

  @override
  Future<Either<Failure, UserEntity>> getUserById(String userId) async {
    try {
      final userModel = await _userService.getUser(userId);

      if (userModel == null) {
        return Left(AuthFailure('User not found'));
      }

      return Right(userModel);
    } catch (e) {
      return Left(AuthFailure('Failed to get user'));
    }
  }

  @override
  Future<Either<Failure, void>> updateUser(UserEntity user) async {
    try {
      await _userService.updateUser(user);
      return Right(null);
    } catch (e) {
      return Left(AuthFailure('Failed to update user'));
    }
  }

  @override
  Future<Either<Failure, void>> createUser(UserEntity user) async {
    try {
      await _userService.createUser(user);
      return Right(null);
    } catch (e) {
      return Left(AuthFailure('Failed to create user'));
    }
  }

  @override
  Future<Either<Failure, void>> sendEmailVerification() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user != null) {
        await user.sendEmailVerification();
        return Right(null);
      }
      return Left(AuthFailure('No user found'));
    } catch (e) {
      return Left(AuthFailure('Failed to send verification email'));
    }
  }

  @override
  Future<Either<Failure, bool>> checkEmailVerification() async {
    try {
      await FirebaseAuth.instance.currentUser?.reload();
      final user = FirebaseAuth.instance.currentUser;
      return Right(user?.emailVerified ?? false);
    } catch (e) {
      return Left(AuthFailure('Failed to check email verification'));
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