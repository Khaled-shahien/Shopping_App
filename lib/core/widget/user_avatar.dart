import 'package:flutter/material.dart';

/// A circle with the initials of [name], or a person when it is empty.
class UserAvatar extends StatelessWidget {
  const UserAvatar({super.key, required this.name, required this.radius});

  final String name;
  final double radius;

  static String initialsOf(String name) => name
      .trim()
      .split(RegExp(r'\s+'))
      .where((part) => part.isNotEmpty)
      .take(2)
      .map((part) => part.characters.first.toUpperCase())
      .join();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final initials = initialsOf(name);
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        child: initials.isEmpty
            ? Icon(Icons.person, size: radius)
            : Text(
                initials,
                // Part of the picture: it has to fit the circle.
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: radius * 0.75,
                  fontWeight: FontWeight.w700,
                ),
              ),
      ),
    );
  }
}
