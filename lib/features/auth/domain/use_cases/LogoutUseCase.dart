

import 'package:dartz/dartz.dart';

import '../../../../core/errors/Failure.dart';
import '../repositories/AuthRepositoryInterface.dart';

class LogoutUseCase {
  final AuthRepositoryInterface repository;

  LogoutUseCase(this.repository);

  Future<Either<Failure, void>> call() async {
    return await repository.logout();
  }
}