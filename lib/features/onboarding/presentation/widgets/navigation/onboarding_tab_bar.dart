import 'package:flutter/material.dart';

import '../../../../../core/utils/app_theme_colors.dart';

/// Tab-Leiste im Stil eines segmentierten Schalters für die Onboardingseiten.
class OnboardingTabBar extends StatelessWidget {
  static const double _outerRadius = 14.0;
  static const double _indicatorRadius = 10.0;

  final TabController controller;
  final List<Widget> tabs;
  final ValueChanged<int>? onTap;

  const OnboardingTabBar({
    super.key,
    required this.controller,
    required this.tabs,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accentColor = theme.appAccentColor;

    return Container(
      padding: const EdgeInsets.all(4.0),
      decoration: BoxDecoration(
        color: theme.isDark ? Colors.white.withValues(alpha: 0.04) : theme.colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(_outerRadius),
        border: Border.all(
          color: theme.colorScheme.onSurface.withValues(alpha: theme.isDark ? 0.08 : 0.06),
        ),
      ),
      child: TabBar(
        controller: controller,
        onTap: onTap,
        tabs: tabs,
        indicatorSize: TabBarIndicatorSize.tab,
        indicator: BoxDecoration(
          color: accentColor.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(_indicatorRadius),
        ),
        dividerColor: Colors.transparent,
        splashBorderRadius: BorderRadius.circular(_indicatorRadius),
        labelColor: accentColor,
        unselectedLabelColor: theme.appMutedTextColor,
        labelStyle: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w600),
        unselectedLabelStyle: const TextStyle(fontSize: 14.0, fontWeight: FontWeight.w500),
        labelPadding: const EdgeInsets.symmetric(horizontal: 4.0),
      ),
    );
  }
}
