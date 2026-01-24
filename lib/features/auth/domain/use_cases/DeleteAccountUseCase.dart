
import 'package:dartz/dartz.dart';

import '../../../../core/errors/Failure.dart';
import '../repositories/AuthRepositoryInterface.dart';

class DeleteAccountUseCase {
  final AuthRepositoryInterface repository;

  DeleteAccountUseCase(this.repository);

  Future<Either<Failure, void>> call() async {
    return await repository.deleteAccount();
  }
}