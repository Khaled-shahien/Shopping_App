import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widget/button_1.dart';
import '../cubit/logic.dart';
import '../cubit/states.dart';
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

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<UserCubit>().signIn(_email.text.trim(), _password.text);
  }

  Future<void> _resetPassword() async {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final email = _email.text.trim();
    final problem = validateEmail(email);
    if (problem != null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Enter your email above, then tap Forgot password.'),
        ),
      );
      return;
    }
    final error = await context.read<UserCubit>().sendPasswordReset(email);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          error ?? 'If $email has an account, a reset link is on its way.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<UserCubit, bool>((c) => c.state is UserLoading);
    return Form(
      key: _formKey,
      child: AuthScaffold(
        image: 'assets/Frame 53.png',
        title: 'Welcome',
        subtitle: 'Login to your account',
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
          Button1(text: 'Login', isLoading: busy, onTab: _submit),
          const SizedBox(height: 12),
          AuthSwitchRow(
            question: "Don't have an account?",
            action: 'Sign up',
            onPressed: busy
                ? null
                : () =>
                      Navigator.pushReplacementNamed(context, AppRoutes.signup),
          ),
        ],
      ),
    );
  }
}
