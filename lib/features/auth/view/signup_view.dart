import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import 'package:shop_bloc/core/widgets/glass.dart';
import 'package:shop_bloc/core/widgets/glass_field.dart';

import 'package:shop_bloc/features/auth/view_model/auth_view_model.dart';
import 'package:shop_bloc/features/otp/view/otp_verify_view.dart';

class SignupView extends StatefulWidget {
  const SignupView({super.key});

  @override
  State<SignupView> createState() => _SignupViewState();
}

class _SignupViewState extends State<SignupView> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  bool _agree = false;

  @override
  void dispose() {
    for (final c in [_name, _email, _password, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please accept the terms to continue')),
      );
      return;
    }
    // Verify the email with a one-time code before creating the account.
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => OtpVerifyView(
          name: _name.text.trim(),
          email: _email.text.trim().toLowerCase(),
          password: _password.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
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
        body: BlocListener<AuthViewModel, AuthState>(
          listener: (context, state) {
            if (state is Authenticated) {
              // Root widget swaps to the shell; drop this route.
              Navigator.of(context).popUntil((r) => r.isFirst);
            } else if (state is AuthFailure) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(state.message)));
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Create account',
                    style: theme.textTheme.headlineMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text('Sign up to start shopping'),
                  const SizedBox(height: 28),
                  GlassField(
                    controller: _name,
                    label: 'Full name',
                    icon: Icons.person_rounded,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.name],
                    validator: (v) => v != null && v.trim().length >= 2
                        ? null
                        : 'Enter your name',
                  ),
                  const SizedBox(height: 16),
                  GlassField(
                    controller: _email,
                    label: 'Email',
                    icon: Icons.alternate_email_rounded,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.email],
                    validator: (v) =>
                        v != null &&
                            RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                                .hasMatch(v.trim())
                        ? null
                        : 'Enter a valid email',
                  ),
                  const SizedBox(height: 16),
                  GlassField(
                    controller: _password,
                    label: 'Password',
                    icon: Icons.lock_rounded,
                    obscure: true,
                    textInputAction: TextInputAction.next,
                    autofillHints: const [AutofillHints.newPassword],
                    validator: (v) => v != null && v.length >= 6
                        ? null
                        : 'At least 6 characters',
                  ),
                  const SizedBox(height: 16),
                  GlassField(
                    controller: _confirm,
                    label: 'Confirm password',
                    icon: Icons.verified_user_rounded,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    validator: (v) =>
                        v == _password.text ? null : 'Passwords do not match',
                  ),
                  const SizedBox(height: 8),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _agree,
                    onChanged: (v) => setState(() => _agree = v ?? false),
                    title: const Text('I agree to the Terms & Privacy Policy'),
                  ),
                  const SizedBox(height: 8),
                  BlocBuilder<AuthViewModel, AuthState>(
                    builder: (context, state) {
                      final loading = state is AuthLoading;
                      return GlassButton(
                        loading: loading,
                        onPressed: _submit,
                        child: const Text('Sign up'),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    alignment: WrapAlignment.center,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text('Already have an account?'),
                      TextButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Login'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
