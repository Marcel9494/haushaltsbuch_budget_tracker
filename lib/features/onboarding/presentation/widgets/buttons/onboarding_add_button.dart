import 'package:flutter/material.dart';

/// Button zum Anlegen eines weiteren Eintrags im Onboarding, gestaltet wie der AddButton der restlichen App.
class OnboardingAddButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;

  const OnboardingAddButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.add_rounded, size: 20.0, color: Colors.cyanAccent),
      label: Text(
        text,
        style: const TextStyle(color: Colors.cyanAccent),
      ),
      style: OutlinedButton.styleFrom(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8.0),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 16.0),
      ),
    );
  }
}
