// lib/features/cart/presentation/widgets/coupon_input_section.dart

import 'package:flutter/material.dart';
import '../../domain/entities/coupon_entity.dart';

class CouponInputSection extends StatefulWidget {
  final CouponEntity? appliedCoupon;
  final String? errorMessage;
  final void Function(String code) onApply;
  final VoidCallback onRemove;

  const CouponInputSection({
    super.key,
    required this.appliedCoupon,
    required this.errorMessage,
    required this.onApply,
    required this.onRemove,
  });

  @override
  State<CouponInputSection> createState() => _CouponInputSectionState();
}

class _CouponInputSectionState extends State<CouponInputSection> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Discount Coupon',
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        if (widget.appliedCoupon != null)
          _AppliedCouponBadge(
            coupon: widget.appliedCoupon!,
            onRemove: widget.onRemove,
          )
        else
          _CouponInputRow(
            controller: _controller,
            onApply: () {
              final code = _controller.text.trim();
              if (code.isNotEmpty) {
                widget.onApply(code);
                _controller.clear();
              }
            },
          ),
        if (widget.errorMessage != null) ...[
          const SizedBox(height: 8),
          _CouponErrorMessage(message: widget.errorMessage!),
        ],
        const SizedBox(height: 6),
        _CouponHint(),
      ],
    );
  }
}

class _CouponInputRow extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onApply;

  const _CouponInputRow({required this.controller, required this.onApply});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: controller,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              hintText: 'e.g. SAVE20',
              hintStyle: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              prefixIcon:
                  const Icon(Icons.discount_outlined),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: theme.colorScheme.outline),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              filled: true,
              fillColor: theme.colorScheme.surfaceContainerLowest,
            ),
            onSubmitted: (_) => onApply(),
          ),
        ),
        const SizedBox(width: 10),
        FilledButton(
          onPressed: onApply,
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

class _AppliedCouponBadge extends StatelessWidget {
  final CouponEntity coupon;
  final VoidCallback onRemove;

  const _AppliedCouponBadge({required this.coupon, required this.onRemove});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.check_circle,
              color: theme.colorScheme.primary, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  coupon.code,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
                Text(
                  coupon.description,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(Icons.close,
                size: 18, color: theme.colorScheme.onPrimaryContainer),
            tooltip: 'Remove coupon',
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _CouponErrorMessage extends StatelessWidget {
  final String message;

  const _CouponErrorMessage({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline,
              size: 16, color: theme.colorScheme.onErrorContainer),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CouponHint extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      'Try: SAVE20 · SUMMER30 · VIP50 · FIRST15  (cart must exceed \$500)',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
        fontStyle: FontStyle.italic,
      ),
    );
  }
}
