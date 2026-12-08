import 'package:flutter/material.dart';

/// Auswählbarer Chip für eine Kategorie im Onboarding.
///
/// Farben wie bei den Segment-Buttons der restlichen App: ausgewählt mit Cyan-Rahmen und Cyan-Hintergrund.
class OnboardingCategoryChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onPressed;

  const OnboardingCategoryChip({
    super.key,
    required this.label,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (_) => onPressed(),
      showCheckmark: true,
      checkmarkColor: Colors.cyanAccent,
      selectedColor: Colors.cyanAccent.withAlpha(60),
      backgroundColor: Colors.transparent,
      side: BorderSide(
        color: isSelected ? Colors.cyanAccent : Colors.grey.shade700,
      ),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8.0),
      ),
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.white70,
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
      ),
    );
  }
}
