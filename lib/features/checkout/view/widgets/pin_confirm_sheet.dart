import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/widgets/pin_pad.dart';
import 'package:shop_bloc/data/repositories/auth_repository.dart';
import 'package:shop_bloc/data/repositories/mock_auth_repository.dart';
import 'package:shop_bloc/features/checkout/view_model/pin_view_model.dart';

/// Bottom sheet asking for the 4-digit payment PIN.
/// Resolves to `true` when the PIN was correct.
class PinConfirmSheet extends StatelessWidget {
  final double amount;
  const PinConfirmSheet({super.key, required this.amount});

  static Future<bool> show(
    BuildContext context, {
    required double amount,
  }) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => PinConfirmSheet(amount: amount),
    );
    return ok ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return BlocProvider(
      create: (c) => PinViewModel(c.read<AuthRepository>()),
      child: BlocConsumer<PinViewModel, PinState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: (context, state) {
          if (state.status == PinStatus.success) {
            Navigator.of(context).pop(true);
          }
        },
        builder: (context, state) {
          final left = state.attemptsLeft;
          final (String text, Color color) = switch (state.status) {
            PinStatus.locked => (
              'Too many wrong attempts. Try again later.',
              scheme.error,
            ),
            PinStatus.verifying => ('Verifying…', scheme.onSurfaceVariant),
            _ when state.errorCount > 0 => (
              'Wrong PIN • $left attempt${left == 1 ? '' : 's'} left',
              scheme.error,
            ),
            _ => (
              'Pay \$${amount.toStringAsFixed(2)}',
              scheme.onSurfaceVariant,
            ),
          };

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: scheme.primaryContainer,
                    child: Icon(
                      state.status == PinStatus.locked
                          ? Icons.lock_clock
                          : Icons.lock_outline,
                      color: scheme.primary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Enter your PIN',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(text, style: TextStyle(color: color)),
                  const SizedBox(height: 24),
                  PinPad(
                    length: 4,
                    enabled: state.status == PinStatus.idle,
                    errorCount: state.errorCount,
                    onCompleted: context.read<PinViewModel>().verify,
                  ),
                  const SizedBox(height: 8),
                  if (state.status == PinStatus.locked)
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(false),
                      child: const Text('Close'),
                    )
                  else
                    Text(
                      'Demo PIN: ${MockAuthRepository.demoPin}',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
