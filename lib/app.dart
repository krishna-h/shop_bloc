import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shop_bloc/features/auth/view_model/auth_view_model.dart';
import 'package:shop_bloc/features/cart/view_model/cart_view_model.dart';
import 'package:shop_bloc/features/shell/view_model/navigation_view_model.dart';
import 'package:shop_bloc/features/product/view_model/product_view_model.dart';
import 'package:shop_bloc/features/search/view_model/search_view_model.dart';
import 'package:shop_bloc/core/theme/app_theme.dart';
import 'package:shop_bloc/data/repositories/auth_repository.dart';
import 'package:shop_bloc/data/repositories/mock_auth_repository.dart';
import 'package:shop_bloc/data/repositories/mock_product_repository.dart';
import 'package:shop_bloc/data/repositories/product_repository.dart';
import 'package:shop_bloc/features/auth/view/login_view.dart';
import 'package:shop_bloc/features/shell/view/main_shell_view.dart';
import 'package:shop_bloc/features/splash/view/splash_view.dart';
import 'package:shop_bloc/features/settings/view_model/theme_view_model.dart';
import 'package:shop_bloc/features/splash/view_model/splash_view_model.dart';

class ShopApp extends StatelessWidget {
  /// Saved settings (theme). Null in tests.
  final SharedPreferences? prefs;

  const ShopApp({super.key, this.prefs});

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>(create: (_) => MockAuthRepository()),
        RepositoryProvider<ProductRepository>(
          create: (_) => MockProductRepository(),
        ),
      ],
      child: Builder(
        builder: (context) => MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (c) => AuthViewModel(c.read<AuthRepository>()),
            ),
            BlocProvider(
              create: (c) =>
                  ProductViewModel(c.read<ProductRepository>())
                    ..add(const LoadProducts()),
            ),
            BlocProvider(
              create: (c) => SearchViewModel(c.read<ProductRepository>()),
            ),
            BlocProvider(create: (_) => CartViewModel()),
            BlocProvider(create: (_) => NavigationViewModel()),
            BlocProvider(create: (_) => SplashViewModel()..start()),
            BlocProvider(create: (_) => ThemeViewModel(prefs)),
          ],
          child: BlocBuilder<ThemeViewModel, ThemeMode>(
            builder: (context, themeMode) => MaterialApp(
              title: 'ShopBloc',
              debugShowCheckedModeBanner: false,
              // Tapping anywhere outside a text field closes the keyboard.
              builder: (context, child) => GestureDetector(
                behavior: HitTestBehavior.translucent,
                onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
                child: child,
              ),
              theme: AppTheme.light,
              darkTheme: AppTheme.dark,
              themeMode: themeMode,
              // Splash first, then auth state decides the root screen.
              home: BlocBuilder<SplashViewModel, bool>(
                builder: (context, ready) => AnimatedSwitcher(
                  duration: const Duration(milliseconds: 500),
                  child: !ready
                      ? const SplashView()
                      // After the purple splash, status-bar icons follow the
                      // current theme (dark icons in light mode and vice versa).
                      : Builder(
                          builder: (context) =>
                              AnnotatedRegion<SystemUiOverlayStyle>(
                                value:
                                    Theme.of(context).brightness ==
                                        Brightness.dark
                                    ? SystemUiOverlayStyle.light
                                    : SystemUiOverlayStyle.dark,
                                child: BlocBuilder<AuthViewModel, AuthState>(
                                  buildWhen: (a, b) =>
                                      (a is Authenticated) !=
                                      (b is Authenticated),
                                  builder: (context, state) =>
                                      state is Authenticated
                                      ? const MainShellView()
                                      : const LoginView(),
                                ),
                              ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
