import 'package:dartz/dartz.dart';

import '../../../../core/entities/UserEntity.dart';
import '../../../../core/errors/Failure.dart';
import '../repositories/AuthRepositoryInterface.dart';

class LoginParams {
  final String email;
  final String password;

  LoginParams({
    required this.email,
    required this.password,
  });
}

class LoginUseCase {
  final AuthRepositoryInterface repository;

  LoginUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    return await repository.login(
      email: params.email,
      password: params.password,
    );
  }
}