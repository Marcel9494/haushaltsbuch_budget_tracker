import 'package:flutter/material.dart';

import '../../../../../l10n/app_localizations.dart';

/// Aktionsleiste am unteren Rand der Onboardingseiten (`Scaffold.bottomNavigationBar`).
///
/// Gestaltet wie die Speichern-Buttons der restlichen App: Cyan mit dunkler Schrift.
/// Zurück geht es über den Zurück-Pfeil der AppBar.
class OnboardingNavigation extends StatelessWidget {
  static const double _buttonHeight = 40.0;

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

    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: SafeArea(
        minimum: const EdgeInsets.all(12.0),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: SizedBox(
            width: double.infinity,
            height: _buttonHeight,
            child: FilledButton(
              onPressed: () => Navigator.pushNamed(context, nextRoute),
              style: FilledButton.styleFrom(
                backgroundColor: Colors.cyanAccent,
                foregroundColor: Colors.black87,
                elevation: 0.0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
                textStyle: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      t.translate(nextButtonText),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8.0),
                  const Icon(Icons.arrow_forward_rounded, size: 20.0),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
