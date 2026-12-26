import 'package:flutter/material.dart';

Future<T?> openPage<T>(BuildContext context, Widget page) =>
    Navigator.push(context, MaterialPageRoute<T>(builder: (_) => page));

/// Shows [text] at the bottom, in place of an earlier message. Take the
/// messenger before any wait, because the page may be gone afterwards.
void showNotice(
  ScaffoldMessengerState messenger,
  String text, {
  String? action,
  VoidCallback? onAction,
}) {
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(text),
        // A notice with a button stays open by default. Keep that only for
        // people who use assistive navigation.
        persist:
            action != null &&
            MediaQuery.accessibleNavigationOf(messenger.context),
        action: action == null
            ? null
            : SnackBarAction(label: action, onPressed: onAction!),
      ),
    );
}
