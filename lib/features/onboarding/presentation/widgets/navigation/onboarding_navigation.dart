import 'package:flutter/material.dart';

import '../../../../../core/utils/app_theme_colors.dart';
import '../../../../../l10n/app_localizations.dart';

/// Navigation am unteren Rand der Onboardingseiten.
///
/// "Weiter" wird wie die Hauptaktion der Authentifizierungsseiten in der Akzentfarbe dargestellt,
/// "Zurück" zurückhaltend wie der sekundäre AuthLoadingButton.
class OnboardingNavigation extends StatelessWidget {
  static const double height = 48.0;

  final String nextRoute;
  final String nextButtonText;
  final bool showBackRoute;
  final String backRoute;
  final String backButtonText;

  const OnboardingNavigation({
    super.key,
    required this.nextRoute,
    required this.nextButtonText,
    this.showBackRoute = false,
    this.backRoute = '',
    this.backButtonText = 'back',
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Row(
      children: [
        if (showBackRoute) ...[
          Expanded(
            child: _NavigationButton(
              text: t.translate(backButtonText),
              leadingIcon: Icons.arrow_back_rounded,
              backgroundColor: theme.isDark ? Colors.white.withValues(alpha: 0.08) : theme.colorScheme.surfaceContainerHighest,
              foregroundColor: theme.colorScheme.onSurface,
              onPressed: () => Navigator.pop(context),
            ),
          ),
          const SizedBox(width: 12.0),
        ],
        Expanded(
          child: _NavigationButton(
            text: t.translate(nextButtonText),
            trailingIcon: Icons.arrow_forward_rounded,
            backgroundColor: theme.appAccentColor,
            foregroundColor: theme.appOnAccentColor,
            onPressed: () => Navigator.pushNamed(context, nextRoute),
          ),
        ),
      ],
    );
  }
}

class _NavigationButton extends StatelessWidget {
  final String text;
  final IconData? leadingIcon;
  final IconData? trailingIcon;
  final Color backgroundColor;
  final Color foregroundColor;
  final VoidCallback onPressed;

  const _NavigationButton({
    required this.text,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.onPressed,
    this.leadingIcon,
    this.trailingIcon,
  });

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        minimumSize: const Size.fromHeight(OnboardingNavigation.height),
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        elevation: 0.0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
        textStyle: const TextStyle(fontSize: 16.0, fontWeight: FontWeight.w600),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (leadingIcon != null) ...[
            Icon(leadingIcon, size: 20.0),
            const SizedBox(width: 8.0),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (trailingIcon != null) ...[
            const SizedBox(width: 8.0),
            Icon(trailingIcon, size: 20.0),
          ],
        ],
      ),
    );
  }
}
