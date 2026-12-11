import 'package:flutter_bloc/flutter_bloc.dart';

/// ViewModel for the splash feature. Emits `true` once start-up work is done
/// AND the splash has been visible for at least [minDuration], so the
/// animation never gets cut off.
///
/// Put real start-up work in [_initialize] (restore saved login, load remote
/// config, warm caches…).
class SplashViewModel extends Cubit<bool> {
  static const minDuration = Duration(milliseconds: 2200);

  SplashViewModel() : super(false);

  Future<void> start() async {
    await Future.wait([Future<void>.delayed(minDuration), _initialize()]);
    if (!isClosed) emit(true);
  }

  Future<void> _initialize() async {
    // e.g. await authRepository.restoreSession();
  }
}
