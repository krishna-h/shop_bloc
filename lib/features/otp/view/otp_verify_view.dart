import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/widgets/glass.dart';

import 'package:shop_bloc/core/widgets/otp_input.dart';
import 'package:shop_bloc/data/repositories/auth_repository.dart';
import 'package:shop_bloc/data/repositories/mock_auth_repository.dart';
import 'package:shop_bloc/features/auth/view_model/auth_view_model.dart';
import 'package:shop_bloc/features/otp/view_model/otp_view_model.dart';

/// Shown after the sign-up form. Creates the account once the code is verified.
class OtpVerifyView extends StatelessWidget {
  final String name;
  final String email;
  final String password;

  const OtpVerifyView({
    super.key,
    required this.name,
    required this.email,
    required this.password,
  });

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (c) => OtpViewModel(c.read<AuthRepository>(), email),
      child: BlocListener<OtpViewModel, OtpState>(
        listenWhen: (a, b) => a.status != b.status,
        listener: (context, state) {
          if (state.status == OtpStatus.verified) {
            // Code is valid → create the account. SignupView pops back to
            // the root once AuthViewModel emits Authenticated.
            context.read<AuthViewModel>().add(
              SignupRequested(name, email, password),
            );
          }
        },
        child: _OtpBody(email: email),
      ),
    );
  }
}

class _OtpBody extends StatelessWidget {
  final String email;
  const _OtpBody({required this.email});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = context.watch<OtpViewModel>().state;
    final creatingAccount = context.watch<AuthViewModel>().state is AuthLoading;
    final vm = context.read<OtpViewModel>();

    return AuroraBackground(
      child: Scaffold(
        appBar: AppBar(
          leading: Padding(
            padding: const EdgeInsets.all(6),
            child: GlassIconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back_ios_new_rounded),
              onPressed: () => Navigator.of(context).maybePop(),
            ),
          ),
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            children: [
              const SizedBox(height: 12),
              CircleAvatar(
                radius: 40,
                backgroundColor: scheme.primaryContainer,
                child: Icon(
                  Icons.mark_email_unread_outlined,
                  size: 40,
                  color: scheme.primary,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Enter OTP',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text.rich(
                TextSpan(
                  text: 'We sent a 4-digit code to\n',
                  children: [
                    TextSpan(
                      text: email,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              if (state.status == OtpStatus.sendFailed) ...[
                Icon(Icons.error_outline, color: scheme.error, size: 40),
                const SizedBox(height: 8),
                Text(
                  state.message ?? 'Could not send the code',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.error),
                ),
                const SizedBox(height: 16),
                GlassButton(
                  prominent: false,
                  icon: Icons.edit_outlined,
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Change email'),
                ),
              ] else ...[
                OtpInput(
                  length: 4,
                  enabled:
                      state.status == OtpStatus.codeSent && !creatingAccount,
                  errorCount: state.errorCount,
                  onCompleted: vm.verify,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  height: 24,
                  child: switch (state.status) {
                    OtpStatus.sending => const Text('Sending code…'),
                    OtpStatus.verifying => const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    OtpStatus.verified => Text(
                      creatingAccount ? 'Creating your account…' : 'Verified',
                      style: TextStyle(color: Colors.green.shade700),
                    ),
                    _ when state.message != null => Text(
                      state.message!,
                      style: TextStyle(color: scheme.error),
                    ),
                    _ => const SizedBox.shrink(),
                  },
                ),
                const SizedBox(height: 16),
                if (state.secondsLeft > 0)
                  Text(
                    'Resend code in 0:${state.secondsLeft.toString().padLeft(2, '0')}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  )
                else
                  TextButton.icon(
                    onPressed: state.canResend ? vm.sendCode : null,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Resend code'),
                  ),
              ],
              const SizedBox(height: 32),
              Text(
                'Demo code: ${MockAuthRepository.demoOtp}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
