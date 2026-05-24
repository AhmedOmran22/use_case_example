// lib/features/auth/domain/usecases/login_usecase.dart

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/validations.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase extends UseCase<UserEntity, LoginParams> {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  @override
  Future<Either<Failure, UserEntity>> call(LoginParams params) async {
    final emailResult = Validations.validateEmail(params.email);
    if (emailResult.isLeft()) {
      return Left(emailResult.fold((f) => f, (_) => const ValidationFailure('')));
    }
    final validEmail = emailResult.fold((_) => '', (e) => e);

    final passwordResult = Validations.validatePassword(params.password);
    if (passwordResult.isLeft()) {
      return Left(
        passwordResult.fold((f) => f, (_) => const ValidationFailure('')),
      );
    }

    return _repository.login(email: validEmail, password: params.password);
  }
}

class LoginParams extends Equatable {
  final String email;
  final String password;

  const LoginParams({required this.email, required this.password});

  @override
  List<Object?> get props => [email, password];
}
