// lib/features/auth/presentation/cubit/auth_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/get_current_user_usecase.dart';
import '../../domain/usecases/login_usecase.dart';
import '../../domain/usecases/logout_usecase.dart';
import '../../domain/usecases/register_usecase.dart';
import 'auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  final LoginUseCase _loginUseCase;
  final RegisterUseCase _registerUseCase;
  final LogoutUseCase _logoutUseCase;
  final GetCurrentUserUseCase _getCurrentUserUseCase;

  AuthCubit({
    required LoginUseCase loginUseCase,
    required RegisterUseCase registerUseCase,
    required LogoutUseCase logoutUseCase,
    required GetCurrentUserUseCase getCurrentUserUseCase,
  })  : _loginUseCase = loginUseCase,
        _registerUseCase = registerUseCase,
        _logoutUseCase = logoutUseCase,
        _getCurrentUserUseCase = getCurrentUserUseCase,
        super(const AuthInitial());

  Future<void> login({required String email, required String password}) async {
    emit(const AuthLoading());
    final result = await _loginUseCase(
      LoginParams(email: email, password: password),
    );
    switch (result) {
      case Ok(:final value):
        emit(AuthAuthenticated(value));
      case Err(:final failure):
        emit(AuthFailureState(failure.message));
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    emit(const AuthLoading());
    final result = await _registerUseCase(
      RegisterParams(
        name: name,
        email: email,
        password: password,
        confirmPassword: confirmPassword,
      ),
    );
    switch (result) {
      case Ok(:final value):
        emit(AuthAuthenticated(value));
      case Err(:final failure):
        emit(AuthFailureState(failure.message));
    }
  }

  Future<void> logout() async {
    emit(const AuthLoading());
    final result = await _logoutUseCase(const NoParams());
    switch (result) {
      case Ok():
        emit(const AuthUnauthenticated());
      case Err(:final failure):
        emit(AuthFailureState(failure.message));
    }
  }

  Future<void> checkAuthStatus() async {
    final result = await _getCurrentUserUseCase(const NoParams());
    switch (result) {
      case Ok(:final value):
        emit(AuthAuthenticated(value));
      case Err():
        emit(const AuthUnauthenticated());
    }
  }
}
