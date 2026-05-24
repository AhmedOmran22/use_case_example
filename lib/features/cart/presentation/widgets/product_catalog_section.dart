// lib/features/cart/presentation/widgets/product_catalog_section.dart

import 'package:flutter/material.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/product_entity.dart';

class ProductCatalogSection extends StatelessWidget {
  final List<ProductEntity> products;
  final List<CartItemEntity> cartItems;
  final void Function(String productId) onAddToCart;

  const ProductCatalogSection({
    super.key,
    required this.products,
    required this.cartItems,
    required this.onAddToCart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Browse Products',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        ListView.separated(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: products.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final product = products[index];
            final inCart = cartItems.any((i) => i.product.id == product.id);
            return _ProductCard(
              product: product,
              inCart: inCart,
              onAdd: () => onAddToCart(product.id),
            );
          },
        ),
      ],
    );
  }
}

class _ProductCard extends StatelessWidget {
  final ProductEntity product;
  final bool inCart;
  final VoidCallback onAdd;

  const _ProductCard({
    required this.product,
    required this.inCart,
    required this.onAdd,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _ProductEmoji(emoji: product.imageEmoji),
            const SizedBox(width: 12),
            Expanded(child: _ProductInfo(product: product, theme: theme)),
            _AddToCartButton(inCart: inCart, onAdd: onAdd),
          ],
        ),
      ),
    );
  }
}

class _ProductEmoji extends StatelessWidget {
  final String emoji;

  const _ProductEmoji({required this.emoji});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        color: theme.colorScheme.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 24)),
      ),
    );
  }
}

class _ProductInfo extends StatelessWidget {
  final ProductEntity product;
  final ThemeData theme;

  const _ProductInfo({required this.product, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.name,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 2),
        Text(
          product.category,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '\$${product.price.toStringAsFixed(2)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _AddToCartButton extends StatelessWidget {
  final bool inCart;
  final VoidCallback onAdd;

  const _AddToCartButton({required this.inCart, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (inCart) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: theme.colorScheme.primaryContainer,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.check,
                size: 14, color: theme.colorScheme.onPrimaryContainer),
            const SizedBox(width: 4),
            Text(
              'Added',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onPrimaryContainer,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    return IconButton.filled(
      icon: const Icon(Icons.add_shopping_cart, size: 20),
      tooltip: 'Add to cart',
      onPressed: onAdd,
      style: IconButton.styleFrom(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}
