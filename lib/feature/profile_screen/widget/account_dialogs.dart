import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/utils/formatters.dart';
import '../../../core/widget/open_page.dart';
import '../../authentication/cubit/logic.dart';
import '../../authentication/models/user_model.dart';
import '../../authentication/widget/custom_text_field.dart';
import '../../cart/cubit/cart_cubit.dart';
import '../../favorite_screen/cubit/favorites_cubit.dart';
import '../../orders/cubit/orders_cubit.dart';

class ChangeNameDialog extends StatefulWidget {
  const ChangeNameDialog({super.key, required this.name});

  final String name;

  @override
  State<ChangeNameDialog> createState() => _ChangeNameDialogState();
}

class _ChangeNameDialogState extends State<ChangeNameDialog> {
  final _formKey = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.name);

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final change = context.read<UserCubit>().changeName(_name.text.trim());
    unawaited(
      change.then((error) {
        if (error != null) showNotice(messenger, error);
      }),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    scrollable: true,
    title: const Text('Change name'),
    content: Form(
      key: _formKey,
      child: CustomTextField(
        label: 'Full name',
        controller: _name,
        validator: validateName,
        prefixIcon: Icons.person_outline,
        keyboardType: TextInputType.name,
        autofillHints: const [AutofillHints.name],
        textInputAction: TextInputAction.done,
        onSubmitted: _save,
      ),
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.pop(context),
        child: const Text('Cancel'),
      ),
      TextButton(onPressed: _save, child: const Text('Save')),
    ],
  );
}

class DeleteAccountDialog extends StatefulWidget {
  const DeleteAccountDialog({super.key, required this.user});

  final UserModel user;

  @override
  State<DeleteAccountDialog> createState() => _DeleteAccountDialogState();
}

class _DeleteAccountDialogState extends State<DeleteAccountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    if (_busy || !_formKey.currentState!.validate()) return;
    final messenger = ScaffoldMessenger.of(context);
    final id = widget.user.id;
    final forget = [
      context.read<OrdersCubit>().forget,
      context.read<CartCubit>().forget,
      context.read<FavoritesCubit>().forget,
    ];
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await context.read<UserCubit>().deleteAccount(_password.text);
    if (error == null) await [for (final part in forget) part(id)].wait;
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _busy = false;
        _error = error;
      });
      return;
    }
    Navigator.pop(context);
    showNotice(messenger, 'Your account is deleted.');
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return PopScope(
      canPop: !_busy,
      child: AlertDialog(
        scrollable: true,
        title: const Text('Delete account?'),
        content: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'This deletes your account with its favorites and bag, and its '
                'orders on this phone. It cannot be undone. Enter your '
                'password to go on.',
              ),
              const SizedBox(height: 8),
              CustomTextField(
                label: 'Password',
                controller: _password,
                validator: validatePassword,
                prefixIcon: Icons.lock_outline,
                isPassword: true,
                autofillHints: const [AutofillHints.password],
                textInputAction: TextInputAction.done,
                onSubmitted: _delete,
              ),
              if (_error != null)
                Semantics(
                  liveRegion: true,
                  child: Text(_error!, style: TextStyle(color: scheme.error)),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: scheme.error),
            onPressed: _busy ? null : _delete,
            child: Text(_busy ? 'Deleting…' : 'Delete account'),
          ),
        ],
      ),
    );
  }
}
