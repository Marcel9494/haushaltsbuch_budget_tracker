import 'package:flutter/material.dart';

import '../../../../../core/consts/onboarding_style_consts.dart';

/// Hinweiskarte am Anfang einer Onboardingseite.
///
/// Leicht in der Akzentfarbe getönt, mit Icon im runden Hintergrund.
class OnboardingInfoCard extends StatelessWidget {
  static const double _iconContainerSize = 36.0;

  final String description;

  /// Zusätzlicher, gedämpfter Hinweis, z. B. dass die Auswahl später noch geändert werden kann.
  final String hint;

  const OnboardingInfoCard({
    super.key,
    required this.description,
    this.hint = '',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: Colors.cyanAccent.withAlpha(15),
        borderRadius: BorderRadius.circular(onboardingCardRadius),
        border: Border.all(color: Colors.cyanAccent.withAlpha(50)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: _iconContainerSize,
            height: _iconContainerSize,
            decoration: BoxDecoration(
              color: Colors.cyanAccent.withAlpha(30),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lightbulb_outline_rounded,
              color: Colors.cyanAccent,
              size: 20.0,
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  description,
                  style: const TextStyle(height: 1.4),
                ),
                if (hint.isNotEmpty) ...[
                  const SizedBox(height: 8.0),
                  Text(
                    hint,
                    style: const TextStyle(color: Colors.white54, fontSize: 13.0, height: 1.35),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
