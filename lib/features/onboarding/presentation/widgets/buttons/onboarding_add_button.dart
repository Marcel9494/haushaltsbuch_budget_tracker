import 'package:flutter/material.dart';

import '../../../../../core/utils/app_theme_colors.dart';

/// Breiter Button zum Anlegen einer weiteren Kategorie oder eines weiteren Kontos im Onboarding.
class OnboardingAddButton extends StatelessWidget {
  static const double height = 48.0;

  final String text;
  final VoidCallback? onPressed;

  const OnboardingAddButton({
    super.key,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final accentColor = Theme.of(context).appAccentColor;

    return SizedBox(
      width: double.infinity,
      height: height,
      child: TextButton.icon(
        onPressed: onPressed,
        icon: const Icon(Icons.add_rounded, size: 20.0),
        label: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        style: TextButton.styleFrom(
          foregroundColor: accentColor,
          backgroundColor: accentColor.withValues(alpha: 0.08),
          textStyle: const TextStyle(fontSize: 15.0, fontWeight: FontWeight.w600),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12.0),
            side: BorderSide(color: accentColor.withValues(alpha: 0.35)),
          ),
        ),
      ),
    );
  }
}
