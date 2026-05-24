// lib/features/cart/presentation/widgets/cart_item_card.dart

import 'package:flutter/material.dart';
import '../../domain/entities/cart_item_entity.dart';

class CartItemCard extends StatelessWidget {
  final CartItemEntity item;
  final VoidCallback onRemove;

  const CartItemCard({
    super.key,
    required this.item,
    required this.onRemove,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            _ProductEmoji(emoji: item.product.imageEmoji),
            const SizedBox(width: 12),
            Expanded(child: _ItemDetails(item: item, theme: theme)),
            _RemoveButton(onRemove: onRemove, theme: theme),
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
      width: 52,
      height: 52,
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(emoji, style: const TextStyle(fontSize: 26)),
      ),
    );
  }
}

class _ItemDetails extends StatelessWidget {
  final CartItemEntity item;
  final ThemeData theme;

  const _ItemDetails({required this.item, required this.theme});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          item.product.name,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        const SizedBox(height: 4),
        Text(
          '\$${item.product.price.toStringAsFixed(2)} × ${item.quantity}',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '\$${item.subtotal.toStringAsFixed(2)}',
          style: theme.textTheme.bodyMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.primary,
          ),
        ),
      ],
    );
  }
}

class _RemoveButton extends StatelessWidget {
  final VoidCallback onRemove;
  final ThemeData theme;

  const _RemoveButton({required this.onRemove, required this.theme});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(Icons.delete_outline, color: theme.colorScheme.error),
      tooltip: 'Remove item',
      onPressed: onRemove,
    );
  }
}
