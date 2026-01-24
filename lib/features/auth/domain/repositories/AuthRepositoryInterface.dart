// lib/features/auth/domain/repositories/AuthRepositoryInterface.dart
import 'package:dartz/dartz.dart';

import '../../../../core/entities/UserEntity.dart';
import '../../../../core/errors/Failure.dart';

abstract class AuthRepositoryInterface {
  // Authentication
  Future<Either<Failure, UserEntity>> login({
    required String email,
    required String password,
  });

  Future<Either<Failure, String>> register({
    required String email,
    required String password,
    required String name,
  });

  Future<Either<Failure, UserEntity>> loginWithGoogle();

  Future<Either<Failure, void>> logout();

  Future<Either<Failure, void>> deleteAccount();

  // User Management
  Future<Either<Failure, UserEntity?>> getCurrentUser();

  Future<Either<Failure, UserEntity>> getUserById(String userId);

  Future<Either<Failure, void>> updateUser(UserEntity user);

  Future<Either<Failure, void>> createUser(UserEntity user);

  // Email Verification
  Future<Either<Failure, void>> sendEmailVerification();

  Future<Either<Failure, bool>> checkEmailVerification();
}