import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/theme/app_theme.dart';
import 'package:shop_bloc/core/widgets/app_logo.dart';

/// Animated splash: logo pops in, wordmark slides up, tagline fades in.
/// Starts on the same colour as the native launch screen.
class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1500),
  )..forward();

  late final _logoScale = Tween(begin: 0.4, end: 1.0).animate(
    CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.55, curve: Curves.elasticOut),
    ),
  );
  late final _logoFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0, 0.25, curve: Curves.easeOut),
  );
  late final _titleFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.35, 0.7, curve: Curves.easeOut),
  );
  late final _titleSlide = Tween(
    begin: const Offset(0, 0.6),
    end: Offset.zero,
  ).animate(_titleFade);
  late final _taglineFade = CurvedAnimation(
    parent: _controller,
    curve: const Interval(0.6, 1, curve: Curves.easeOut),
  );

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        body: Container(
          width: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.brand, AppTheme.brandEnd],
            ),
          ),
          child: SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _logoFade,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: const AppLogoMark(size: 108, onBrand: true),
                  ),
                ),
                const SizedBox(height: 24),
                FadeTransition(
                  opacity: _titleFade,
                  child: SlideTransition(
                    position: _titleSlide,
                    child: const AppWordmark(fontSize: 40, onBrand: true),
                  ),
                ),
                const SizedBox(height: 8),
                FadeTransition(
                  opacity: _taglineFade,
                  child: Text(
                    'Shop smarter, every day',
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 16,
                      letterSpacing: 0.3,
                    ),
                  ),
                ),
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _taglineFade,
                  child: const SizedBox.square(
                    dimension: 26,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
