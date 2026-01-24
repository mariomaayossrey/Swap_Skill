
import 'package:dartz/dartz.dart';

import '../../../../core/errors/Failure.dart';
import '../repositories/AuthRepositoryInterface.dart';

class RegisterParams {
  final String email;
  final String password;
  final String name;

  RegisterParams({
    required this.email,
    required this.password,
    required this.name,
  });
}

class RegisterUseCase {
  final AuthRepositoryInterface repository;

  RegisterUseCase(this.repository);

  Future<Either<Failure, String>> call(RegisterParams params) async {
    return await repository.register(
      email: params.email,
      password: params.password,
      name: params.name,
    );
  }
}