import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/widgets/glass.dart';

import 'package:shop_bloc/features/auth/view_model/auth_view_model.dart';
import 'package:shop_bloc/features/cart/view_model/cart_view_model.dart';
import 'package:shop_bloc/features/shell/view_model/navigation_view_model.dart';
import 'package:shop_bloc/features/product/view_model/product_view_model.dart';
import 'package:shop_bloc/data/repositories/product_repository.dart';
import 'package:shop_bloc/features/settings/view_model/theme_view_model.dart';

class MenuView extends StatelessWidget {
  const MenuView({super.key});

  static const _categoryIcons = {
    'Electronics': Icons.devices,
    'Fashion': Icons.checkroom,
    'Home': Icons.chair_outlined,
    'Sports': Icons.sports_basketball,
    'Beauty': Icons.spa_outlined,
  };

  void _comingSoon(BuildContext context, String title) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$title — coming soon')));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final auth = context.watch<AuthViewModel>().state;
    final user = auth is Authenticated ? auth.user : null;

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: const GlassBarBackground(),
        title: const Text('Menu'),
      ),
      body: ListView(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 28,
              child: Text(
                (user?.name.isNotEmpty ?? false)
                    ? user!.name[0].toUpperCase()
                    : '?',
                style: theme.textTheme.titleLarge,
              ),
            ),
            title: Text(
              user?.name ?? 'Guest',
              style: theme.textTheme.titleMedium,
            ),
            subtitle: Text(user?.email ?? ''),
            trailing: const Icon(Icons.edit_outlined),
            onTap: () => _comingSoon(context, 'Edit profile'),
          ),
          const Divider(),
          _header(context, 'Appearance'),
          const _ThemeModeSelector(),
          const Divider(),
          _header(context, 'Shop by category'),
          for (final c in ProductRepository.categories)
            ListTile(
              leading: Icon(_categoryIcons[c]),
              title: Text(c),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                context.read<ProductViewModel>().add(LoadProducts(category: c));
                context.read<NavigationViewModel>().select(0);
              },
            ),
          const Divider(),
          _header(context, 'Account'),
          for (final (icon, title) in [
            (Icons.receipt_long_outlined, 'My orders'),
            (Icons.favorite_border, 'Wishlist'),
            (Icons.location_on_outlined, 'Saved addresses'),
            (Icons.notifications_none, 'Notifications'),
            (Icons.settings_outlined, 'Settings'),
            (Icons.help_outline, 'Help & support'),
          ])
            ListTile(
              leading: Icon(icon),
              title: Text(title),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _comingSoon(context, title),
            ),
          const Divider(),
          ListTile(
            leading: Icon(Icons.logout, color: theme.colorScheme.error),
            title: Text(
              'Logout',
              style: TextStyle(color: theme.colorScheme.error),
            ),
            onTap: () async {
              final ok = await showDialog<bool>(
                context: context,
                builder: (d) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Are you sure you want to log out?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(d, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      onPressed: () => Navigator.pop(d, true),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );
              if (ok == true && context.mounted) {
                context.read<CartViewModel>().add(const CartCleared());
                context.read<NavigationViewModel>().select(0);
                context.read<AuthViewModel>().add(const LogoutRequested());
              }
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _header(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
    child: Text(
      text,
      style: Theme.of(context).textTheme.labelLarge
          ?.copyWith(color: Theme.of(context).colorScheme.primary),
    ),
  );
}

/// System / Light / Dark switch. Reads and updates [ThemeViewModel].
class _ThemeModeSelector extends StatelessWidget {
  const _ThemeModeSelector();

  @override
  Widget build(BuildContext context) {
    final mode = context.watch<ThemeViewModel>().state;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<ThemeMode>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(
                value: ThemeMode.system,
                icon: Icon(Icons.brightness_auto_outlined),
                label: Text('System'),
              ),
              ButtonSegment(
                value: ThemeMode.light,
                icon: Icon(Icons.light_mode_outlined),
                label: Text('Light'),
              ),
              ButtonSegment(
                value: ThemeMode.dark,
                icon: Icon(Icons.dark_mode_outlined),
                label: Text('Dark'),
              ),
            ],
            selected: {mode},
            onSelectionChanged: (s) =>
                context.read<ThemeViewModel>().setMode(s.first),
          ),
          const SizedBox(height: 8),
          Text(
            switch (mode) {
              ThemeMode.system => 'Follows your phone’s setting',
              ThemeMode.light => 'Always light',
              ThemeMode.dark => 'Always dark – easier on the eyes at night',
            },
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: scheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
