import 'package:flutter/material.dart';

/// A circle with the user's initials, or a person icon when the name is empty.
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
    final initials = initialsOf(name);
    return ExcludeSemantics(
      child: CircleAvatar(
        radius: radius,
        backgroundColor: Colors.black87,
        foregroundColor: Colors.white,
        child: initials.isEmpty
            ? Icon(Icons.person, size: radius)
            : Text(
                initials,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: radius * 0.75,
                  fontWeight: FontWeight.w600,
                ),
              ),
      ),
    );
  }
}
