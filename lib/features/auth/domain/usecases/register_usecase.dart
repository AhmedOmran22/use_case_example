// lib/features/auth/domain/usecases/register_usecase.dart

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/validations.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase extends UseCase<UserEntity, RegisterParams> {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  @override
  Future<Either<Failure, UserEntity>> call(RegisterParams params) async {
    final nameResult = Validations.validateName(params.name);
    if (nameResult.isLeft()) {
      return Left(nameResult.fold((f) => f, (_) => const ValidationFailure('')));
    }
    final validName = nameResult.fold((_) => '', (n) => n);

    final emailResult = Validations.validateEmail(params.email);
    if (emailResult.isLeft()) {
      return Left(
        emailResult.fold((f) => f, (_) => const ValidationFailure('')),
      );
    }
    final validEmail = emailResult.fold((_) => '', (e) => e);

    final passwordResult = Validations.validatePassword(params.password);
    if (passwordResult.isLeft()) {
      return Left(
        passwordResult.fold((f) => f, (_) => const ValidationFailure('')),
      );
    }

    if (params.password != params.confirmPassword) {
      return const Left(ValidationFailure('Passwords do not match.'));
    }

    return _repository.register(
      name: validName,
      email: validEmail,
      password: params.password,
    );
  }
}

class RegisterParams extends Equatable {
  final String name;
  final String email;
  final String password;
  final String confirmPassword;

  const RegisterParams({
    required this.name,
    required this.email,
    required this.password,
    required this.confirmPassword,
  });

  @override
  List<Object?> get props => [name, email, password, confirmPassword];
}
