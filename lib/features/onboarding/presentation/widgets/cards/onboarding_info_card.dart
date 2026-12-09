import 'package:flutter/material.dart';

import '../../../../../core/consts/onboarding_style_consts.dart';

/// Hinweisbox am Anfang einer Onboardingseite.
///
/// Neutrale Fläche mit der Beschreibung oben. Der optionale Hinweis
/// (z. B. dass die Auswahl später geändert werden kann) steht abgetrennt darunter.
class OnboardingInfoCard extends StatelessWidget {
  static const double _iconColumnWidth = 20.0;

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
      decoration: BoxDecoration(
        color: onboardingSurfaceColor,
        borderRadius: BorderRadius.circular(onboardingCardRadius),
        border: Border.all(color: onboardingBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16.0, 14.0, 16.0, 14.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(
                  width: _iconColumnWidth,
                  child: Icon(Icons.info_outline_rounded, color: Colors.cyanAccent, size: 20.0),
                ),
                const SizedBox(width: 12.0),
                Expanded(
                  child: Text(
                    description,
                    style: const TextStyle(color: Colors.white, height: 1.4),
                  ),
                ),
              ],
            ),
          ),
          if (hint.isNotEmpty) ...[
            const Divider(height: 1.0, thickness: 1.0, color: onboardingBorderColor),
            Padding(
              padding: const EdgeInsets.fromLTRB(16.0, 10.0, 16.0, 12.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(
                    width: _iconColumnWidth,
                    child: Icon(Icons.tune_rounded, color: Colors.white38, size: 16.0),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Text(
                      hint,
                      style: const TextStyle(color: Colors.white54, fontSize: 12.5, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
