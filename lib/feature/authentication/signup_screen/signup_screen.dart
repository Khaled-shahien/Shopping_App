import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widget/busy_button.dart';
import '../../../core/widget/open_page.dart';
import '../cubit/logic.dart';
import '../login_screen/login_screen.dart';
import '../widget/auth_scaffold.dart';
import '../widget/custom_text_field.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _error;

  @override
  void dispose() {
    _name.dispose();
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
    final error = await context.read<UserCubit>().signUp(
      _name.text.trim(),
      _email.text.trim(),
      _password.text,
    );
    if (!mounted) return;
    if (error != null) return setState(() => _error = error);
    TextInput.finishAutofillContext();
    Navigator.popUntil(context, (route) => route.isFirst);
    showNotice(messenger, 'Your account is ready.');
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<UserCubit, bool>((users) => users.state.busy);
    return Form(
      key: _formKey,
      child: AuthScaffold(
        photo: 'assets/onboarding3.jpg',
        title: 'Create your account',
        error: _error,
        children: [
          CustomTextField(
            label: 'Full name',
            controller: _name,
            validator: validateName,
            keyboardType: TextInputType.name,
            prefixIcon: Icons.person_outline,
            autofillHints: const [AutofillHints.name],
          ),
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
            autofillHints: const [AutofillHints.newPassword],
            textInputAction: TextInputAction.done,
            onSubmitted: busy ? null : _submit,
          ),
          const SizedBox(height: 16),
          BusyButton(text: 'Create account', busy: busy, onPressed: _submit),
          const SizedBox(height: 4),
          AuthSwitchRow(
            question: 'Already have an account?',
            action: 'Sign in',
            onPressed: busy
                ? null
                : () => Navigator.pushReplacement(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => const LoginScreen(),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}
