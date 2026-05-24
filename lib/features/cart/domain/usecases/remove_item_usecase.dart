// lib/features/cart/domain/usecases/remove_item_usecase.dart

import 'package:equatable/equatable.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/cart_repository.dart';

class RemoveItemUseCase extends UseCase<void, RemoveItemParams> {
  final CartRepository _repository;

  RemoveItemUseCase(this._repository);

  @override
  Future<Result<void>> call(RemoveItemParams params) {
    return _repository.removeItem(params.productId);
  }
}

class RemoveItemParams extends Equatable {
  final String productId;

  const RemoveItemParams(this.productId);

  @override
  List<Object?> get props => [productId];
}
