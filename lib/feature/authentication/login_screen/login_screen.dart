import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widget/busy_button.dart';
import '../../../core/widget/open_page.dart';
import '../cubit/logic.dart';
import '../signup_screen/signup_screen.dart';
import '../widget/auth_scaffold.dart';
import '../widget/custom_text_field.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (context.read<UserCubit>().state.busy) return;
    if (!_formKey.currentState!.validate()) return;
    FocusManager.instance.primaryFocus?.unfocus();
    setState(() => _error = null);
    final messenger = ScaffoldMessenger.of(context);
    final error = await context.read<UserCubit>().signIn(
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;
    if (error != null) return setState(() => _error = error);
    TextInput.finishAutofillContext();
    Navigator.popUntil(context, (route) => route.isFirst);
    showNotice(messenger, 'You are signed in.');
  }

  Future<void> _resetPassword() async {
    final messenger = ScaffoldMessenger.of(context);
    final email = _email.text.trim();
    if (validateEmail(email) != null) {
      showNotice(
        messenger,
        'Enter your email above, then tap Forgot password.',
      );
      return;
    }
    FocusManager.instance.primaryFocus?.unfocus();
    final error = await context.read<UserCubit>().sendPasswordReset(email);
    showNotice(
      messenger,
      error ?? 'If $email has an account, a reset link is on its way.',
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<UserCubit, bool>((users) => users.state.busy);
    return Form(
      key: _formKey,
      child: AuthScaffold(
        photo: 'assets/onboarding2.jpg',
        title: 'Welcome back',
        error: _error,
        children: [
          CustomTextField(
            label: 'Email',
            controller: _email,
            validator: validateEmail,
            keyboardType: TextInputType.emailAddress,
            prefixIcon: Icons.email_outlined,
            autofillHints: const [AutofillHints.email],
          ),
          CustomTextField(
            label: 'Password',
            controller: _password,
            validator: validatePassword,
            prefixIcon: Icons.lock_outline,
            isPassword: true,
            autofillHints: const [AutofillHints.password],
            textInputAction: TextInputAction.done,
            onSubmitted: busy ? null : _submit,
          ),
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: busy ? null : _resetPassword,
              child: const Text('Forgot password?'),
            ),
          ),
          const SizedBox(height: 8),
          BusyButton(text: 'Sign in', busy: busy, onPressed: _submit),
          const SizedBox(height: 4),
          AuthSwitchRow(
            question: 'No account yet?',
            action: 'Create one',
            onPressed: busy
                ? null
                : () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const SignupScreen(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
