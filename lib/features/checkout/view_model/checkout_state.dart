part of 'checkout_view_model.dart';

class CheckoutState extends Equatable {
  final PaymentMethod paymentMethod;
  final CheckoutStatus status;
  final String? orderId;
  final String? error;

  const CheckoutState({
    this.paymentMethod = PaymentMethod.card,
    this.status = CheckoutStatus.editing,
    this.orderId,
    this.error,
  });

  CheckoutState copyWith({
    PaymentMethod? paymentMethod,
    CheckoutStatus? status,
    String? orderId,
    String? error,
  }) => CheckoutState(
    paymentMethod: paymentMethod ?? this.paymentMethod,
    status: status ?? this.status,
    orderId: orderId ?? this.orderId,
    error: error,
  );

  @override
  List<Object?> get props => [paymentMethod, status, orderId, error];
}
