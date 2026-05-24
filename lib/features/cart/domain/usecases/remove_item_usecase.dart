// lib/features/cart/domain/usecases/remove_item_usecase.dart

import 'package:equatable/equatable.dart';
import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/cart_repository.dart';

class RemoveItemUseCase extends UseCase<Unit, RemoveItemParams> {
  final CartRepository _repository;

  RemoveItemUseCase(this._repository);

  @override
  Future<Either<Failure, Unit>> call(RemoveItemParams params) {
    return _repository.removeItem(params.productId);
  }
}

class RemoveItemParams extends Equatable {
  final String productId;

  const RemoveItemParams(this.productId);

  @override
  List<Object?> get props => [productId];
}
