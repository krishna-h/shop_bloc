import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/widgets/glass.dart';
import 'package:shop_bloc/features/shell/view_model/navigation_view_model.dart';
import 'package:shop_bloc/features/cart/view/widgets/cart_badge.dart';
import 'package:shop_bloc/features/cart/view/cart_view.dart';
import 'package:shop_bloc/features/dashboard/view/dashboard_view.dart';
import 'package:shop_bloc/features/menu/view/menu_view.dart';
import 'package:shop_bloc/features/search/view/search_view.dart';

/// Bottom-navigation container shown after login.
///
/// The tab bar floats over the content ([Scaffold.extendBody]) so pages
/// scroll underneath the frosted glass.
class MainShellView extends StatelessWidget {
  const MainShellView({super.key});

  @override
  Widget build(BuildContext context) {
    final index = context.watch<NavigationViewModel>().state;
    return AuroraBackground(
      child: Scaffold(
        extendBody: true,
        body: IndexedStack(
          index: index,
          children: const [
            DashboardView(),
            SearchView(),
            CartView(),
            MenuView(),
          ],
        ),
        bottomNavigationBar: GlassNavBar(
          selectedIndex: index,
          onSelected: context.read<NavigationViewModel>().select,
          items: const [
            GlassNavItem(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            GlassNavItem(icon: Icon(Icons.search_rounded), label: 'Search'),
            GlassNavItem(
              icon: CartBadge(icon: Icon(Icons.shopping_bag_outlined)),
              selectedIcon: CartBadge(icon: Icon(Icons.shopping_bag_rounded)),
              label: 'Cart',
            ),
            GlassNavItem(
              icon: Icon(Icons.grid_view_outlined),
              selectedIcon: Icon(Icons.grid_view_rounded),
              label: 'Menu',
            ),
          ],
        ),
      ),
    );
  }
}
