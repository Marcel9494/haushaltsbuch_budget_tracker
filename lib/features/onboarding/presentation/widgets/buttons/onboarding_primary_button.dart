import 'package:flutter/material.dart';

import '../../../../../core/consts/onboarding_style_consts.dart';

/// Hauptaktion am unteren Rand einer Onboardingseite (`Scaffold.bottomNavigationBar`).
///
/// Cyan mit dunkler Schrift wie die Speichern-Buttons der App.
/// Ohne [onPressed] ist der Button deaktiviert, mit [isLoading] zeigt er zusätzlich einen Ladekreis.
class OnboardingPrimaryButton extends StatelessWidget {
  static const double _height = 50.0;

  final String text;
  final VoidCallback? onPressed;
  final IconData? trailingIcon;
  final bool isLoading;

  const OnboardingPrimaryButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.trailingIcon,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
      child: SizedBox(
        width: double.infinity,
        height: _height,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: Colors.cyanAccent,
            foregroundColor: Colors.black87,
            disabledBackgroundColor: Colors.white.withAlpha(20),
            disabledForegroundColor: Colors.white54,
            elevation: 0.0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(onboardingControlRadius)),
            textStyle: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w700),
          ),
          child: AnimatedSwitcher(
            duration: onboardingStateChangeDuration,
            child: Row(
              // Key ändert sich mit dem Inhalt, damit der Wechsel (z. B. Laden → fertig) überblendet wird.
              key: ValueKey('$text-$isLoading'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading) ...[
                  const SizedBox.square(
                    dimension: 18.0,
                    child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white54),
                  ),
                  const SizedBox(width: 12.0),
                ],
                Flexible(
                  child: Text(
                    text,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (trailingIcon != null && isLoading == false) ...[
                  const SizedBox(width: 8.0),
                  Icon(trailingIcon, size: 20.0),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
