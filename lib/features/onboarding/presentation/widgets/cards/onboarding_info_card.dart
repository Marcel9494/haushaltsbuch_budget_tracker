import 'package:flutter/material.dart';

/// Hinweiskarte am Anfang einer Onboardingseite, aufgebaut wie die Infokarten der restlichen App.
class OnboardingInfoCard extends StatelessWidget {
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
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.info_outline_rounded, color: Colors.cyanAccent),
            const SizedBox(width: 12.0),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(description),
                  if (hint.isNotEmpty) ...[
                    const SizedBox(height: 8.0),
                    Text(
                      hint,
                      style: const TextStyle(color: Colors.white54, fontSize: 13.0),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
