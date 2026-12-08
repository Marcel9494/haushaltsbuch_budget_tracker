import 'package:flutter/material.dart';

import '../../../../../core/utils/app_theme_colors.dart';

/// Auswählbare Karte für Kategorien und Konten im Onboarding.
///
/// Ausgewählte Karten werden in der Akzentfarbe hervorgehoben.
class SelectableOnboardingCard extends StatelessWidget {
  static const double _borderRadius = 16.0;
  static const Duration _animationDuration = Duration(milliseconds: 200);

  final String title;
  final bool isSelected;
  final VoidCallback onPressed;

  const SelectableOnboardingCard({
    super.key,
    required this.title,
    required this.isSelected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.appAccentColor;

    final Color backgroundColor;
    final Color borderColor;
    if (isSelected) {
      backgroundColor = accentColor.withValues(alpha: theme.isDark ? 0.10 : 0.08);
      borderColor = accentColor.withValues(alpha: 0.55);
    } else {
      backgroundColor = theme.isDark ? Colors.white.withValues(alpha: 0.04) : theme.colorScheme.surfaceContainerLow;
      borderColor = theme.colorScheme.onSurface.withValues(alpha: theme.isDark ? 0.08 : 0.06);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: AnimatedContainer(
        duration: _animationDuration,
        curve: Curves.easeOut,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(_borderRadius),
          border: Border.all(color: borderColor),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(_borderRadius),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 14.0),
              child: Row(
                children: [
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 300),
                    transitionBuilder: (child, animation) {
                      return FadeTransition(
                        opacity: animation,
                        child: ScaleTransition(
                          scale: CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutBack,
                          ),
                          child: child,
                        ),
                      );
                    },
                    child: isSelected
                        ? Icon(
                            Icons.check_circle_rounded,
                            key: const ValueKey('check'),
                            color: accentColor,
                            size: 22.0,
                          )
                        : Icon(
                            Icons.radio_button_unchecked_rounded,
                            key: const ValueKey('unchecked'),
                            color: theme.appMutedTextColor,
                            size: 22.0,
                          ),
                  ),
                  const SizedBox(width: 12.0),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
