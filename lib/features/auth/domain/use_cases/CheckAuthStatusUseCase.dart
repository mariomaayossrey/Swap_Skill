
import 'package:dartz/dartz.dart';

import '../../../../core/entities/UserEntity.dart';
import '../../../../core/errors/Failure.dart';
import '../repositories/AuthRepositoryInterface.dart';

class CheckAuthStatusUseCase {
  final AuthRepositoryInterface repository;

  CheckAuthStatusUseCase(this.repository);

  Future<Either<Failure, UserEntity>> call() async {
    final result = await repository.getCurrentUser();

    return result.fold(
          (failure) => Left(failure),
          (user) {
        if (user == null) {
          return Left(AuthFailure('User not authenticated'));
        }
        return Right(user);
      },
    );
  }
}