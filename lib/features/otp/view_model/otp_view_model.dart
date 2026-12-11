import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:shop_bloc/data/repositories/auth_repository.dart';

enum OtpStatus { sending, sendFailed, codeSent, verifying, verified }

class OtpState extends Equatable {
  final OtpStatus status;
  final int secondsLeft;
  final int errorCount;
  final String? message;

  const OtpState({
    this.status = OtpStatus.sending,
    this.secondsLeft = 0,
    this.errorCount = 0,
    this.message,
  });

  bool get canResend =>
      secondsLeft == 0 &&
      (status == OtpStatus.codeSent || status == OtpStatus.sendFailed);

  OtpState copyWith({
    OtpStatus? status,
    int? secondsLeft,
    int? errorCount,
    String? message,
  }) => OtpState(
    status: status ?? this.status,
    secondsLeft: secondsLeft ?? this.secondsLeft,
    errorCount: errorCount ?? this.errorCount,
    message: message,
  );

  @override
  List<Object?> get props => [status, secondsLeft, errorCount, message];
}

/// ViewModel for the OTP feature: sends the code, runs the resend countdown,
/// verifies what the user typed.
class OtpViewModel extends Cubit<OtpState> {
  static const resendSeconds = 30;

  final AuthRepository repository;
  final String email;
  Timer? _timer;

  OtpViewModel(this.repository, this.email) : super(const OtpState()) {
    sendCode();
  }

  Future<void> sendCode() async {
    emit(state.copyWith(status: OtpStatus.sending));
    try {
      await repository.sendOtp(email);
      if (isClosed) return;
      emit(
        state.copyWith(status: OtpStatus.codeSent, secondsLeft: resendSeconds),
      );
      _startCountdown();
    } catch (e) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: OtpStatus.sendFailed,
          message: e.toString().replaceFirst('Exception: ', ''),
        ),
      );
    }
  }

  Future<void> verify(String code) async {
    if (state.status != OtpStatus.codeSent) return;
    emit(state.copyWith(status: OtpStatus.verifying));
    final ok = await repository.verifyOtp(email, code);
    if (isClosed) return;
    emit(
      ok
          ? state.copyWith(status: OtpStatus.verified)
          : state.copyWith(
              status: OtpStatus.codeSent,
              errorCount: state.errorCount + 1,
              message: 'Incorrect code. Please try again.',
            ),
    );
  }

  void _startCountdown() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (isClosed || state.secondsLeft <= 1) t.cancel();
      if (isClosed) return;
      emit(
        state.copyWith(
          secondsLeft: state.secondsLeft - 1,
          message: state.message,
        ),
      );
    });
  }

  @override
  Future<void> close() {
    _timer?.cancel();
    return super.close();
  }
}
