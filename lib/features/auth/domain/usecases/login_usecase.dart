// lib/features/auth/domain/usecases/login_usecase.dart

import 'package:equatable/equatable.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../../../../core/utils/validations.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class LoginUseCase extends UseCase<UserEntity, LoginParams> {
  final AuthRepository _repository;

  LoginUseCase(this._repository);

  @override
  Future<Result<UserEntity>> call(LoginParams params) async {
    final emailResult = Validations.validateEmail(params.email);
    if (emailResult case Err(:final failure)) return Err(failure);
    final validEmail = (emailResult as Ok<String>).value;

    final passwordResult = Validations.validatePassword(params.password);
    if (passwordResult case Err(:final failure)) return Err(failure);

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
