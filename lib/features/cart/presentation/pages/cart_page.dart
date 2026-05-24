// lib/features/cart/presentation/pages/cart_page.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/di/injection_container.dart';
import '../../../auth/presentation/cubit/auth_cubit.dart';
import '../../../auth/presentation/cubit/auth_state.dart';
import '../cubit/cart_cubit.dart';
import '../cubit/cart_state.dart';
import '../widgets/cart_item_card.dart';
import '../widgets/cart_summary.dart';
import '../widgets/coupon_input_section.dart';
import '../widgets/empty_cart_widget.dart';
import '../widgets/product_catalog_section.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => sl<CartCubit>(), child: const _CartView());
  }
}

class _CartView extends StatelessWidget {
  const _CartView();

  @override
  Widget build(BuildContext context) {
    final authState = context.watch<AuthCubit>().state;
    final userName = authState is AuthAuthenticated
        ? authState.user.name.split(' ').first
        : 'Guest';

    return Scaffold(
      appBar: _CartAppBar(userName: userName),
      body: BlocBuilder<CartCubit, CartState>(
        builder: (context, state) {
          return switch (state) {
            CartInitial() => _InitialLoader(),
            CartLoading() => const Center(child: CircularProgressIndicator()),
            CartError(:final message) => _ErrorBody(message: message),
            CartLoaded() => _LoadedBody(state: state),
          };
        },
      ),
    );
  }
}

// ─── App Bar ──────────────────────────────────────────────────────────────────

class _CartAppBar extends StatelessWidget implements PreferredSizeWidget {
  final String userName;

  const _CartAppBar({required this.userName});

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return AppBar(
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Hello, $userName 👋',
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            'Your Shopping Cart',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
      actions: [_LogoutButton(), const SizedBox(width: 8)],
    );
  }
}

class _LogoutButton extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.logout),
      tooltip: 'Sign out',
      onPressed: () async {
        final confirmed = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: const Text('Sign out'),
            content: const Text('Are you sure you want to sign out?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: const Text('Cancel'),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: const Text('Sign out'),
              ),
            ],
          ),
        );
        if (confirmed == true && context.mounted) {
          await context.read<AuthCubit>().logout();
          if (context.mounted) {
            Navigator.of(context).pushReplacementNamed('/login');
          }
        }
      },
    );
  }
}

// ─── Body states ──────────────────────────────────────────────────────────────

class _InitialLoader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    // Trigger load on first render via post-frame callback
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!context.mounted) return;
      context.read<CartCubit>().loadCart();
    });
    return const Center(child: CircularProgressIndicator());
  }
}

class _ErrorBody extends StatelessWidget {
  final String message;

  const _ErrorBody({required this.message});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.error_outline, size: 56, color: theme.colorScheme.error),
            const SizedBox(height: 16),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: () => context.read<CartCubit>().loadCart(),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _LoadedBody extends StatelessWidget {
  final CartLoaded state;

  const _LoadedBody({required this.state});

  @override
  Widget build(BuildContext context) {
    return _CartScaffoldBody(state: state);
  }
}

// ─── Main scrollable content ──────────────────────────────────────────────────

class _CartScaffoldBody extends StatelessWidget {
  final CartLoaded state;

  const _CartScaffoldBody({required this.state});

  @override
  Widget build(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          sliver: SliverToBoxAdapter(child: _CartItemsSection(state: state)),
        ),
        if (state.items.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            sliver: SliverToBoxAdapter(
              child: CouponInputSection(
                appliedCoupon: state.appliedCoupon,
                errorMessage: state.couponError,
                onApply: (code) => context.read<CartCubit>().applyCoupon(code),
                onRemove: () => context.read<CartCubit>().removeCoupon(),
              ),
            ),
          ),
        if (state.items.isNotEmpty)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
            sliver: SliverToBoxAdapter(
              child: CartSummary(
                items: state.items,
                priceBreakdown: state.priceBreakdown,
              ),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 0),
          sliver: SliverToBoxAdapter(
            child: ProductCatalogSection(
              products: state.availableProducts,
              cartItems: state.items,
              onAddToCart: (id) => context.read<CartCubit>().addItem(id),
            ),
          ),
        ),
        const SliverPadding(padding: EdgeInsets.only(bottom: 32)),
      ],
    );
  }
}

class _CartItemsSection extends StatelessWidget {
  final CartLoaded state;

  const _CartItemsSection({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (state.isEmpty) return const EmptyCartWidget();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Cart Items',
          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        ...state.items.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: CartItemCard(
              item: item,
              onRemove: () => context.read<CartCubit>().removeItem(item.product.id),
            ),
          ),
        ),
      ],
    );
  }
}
