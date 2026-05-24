// lib/features/auth/data/repositories/auth_repository_impl.dart

import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthLocalDataSource _dataSource;

  AuthRepositoryImpl(this._dataSource);

  @override
  Future<Result<UserEntity>> login({
    required String email,
    required String password,
  }) async {
    try {
      final user = await _dataSource.login(email: email, password: password);
      return Ok(user);
    } on InvalidCredentialsException {
      return const Err(InvalidCredentialsFailure());
    } on Exception {
      return const Err(AuthFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Result<UserEntity>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final user = await _dataSource.register(
        name: name,
        email: email,
        password: password,
      );
      return Ok(user);
    } on EmailAlreadyExistsException {
      return const Err(EmailAlreadyExistsFailure());
    } on Exception {
      return const Err(AuthFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _dataSource.logout();
      return const Ok(null);
    } on Exception {
      return const Err(AuthFailure('An unexpected error occurred.'));
    }
  }

  @override
  Future<Result<UserEntity>> getCurrentUser() async {
    try {
      final user = await _dataSource.getCurrentUser();
      return Ok(user);
    } on NotAuthenticatedException {
      return const Err(NotAuthenticatedFailure());
    } on Exception {
      return const Err(AuthFailure('An unexpected error occurred.'));
    }
  }
}
