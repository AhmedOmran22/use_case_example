// lib/features/cart/domain/usecases/add_item_usecase.dart

import 'package:equatable/equatable.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/result/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../repositories/cart_repository.dart';

class AddItemUseCase extends UseCase<void, AddItemParams> {
  final CartRepository _repository;

  AddItemUseCase(this._repository);

  @override
  Future<Result<void>> call(AddItemParams params) async {
    if (params.quantity <= 0) {
      return const Err(ValidationFailure('Quantity must be at least 1.'));
    }
    return _repository.addItem(
      productId: params.productId,
      quantity: params.quantity,
    );
  }
}

class AddItemParams extends Equatable {
  final String productId;
  final int quantity;

  const AddItemParams({required this.productId, this.quantity = 1});

  @override
  List<Object?> get props => [productId, quantity];
}
