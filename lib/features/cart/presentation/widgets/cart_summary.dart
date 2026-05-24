// lib/features/cart/presentation/widgets/cart_summary.dart

import 'package:flutter/material.dart';
import '../../domain/entities/cart_item_entity.dart';
import '../../domain/entities/price_breakdown_entity.dart';

class CartSummary extends StatelessWidget {
  final List<CartItemEntity> items;
  final PriceBreakdownEntity? priceBreakdown;

  const CartSummary({
    super.key,
    required this.items,
    this.priceBreakdown,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtotal = items.fold(0.0, (s, i) => s + i.subtotal);
    final breakdown = priceBreakdown;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          _SummaryRow(
            label: 'Subtotal (${items.length} item${items.length == 1 ? '' : 's'})',
            value: '\$${subtotal.toStringAsFixed(2)}',
          ),
          if (breakdown != null && breakdown.hasDiscount) ...[
            const SizedBox(height: 8),
            _SummaryRow(
              label: 'Discount (${breakdown.discountPercentage.toStringAsFixed(0)}%)',
              value: '− \$${breakdown.discountAmount.toStringAsFixed(2)}',
              valueColor: theme.colorScheme.tertiary,
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1),
          ),
          _SummaryRow(
            label: 'Total',
            value: '\$${(breakdown?.finalPrice ?? subtotal).toStringAsFixed(2)}',
            isTotal: true,
          ),
          if (breakdown != null && breakdown.hasDiscount) ...[
            const SizedBox(height: 10),
            _SavingsBadge(amount: breakdown.discountAmount),
          ],
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;
  final bool isTotal;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.isTotal = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = isTotal
        ? theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)
        : theme.textTheme.bodyMedium;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: style),
        Text(
          value,
          style: style?.copyWith(
            color: valueColor ??
                (isTotal ? theme.colorScheme.primary : null),
          ),
        ),
      ],
    );
  }
}

class _SavingsBadge extends StatelessWidget {
  final double amount;

  const _SavingsBadge({required this.amount});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.tertiaryContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.savings_outlined,
              size: 16, color: theme.colorScheme.onTertiaryContainer),
          const SizedBox(width: 6),
          Text(
            'You\'re saving \$${amount.toStringAsFixed(2)}!',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onTertiaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}
