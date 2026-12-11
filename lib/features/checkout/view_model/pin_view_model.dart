import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shop_bloc/data/repositories/auth_repository.dart';

enum PinStatus { idle, verifying, success, locked }

class PinState extends Equatable {
  final PinStatus status;
  final int errorCount;
  final int attemptsLeft;

  const PinState({
    this.status = PinStatus.idle,
    this.errorCount = 0,
    this.attemptsLeft = PinViewModel.maxAttempts,
  });

  @override
  List<Object?> get props => [status, errorCount, attemptsLeft];
}

/// ViewModel for the payment PIN sheet: verifies the PIN, counts attempts,
/// locks after [maxAttempts] wrong tries.
class PinViewModel extends Cubit<PinState> {
  static const maxAttempts = 3;
  final AuthRepository repository;

  PinViewModel(this.repository) : super(const PinState());

  Future<void> verify(String pin) async {
    if (state.status != PinStatus.idle) return;
    emit(
      PinState(
        status: PinStatus.verifying,
        errorCount: state.errorCount,
        attemptsLeft: state.attemptsLeft,
      ),
    );
    final ok = await repository.verifyPin(pin);
    if (isClosed) return;
    if (ok) {
      emit(
        PinState(
          status: PinStatus.success,
          errorCount: state.errorCount,
          attemptsLeft: state.attemptsLeft,
        ),
      );
      return;
    }
    final left = state.attemptsLeft - 1;
    emit(
      PinState(
        status: left == 0 ? PinStatus.locked : PinStatus.idle,
        errorCount: state.errorCount + 1,
        attemptsLeft: left,
      ),
    );
  }
}
