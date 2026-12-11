part of 'checkout_view_model.dart';

sealed class CheckoutEvent extends Equatable {
  const CheckoutEvent();
  @override
  List<Object?> get props => [];
}

class PaymentMethodSelected extends CheckoutEvent {
  final PaymentMethod method;
  const PaymentMethodSelected(this.method);
  @override
  List<Object?> get props => [method];
}

class OrderPlaced extends CheckoutEvent {
  final String fullName;
  final String address;
  final String city;
  final String phone;
  final double total;
  const OrderPlaced({
    required this.fullName,
    required this.address,
    required this.city,
    required this.phone,
    required this.total,
  });
  @override
  List<Object?> get props => [fullName, address, city, phone, total];
}

class CheckoutReset extends CheckoutEvent {
  const CheckoutReset();
}

enum PaymentMethod { card, upi, cashOnDelivery }

extension PaymentMethodLabel on PaymentMethod {
  String get label => switch (this) {
    PaymentMethod.card => 'Credit / Debit Card',
    PaymentMethod.upi => 'UPI',
    PaymentMethod.cashOnDelivery => 'Cash on Delivery',
  };
}

enum CheckoutStatus { editing, processing, success, failure }
