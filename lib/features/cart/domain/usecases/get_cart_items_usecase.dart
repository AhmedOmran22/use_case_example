// lib/features/cart/domain/usecases/get_cart_items_usecase.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/cart_item_entity.dart';
import '../repositories/cart_repository.dart';

class GetCartItemsUseCase extends UseCase<List<CartItemEntity>, NoParams> {
  final CartRepository _repository;

  GetCartItemsUseCase(this._repository);

  @override
  Future<Either<Failure, List<CartItemEntity>>> call(NoParams params) {
    return _repository.getCartItems();
  }
}
