import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';
import '../buttons/onboarding_primary_button.dart';

/// Weiter-Button am unteren Rand der Onboardingseiten (`Scaffold.bottomNavigationBar`).
///
/// Zurück geht es über den Zurück-Pfeil der AppBar.
class OnboardingNavigation extends StatelessWidget {
  final String nextRoute;
  final String nextButtonText;

  const OnboardingNavigation({
    super.key,
    required this.nextRoute,
    required this.nextButtonText,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return OnboardingPrimaryButton(
      text: t.translate(nextButtonText),
      trailingIcon: Icons.arrow_forward_rounded,
      onPressed: () => Navigator.pushNamed(context, nextRoute),
    );
  }
}
