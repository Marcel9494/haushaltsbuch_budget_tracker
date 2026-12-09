import 'package:flutter/material.dart';

import '../utils/app_theme_colors.dart';

/// Dezenter Farbverlauf in der Akzentfarbe am oberen Bildschirmrand.
///
/// Wird von den Authentifizierungs- und Onboardingseiten als gemeinsamer Hintergrund genutzt.
/// Muss als Kind eines [Stack] verwendet werden.
class AccentGlowBackground extends StatelessWidget {
  const AccentGlowBackground({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.appAccentColor;

    return Positioned(
      top: -220.0,
      left: -120.0,
      right: -120.0,
      height: 520.0,
      child: IgnorePointer(
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              radius: 0.5,
              colors: [
                accentColor.withValues(alpha: theme.isDark ? 0.16 : 0.12),
                accentColor.withValues(alpha: 0.0),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
