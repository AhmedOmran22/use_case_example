// lib/features/auth/domain/usecases/get_current_user_usecase.dart

import '../../../../core/result/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/user_entity.dart';
import '../repositories/auth_repository.dart';

class GetCurrentUserUseCase extends UseCase<UserEntity, NoParams> {
  final AuthRepository _repository;

  GetCurrentUserUseCase(this._repository);

  @override
  Future<Result<UserEntity>> call(NoParams params) {
    return _repository.getCurrentUser();
  }
}
