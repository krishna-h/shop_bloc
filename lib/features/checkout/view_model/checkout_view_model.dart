import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'checkout_event.dart';
part 'checkout_state.dart';

/// ViewModel for the checkout feature: holds UI state, talks to repositories.
class CheckoutViewModel extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutViewModel() : super(const CheckoutState()) {
    on<PaymentMethodSelected>(
      (event, emit) => emit(state.copyWith(paymentMethod: event.method)),
    );

    on<OrderPlaced>((event, emit) async {
      emit(state.copyWith(status: CheckoutStatus.processing));
      // Simulated order API call.
      await Future.delayed(const Duration(seconds: 2));
      final id = 'ORD${DateTime.now().millisecondsSinceEpoch % 1000000}';
      emit(state.copyWith(status: CheckoutStatus.success, orderId: id));
    });

    on<CheckoutReset>((event, emit) => emit(const CheckoutState()));
  }
}
