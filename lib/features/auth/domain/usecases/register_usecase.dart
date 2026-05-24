// lib/features/auth/domain/usecases/register_usecase.dart

import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/validations.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class RegisterUseCase extends UseCase<UserEntity, RegisterParams> {
  final AuthRepository _repository;

  RegisterUseCase(this._repository);

  @override
  Future<Result<UserEntity>> call(RegisterParams params) async {
    final nameResult = Validations.validateName(params.name);
    if (nameResult case Err(:final failure)) return Err(failure);
    final validName = (nameResult as Ok<String>).value;

    final emailResult = Validations.validateEmail(params.email);
    if (emailResult case Err(:final failure)) return Err(failure);
    final validEmail = (emailResult as Ok<String>).value;

    final passwordResult = Validations.validatePassword(params.password);
    if (passwordResult case Err(:final failure)) return Err(failure);

    if (params.password != params.confirmPassword) {
      return const Err(ValidationFailure('Passwords do not match.'));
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
