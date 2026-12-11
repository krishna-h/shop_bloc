import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/theme/app_theme.dart';
import 'package:shop_bloc/core/widgets/app_logo.dart';
import 'package:shop_bloc/core/widgets/glass.dart';
import 'package:shop_bloc/features/auth/view_model/auth_view_model.dart';
import 'package:shop_bloc/features/shell/view_model/navigation_view_model.dart';
import 'package:shop_bloc/features/product/view_model/product_view_model.dart';
import 'package:shop_bloc/data/repositories/product_repository.dart';
import 'package:shop_bloc/features/cart/view/widgets/cart_badge.dart';
import 'package:shop_bloc/features/product/view/widgets/product_card.dart';

class DashboardView extends StatelessWidget {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthViewModel>().state;
    final name = auth is Authenticated
        ? auth.user.name.split(' ').first
        : 'there';

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlassBarBackground(),
        centerTitle: false,
        toolbarHeight: 68,
        titleSpacing: 16,
        title: AppLogo(subtitle: 'Hello, $name 👋'),
        actions: [
          GlassIconButton(
            tooltip: 'Cart',
            icon: const CartBadge(icon: Icon(Icons.shopping_bag_outlined)),
            onPressed: () => context.read<NavigationViewModel>().select(2),
          ),
          const SizedBox(width: 12),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          final bloc = context.read<ProductViewModel>();
          final current = bloc.state;
          bloc.add(
            LoadProducts(
              category: current is ProductLoaded ? current.category : null,
            ),
          );
          await bloc.stream.firstWhere((s) => s is! ProductLoading);
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () => context.read<NavigationViewModel>().select(1),
                  child: IgnorePointer(
                    child: Glass(
                      borderRadius: BorderRadius.circular(28),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      child: SizedBox(
                        height: 54,
                        child: Row(
                          children: [
                            Icon(
                              Icons.search_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                'Search products',
                                style: theme.textTheme.bodyLarge?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                            Icon(
                              Icons.tune_rounded,
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SliverToBoxAdapter(child: _PromoBanner()),
            const SliverToBoxAdapter(child: _CategoryChips()),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text(
                  'Popular products',
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            BlocBuilder<ProductViewModel, ProductState>(
              builder: (context, state) => switch (state) {
                ProductLoading() => const SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: CircularProgressIndicator()),
                ),
                ProductError(:final message) => SliverFillRemaining(
                  hasScrollBody: false,
                  child: Center(child: Text(message)),
                ),
                ProductLoaded(:final products) => SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 220,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.68,
                        ),
                    itemCount: products.length,
                    itemBuilder: (_, i) => ProductCard(product: products[i]),
                  ),
                ),
              },
            ),
            // Room for the floating glass tab bar.
            SliverToBoxAdapter(
              child: SizedBox(height: MediaQuery.paddingOf(context).bottom),
            ),
          ],
        ),
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      height: 168,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppTheme.brand, AppTheme.brandEnd, Color(0xFFFF7EB3)],
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.brand.withValues(alpha: 0.35),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          children: [
            // Decorative glass discs.
            Positioned(right: -30, top: -40, child: _disc(170)),
            Positioned(right: 70, bottom: -50, child: _disc(110)),
            const Positioned(
              right: 22,
              top: 30,
              child: Icon(
                Icons.shopping_bag_rounded,
                size: 92,
                color: Colors.white,
                shadows: [
                  Shadow(
                    color: Color(0x55000000),
                    blurRadius: 20,
                    offset: Offset(0, 8),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Glass(
                    borderRadius: BorderRadius.circular(20),
                    blur: 10,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    child: const Text(
                      'LIMITED TIME',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Winter Sale\nup to 50% off',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  const Text(
                    'Free shipping over \$100',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _disc(double size) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withValues(alpha: 0.14),
      border: Border.all(color: Colors.white.withValues(alpha: 0.3)),
    ),
  );
}

class _CategoryChips extends StatelessWidget {
  const _CategoryChips();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ProductViewModel>().state;
    final selected = state is ProductLoaded ? state.category : null;
    const categories = [null, ...ProductRepository.categories];
    return SizedBox(
      height: 52,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, i) {
          final category = categories[i];
          return ChoiceChip(
            showCheckmark: false,
            label: Text(category ?? 'All'),
            selected: selected == category,
            onSelected: (_) => context.read<ProductViewModel>().add(
              LoadProducts(category: category),
            ),
          );
        },
      ),
    );
  }
}
