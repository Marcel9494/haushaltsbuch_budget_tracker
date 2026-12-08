import 'package:flutter/material.dart';

import '../../../../../core/utils/app_theme_colors.dart';

/// Kopfbereich einer Onboardingseite mit Titel, Beschreibung und optionalem Hinweis.
///
/// Typografie wie beim AuthHeader der Authentifizierungsseiten.
class OnboardingHeader extends StatelessWidget {
  final String title;
  final String description;

  /// Zusätzlicher Hinweis, z. B. dass die Auswahl später noch geändert werden kann.
  final String hint;

  const OnboardingHeader({
    super.key,
    required this.title,
    required this.description,
    this.hint = '',
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(height: 6.0),
        Text(
          description,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.appMutedTextColor,
            height: 1.4,
          ),
        ),
        if (hint.isNotEmpty) ...[
          const SizedBox(height: 10.0),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 1.0),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 16.0,
                  color: theme.appAccentColor,
                ),
              ),
              const SizedBox(width: 8.0),
              Expanded(
                child: Text(
                  hint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.appMutedTextColor,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
