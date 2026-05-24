// lib/features/cart/presentation/cubit/cart_cubit.dart

import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/usecases/usecase.dart';
import '../../domain/usecases/add_item_usecase.dart';
import '../../domain/usecases/apply_coupon_usecase.dart';
import '../../domain/usecases/calculate_final_price_usecase.dart';
import '../../domain/usecases/get_available_products_usecase.dart';
import '../../domain/usecases/get_cart_items_usecase.dart';
import '../../domain/usecases/remove_item_usecase.dart';
import 'cart_state.dart';

class CartCubit extends Cubit<CartState> {
  final GetAvailableProductsUseCase _getAvailableProductsUseCase;
  final GetCartItemsUseCase _getCartItemsUseCase;
  final AddItemUseCase _addItemUseCase;
  final RemoveItemUseCase _removeItemUseCase;
  final ApplyCouponUseCase _applyCouponUseCase;
  final CalculateFinalPriceUseCase _calculateFinalPriceUseCase;

  CartCubit({
    required GetAvailableProductsUseCase getAvailableProductsUseCase,
    required GetCartItemsUseCase getCartItemsUseCase,
    required AddItemUseCase addItemUseCase,
    required RemoveItemUseCase removeItemUseCase,
    required ApplyCouponUseCase applyCouponUseCase,
    required CalculateFinalPriceUseCase calculateFinalPriceUseCase,
  }) : _getAvailableProductsUseCase = getAvailableProductsUseCase,
       _getCartItemsUseCase = getCartItemsUseCase,
       _addItemUseCase = addItemUseCase,
       _removeItemUseCase = removeItemUseCase,
       _applyCouponUseCase = applyCouponUseCase,
       _calculateFinalPriceUseCase = calculateFinalPriceUseCase,
       super(const CartInitial());

  Future<void> loadCart() async {
    emit(const CartLoading());

    final productsResult = await _getAvailableProductsUseCase(const NoParams());
    final itemsResult = await _getCartItemsUseCase(const NoParams());

    productsResult.fold(
      (failure) => emit(CartError(failure.message)),
      (products) => itemsResult.fold(
        (failure) => emit(CartError(failure.message)),
        (items) => emit(CartLoaded(availableProducts: products, items: items)),
      ),
    );
  }

  Future<void> addItem(String productId) async {
    final current = state;
    if (current is! CartLoaded) return;

    final result = await _addItemUseCase(AddItemParams(productId: productId));
    result.fold(
      (failure) => emit(current.copyWith(couponError: failure.message)),
      (_) => _refreshItems(current),
    );
  }

  Future<void> removeItem(String productId) async {
    final current = state;
    if (current is! CartLoaded) return;

    final result = await _removeItemUseCase(RemoveItemParams(productId));
    result.fold(
      (failure) => emit(current.copyWith(couponError: failure.message)),
      (_) => _refreshItems(current, revalidateCoupon: true),
    );
  }

  Future<void> applyCoupon(String code) async {
    final current = state;
    if (current is! CartLoaded) return;

    final subtotal = _subtotal(current);

    final result = await _applyCouponUseCase(
      ApplyCouponParams(
        code: code,
        cartSubtotal: subtotal,
        alreadyHasCoupon: current.hasCoupon,
      ),
    );

    result.fold((failure) => emit(current.copyWith(couponError: failure.message)), (
      coupon,
    ) {
      final breakdown = _calculateFinalPriceUseCase(
        CalculatePriceParams(items: current.items, coupon: coupon),
      );
      breakdown.fold(
        (f) => emit(current.copyWith(couponError: f.message)),
        (price) => emit(
          current.copyWith(
            appliedCoupon: coupon,
            priceBreakdown: price,
            clearCouponError: true,
          ),
        ),
      );
    });
  }

  void removeCoupon() {
    final current = state;
    if (current is! CartLoaded) return;

    final breakdown = _calculateFinalPriceUseCase(
      CalculatePriceParams(items: current.items),
    );

    breakdown.fold(
      (_) => emit(current.copyWith(clearCoupon: true, clearPriceBreakdown: true)),
      (price) => emit(
        current.copyWith(
          clearCoupon: true,
          priceBreakdown: price,
          clearCouponError: true,
        ),
      ),
    );
  }

  // ─── Private helpers ────────────────────────────────────────────────────────

  Future<void> _refreshItems(
    CartLoaded current, {
    bool revalidateCoupon = false,
  }) async {
    final result = await _getCartItemsUseCase(const NoParams());
    result.fold((failure) => emit(CartError(failure.message)), (items) {
      final newSubtotal = items.fold(0.0, (s, i) => s + i.subtotal);
      final couponStillValid =
          !revalidateCoupon || (current.hasCoupon && newSubtotal >= 500.0);

      final appliedCoupon = couponStillValid ? current.appliedCoupon : null;

      final breakdown = items.isNotEmpty
          ? _calculateFinalPriceUseCase(
              CalculatePriceParams(items: items, coupon: appliedCoupon),
            ).fold((_) => null, (p) => p)
          : null;

      emit(
        current.copyWith(
          items: items,
          appliedCoupon: appliedCoupon,
          clearCoupon: !couponStillValid,
          priceBreakdown: breakdown,
          clearPriceBreakdown: breakdown == null,
          clearCouponError: true,
        ),
      );
    });
  }

  double _subtotal(CartLoaded state) =>
      state.items.fold(0.0, (s, i) => s + i.subtotal);
}
