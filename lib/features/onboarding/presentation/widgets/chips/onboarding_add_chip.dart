import 'package:flutter/material.dart';

import '../../../../../core/consts/onboarding_style_consts.dart';

/// Chip am Ende einer Chip-Liste, über den ein neuer Eintrag (z. B. eine eigene Kategorie) angelegt wird.
///
/// Gleiche Form und Höhe wie der [OnboardingCategoryChip], aber in der Akzentfarbe umrandet.
class OnboardingAddChip extends StatelessWidget {
  static const double _iconSize = 18.0;

  final String label;
  final VoidCallback onPressed;

  const OnboardingAddChip({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final borderRadius = BorderRadius.circular(onboardingControlRadius);

    return Semantics(
      button: true,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: borderRadius,
          border: Border.all(color: Colors.cyanAccent.withAlpha(120)),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: borderRadius,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 9.0),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.add_rounded, size: _iconSize, color: Colors.cyanAccent),
                  const SizedBox(width: 8.0),
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 14.0,
                      fontWeight: FontWeight.w600,
                      color: Colors.cyanAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
