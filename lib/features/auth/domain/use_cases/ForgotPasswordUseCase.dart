

import 'package:dartz/dartz.dart';

import '../../../../core/errors/Failure.dart';
import '../repositories/AuthRepositoryInterface.dart';

class ForgotPasswordParams {
  final String email;

  ForgotPasswordParams({required this.email});
}

class ForgotPasswordUseCase {
  final AuthRepositoryInterface repository;

  ForgotPasswordUseCase(this.repository);

  Future<Either<Failure, void>> call(ForgotPasswordParams params) async {
    // Implementation for password reset
    // You'll need to add this method to the repository interface first
    return Right(null); // Placeholder
  }
}