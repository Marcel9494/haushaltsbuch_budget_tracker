import 'package:flutter/material.dart';

/// Chip am Ende einer Chip-Liste, über den ein neuer Eintrag (z. B. eine eigene Kategorie) angelegt wird.
class OnboardingAddChip extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;

  const OnboardingAddChip({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return ActionChip(
      avatar: const Icon(Icons.add_rounded, size: 18.0, color: Colors.cyanAccent),
      label: Text(label),
      onPressed: onPressed,
      backgroundColor: Colors.transparent,
      side: BorderSide(color: Colors.cyanAccent.withAlpha(120)),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      labelStyle: const TextStyle(
        color: Colors.cyanAccent,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}
