// lib/features/cart/domain/usecases/get_cart_items_usecase.dart

import '../../../../core/result/result.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/cart_item_entity.dart';
import '../repositories/cart_repository.dart';

class GetCartItemsUseCase extends UseCase<List<CartItemEntity>, NoParams> {
  final CartRepository _repository;

  GetCartItemsUseCase(this._repository);

  @override
  Future<Result<List<CartItemEntity>>> call(NoParams params) {
    return _repository.getCartItems();
  }
}
