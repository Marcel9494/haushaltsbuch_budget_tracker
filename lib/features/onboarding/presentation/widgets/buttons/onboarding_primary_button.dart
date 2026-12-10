import 'package:flutter/material.dart';

import '../../../../../core/consts/animation_consts.dart';
import '../../../../../core/styles/onboarding_style_consts.dart';

/// Hauptaktion am unteren Rand einer Onboardingseite (`Scaffold.bottomNavigationBar`).
///
/// Dezent gestaltet: leicht cyan getönter Hintergrund, Schrift und feiner Rahmen in der Akzentfarbe.
/// Ohne [onPressed] ist der Button deaktiviert, mit [isLoading] zeigt er zusätzlich einen Ladekreis.
class OnboardingPrimaryButton extends StatelessWidget {
  static const double _height = 46.0;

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
    final buttonStyle = FilledButton.styleFrom(
      backgroundColor: Colors.cyanAccent.withAlpha(30),
      foregroundColor: Colors.cyanAccent,
      disabledBackgroundColor: onboardingSurfaceColor,
      disabledForegroundColor: Colors.white38,
      elevation: 0.0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      textStyle: const TextStyle(fontSize: 15.0, fontWeight: FontWeight.w600),
    ).copyWith(
      side: WidgetStateProperty.resolveWith(
        (states) => BorderSide(
          color: states.contains(WidgetState.disabled) ? onboardingBorderColor : Colors.cyanAccent.withAlpha(90),
        ),
      ),
    );

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 16.0),
      child: SizedBox(
        width: double.infinity,
        height: _height,
        child: FilledButton(
          onPressed: onPressed,
          style: buttonStyle,
          child: AnimatedSwitcher(
            duration: Duration(milliseconds: onboardingStateChangeDuration),
            child: Row(
              // Key ändert sich mit dem Inhalt, damit der Wechsel (z. B. Laden → fertig) überblendet wird.
              key: ValueKey('$text-$isLoading'),
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (isLoading) ...[
                  const SizedBox.square(
                    dimension: 16.0,
                    child: CircularProgressIndicator(strokeWidth: 2.0, color: Colors.white38),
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
                  Icon(trailingIcon, size: 18.0),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
