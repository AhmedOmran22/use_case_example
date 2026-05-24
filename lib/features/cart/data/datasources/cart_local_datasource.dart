// lib/features/cart/data/datasources/cart_local_datasource.dart

import '../models/cart_item_model.dart';
import '../models/coupon_model.dart';
import '../models/product_model.dart';

// ─── Exception types ──────────────────────────────────────────────────────────

class ProductNotFoundException implements Exception {
  const ProductNotFoundException();
}

class ItemNotInCartException implements Exception {
  const ItemNotInCartException();
}

class InvalidCouponException implements Exception {
  const InvalidCouponException();
}

// ─── Contract ─────────────────────────────────────────────────────────────────

abstract class CartLocalDataSource {
  Future<List<ProductModel>> getAvailableProducts();
  Future<List<CartItemModel>> getCartItems();
  Future<void> addItem({required String productId, required int quantity});
  Future<void> removeItem(String productId);
  Future<CouponModel> validateCoupon(String code);
}

// ─── Implementation ───────────────────────────────────────────────────────────

class CartLocalDataSourceImpl implements CartLocalDataSource {
  final List<CartItemModel> _cart = [];

  static final List<ProductModel> _catalog = [
    const ProductModel(
      id: 'prod_001',
      name: 'iPhone 15 Pro',
      description: '6.1" Super Retina XDR display, A17 Pro chip, titanium design',
      price: 999.99,
      category: 'Smartphones',
      imageEmoji: '📱',
    ),
    const ProductModel(
      id: 'prod_002',
      name: 'MacBook Air M2',
      description: '13.6" Liquid Retina display, Apple M2 chip, 8GB RAM, 256GB SSD',
      price: 1199.99,
      category: 'Laptops',
      imageEmoji: '💻',
    ),
    const ProductModel(
      id: 'prod_003',
      name: 'AirPods Pro 2nd Gen',
      description: 'Active Noise Cancellation, Transparency mode, Adaptive Audio',
      price: 249.99,
      category: 'Audio',
      imageEmoji: '🎧',
    ),
    const ProductModel(
      id: 'prod_004',
      name: 'iPad mini 6th Gen',
      description: '8.3" Liquid Retina display, A15 Bionic chip, USB-C, 5G ready',
      price: 499.99,
      category: 'Tablets',
      imageEmoji: '📲',
    ),
    const ProductModel(
      id: 'prod_005',
      name: 'Apple Watch Series 9',
      description: 'Always-On Retina display, S9 chip, advanced health sensors',
      price: 399.99,
      category: 'Wearables',
      imageEmoji: '⌚',
    ),
    const ProductModel(
      id: 'prod_006',
      name: 'Samsung Galaxy S24',
      description: '6.2" Dynamic AMOLED 2X, Snapdragon 8 Gen 3, 50MP camera',
      price: 799.99,
      category: 'Smartphones',
      imageEmoji: '📱',
    ),
    const ProductModel(
      id: 'prod_007',
      name: 'Sony WH-1000XM5',
      description: 'Industry-leading noise canceling, 30-hour battery life',
      price: 349.99,
      category: 'Audio',
      imageEmoji: '🎵',
    ),
    const ProductModel(
      id: 'prod_008',
      name: 'Bose QuietComfort 45',
      description: 'World-class noise cancellation, high-fidelity audio, 24hr battery',
      price: 279.99,
      category: 'Audio',
      imageEmoji: '🎶',
    ),
  ];

  static final Map<String, CouponModel> _coupons = {
    'SAVE20': const CouponModel(
      code: 'SAVE20',
      discountPercentage: 20,
      description: '20% off your order',
    ),
    'SUMMER30': const CouponModel(
      code: 'SUMMER30',
      discountPercentage: 30,
      description: '30% summer sale discount',
    ),
    'VIP50': const CouponModel(
      code: 'VIP50',
      discountPercentage: 50,
      description: 'Exclusive 50% VIP discount',
    ),
    'FIRST15': const CouponModel(
      code: 'FIRST15',
      discountPercentage: 15,
      description: '15% off your first order',
    ),
  };

  @override
  Future<List<ProductModel>> getAvailableProducts() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return List.unmodifiable(_catalog);
  }

  @override
  Future<List<CartItemModel>> getCartItems() async {
    await Future.delayed(const Duration(milliseconds: 200));
    return List.unmodifiable(_cart);
  }

  @override
  Future<void> addItem({
    required String productId,
    required int quantity,
  }) async {
    await Future.delayed(const Duration(milliseconds: 250));

    final product = _catalog.where((p) => p.id == productId).firstOrNull;
    if (product == null) throw const ProductNotFoundException();

    final existingIndex =
        _cart.indexWhere((item) => item.product.id == productId);

    if (existingIndex >= 0) {
      final existing = _cart[existingIndex];
      _cart[existingIndex] = CartItemModel(
        product: product,
        quantity: existing.quantity + quantity,
      );
    } else {
      _cart.add(CartItemModel(product: product, quantity: quantity));
    }
  }

  @override
  Future<void> removeItem(String productId) async {
    await Future.delayed(const Duration(milliseconds: 200));

    final index = _cart.indexWhere((item) => item.product.id == productId);
    if (index < 0) throw const ItemNotInCartException();

    _cart.removeAt(index);
  }

  @override
  Future<CouponModel> validateCoupon(String code) async {
    await Future.delayed(const Duration(milliseconds: 400));

    final coupon = _coupons[code.toUpperCase()];
    if (coupon == null) throw const InvalidCouponException();

    return coupon;
  }
}
