import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/widgets/glass.dart';
import 'package:shop_bloc/core/widgets/glass_field.dart';

import 'package:shop_bloc/features/auth/view_model/auth_view_model.dart';
import 'package:shop_bloc/features/cart/view_model/cart_view_model.dart';
import 'package:shop_bloc/features/checkout/view_model/checkout_view_model.dart';
import 'package:shop_bloc/features/shell/view_model/navigation_view_model.dart';
import 'package:shop_bloc/features/cart/view/widgets/order_summary.dart';
import 'package:shop_bloc/features/checkout/view/widgets/pin_confirm_sheet.dart';

class CheckoutView extends StatelessWidget {
  const CheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    // CheckoutViewModel lives only as long as this screen.
    return BlocProvider(
      create: (_) => CheckoutViewModel(),
      child: const _CheckoutBody(),
    );
  }
}

class _CheckoutBody extends StatefulWidget {
  const _CheckoutBody();

  @override
  State<_CheckoutBody> createState() => _CheckoutBodyState();
}

class _CheckoutBodyState extends State<_CheckoutBody> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  final _address = TextEditingController();
  final _city = TextEditingController();
  final _phone = TextEditingController();

  @override
  void initState() {
    super.initState();
    final auth = context.read<AuthViewModel>().state;
    _name = TextEditingController(
      text: auth is Authenticated ? auth.user.name : '',
    );
  }

  @override
  void dispose() {
    for (final c in [_name, _address, _city, _phone]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _placeOrder() async {
    if (!_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final checkout = context.read<CheckoutViewModel>();
    final total = context.read<CartViewModel>().state.total;

    // Card / UPI payments need the 4-digit PIN; cash on delivery doesn't.
    if (checkout.state.paymentMethod != PaymentMethod.cashOnDelivery) {
      final ok = await PinConfirmSheet.show(context, amount: total);
      if (!ok || !mounted) return;
    }

    checkout.add(
      OrderPlaced(
        fullName: _name.text,
        address: _address.text,
        city: _city.text,
        phone: _phone.text,
        total: total,
      ),
    );
  }

  Future<void> _showSuccess(String orderId) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.check_circle, color: Colors.green, size: 64),
        title: const Text('Order placed!'),
        content: Text(
          'Your order $orderId has been placed successfully.',
          textAlign: TextAlign.center,
        ),
        actions: [
          GlassButton(
            height: 44,
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Continue shopping'),
          ),
        ],
      ),
    );
    if (!mounted) return;
    context.read<CartViewModel>().add(const CartCleared());
    context.read<NavigationViewModel>().select(0);
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  String? _required(String? v) =>
      v == null || v.trim().isEmpty ? 'Required' : null;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cart = context.watch<CartViewModel>().state;

    return BlocListener<CheckoutViewModel, CheckoutState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, state) {
        if (state.status == CheckoutStatus.success) {
          _showSuccess(state.orderId!);
        } else if (state.status == CheckoutStatus.failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(state.error ?? 'Something went wrong')),
          );
        }
      },
      child: AuroraBackground(
        child: Scaffold(
          appBar: AppBar(
            flexibleSpace: const GlassBarBackground(),
            title: const Text('Checkout'),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.all(16),
              children: [
                Text('Shipping address', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                GlassField(
                  controller: _name,
                  label: 'Full name',
                  icon: Icons.person_rounded,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                GlassField(
                  controller: _address,
                  label: 'Street address',
                  icon: Icons.home_rounded,
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                GlassField(
                  controller: _city,
                  label: 'City',
                  icon: Icons.location_city_rounded,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: _required,
                ),
                const SizedBox(height: 12),
                GlassField(
                  controller: _phone,
                  label: 'Phone',
                  icon: Icons.phone_rounded,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  validator: (v) =>
                      v != null && v.replaceAll(RegExp(r'\D'), '').length >= 7
                      ? null
                      : 'Enter a valid phone number',
                ),
                const SizedBox(height: 24),
                Text('Payment method', style: theme.textTheme.titleMedium),
                const SizedBox(height: 4),
                BlocBuilder<CheckoutViewModel, CheckoutState>(
                  buildWhen: (a, b) => a.paymentMethod != b.paymentMethod,
                  builder: (context, state) => Card(
                    margin: EdgeInsets.zero,
                    child: RadioGroup<PaymentMethod>(
                      groupValue: state.paymentMethod,
                      onChanged: (m) => context.read<CheckoutViewModel>().add(
                        PaymentMethodSelected(m!),
                      ),
                      child: Column(
                        children: [
                          for (final m in PaymentMethod.values)
                            RadioListTile<PaymentMethod>(
                              value: m,
                              title: Text(m.label),
                              secondary: Icon(switch (m) {
                                PaymentMethod.card => Icons.credit_card,
                                PaymentMethod.upi => Icons.qr_code,
                                PaymentMethod.cashOnDelivery =>
                                  Icons.payments_outlined,
                              }),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text('Order summary', style: theme.textTheme.titleMedium),
                const SizedBox(height: 8),
                for (final item in cart.items)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            '${item.quantity} × ${item.product.name}',
                          ),
                        ),
                        Text('\$${item.total.toStringAsFixed(2)}'),
                      ],
                    ),
                  ),
                const Divider(height: 24),
                OrderSummary(cart: cart),
              ],
            ),
          ),
          bottomNavigationBar: SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: BlocBuilder<CheckoutViewModel, CheckoutState>(
                builder: (context, state) {
                  final busy = state.status == CheckoutStatus.processing;
                  return GlassButton(
                    icon: Icons.lock_rounded,
                    loading: busy,
                    onPressed: cart.items.isEmpty ? null : _placeOrder,
                    child: Text(
                      'Place order • \$${cart.total.toStringAsFixed(2)}',
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
