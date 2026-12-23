import 'package:flutter/material.dart';
import 'package:shopping_app/core/color_manager/color_manager.dart';

/// Primary gradient button. Disabled while [isLoading] or when [onTab] is
/// null.
class Button1 extends StatelessWidget {
  final String text;
  final VoidCallback? onTab;
  final bool isLoading;

  const Button1({
    super.key,
    required this.text,
    required this.onTab,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onTab != null && !isLoading;
    return Opacity(
      opacity: onTab == null ? 0.5 : 1,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: ColorManager.primaryColorGradient,
          borderRadius: BorderRadius.circular(30),
        ),
        child: ElevatedButton(
          onPressed: enabled ? onTab : null,
          style: ElevatedButton.styleFrom(
            minimumSize: const Size(double.infinity, 54),
            backgroundColor: Colors.transparent,
            disabledBackgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            disabledForegroundColor: Colors.white,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          child: isLoading
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                    semanticsLabel: 'Loading',
                  ),
                )
              : Text(
                  text,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ),
    );
  }
}
