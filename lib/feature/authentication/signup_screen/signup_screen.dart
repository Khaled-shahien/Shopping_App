import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/routes/app_routes.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widget/button_1.dart';
import '../cubit/logic.dart';
import '../cubit/states.dart';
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

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    context.read<UserCubit>().signUp(
      _name.text.trim(),
      _email.text.trim(),
      _password.text,
    );
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<UserCubit, bool>((c) => c.state is UserLoading);
    return Form(
      key: _formKey,
      child: AuthScaffold(
        image: 'assets/Mobile login-bro 1.png',
        title: 'Register',
        subtitle: 'Create your new account',
        children: [
          CustomTextField(
            label: 'Full name',
            controller: _name,
            validator: (value) =>
                (value ?? '').trim().isEmpty ? 'Please enter your name' : null,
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
          Button1(text: 'Create account', isLoading: busy, onTab: _submit),
          const SizedBox(height: 12),
          AuthSwitchRow(
            question: 'Already have an account?',
            action: 'Login',
            onPressed: busy
                ? null
                : () =>
                      Navigator.pushReplacementNamed(context, AppRoutes.login),
          ),
        ],
      ),
    );
  }
}
