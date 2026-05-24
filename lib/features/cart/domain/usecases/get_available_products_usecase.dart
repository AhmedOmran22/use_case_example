// lib/features/cart/domain/usecases/get_available_products_usecase.dart

import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/failures.dart';
import '../../../../core/usecases/usecase.dart';
import '../entities/product_entity.dart';
import '../repositories/cart_repository.dart';

class GetAvailableProductsUseCase extends UseCase<List<ProductEntity>, NoParams> {
  final CartRepository _repository;

  GetAvailableProductsUseCase(this._repository);

  @override
  Future<Either<Failure, List<ProductEntity>>> call(NoParams params) {
    return _repository.getAvailableProducts();
  }
}
