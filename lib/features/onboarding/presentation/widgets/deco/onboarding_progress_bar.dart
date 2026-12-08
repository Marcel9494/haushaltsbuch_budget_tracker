import 'package:flutter/material.dart';

import '../../../../../core/utils/app_theme_colors.dart';
import '../../../../../data/enums/onboarding_progressbar_type.dart';
import '../../../../../l10n/app_localizations.dart';

/// Fortschrittsanzeige des Onboardings mit Schrittangabe ("Schritt 1 von 2") und segmentiertem Balken.
///
/// Der aktive Schritt füllt sich beim Öffnen der Seite animiert auf.
class OnboardingProgressBar extends StatelessWidget {
  static const double _barHeight = 6.0;
  static const double _barSpacing = 6.0;
  static const Duration _fillDuration = Duration(milliseconds: 700);

  final OnboardingProgressbarType progressBar1State;
  final OnboardingProgressbarType progressBar2State;

  const OnboardingProgressBar({
    super.key,
    required this.progressBar1State,
    required this.progressBar2State,
  });

  List<OnboardingProgressbarType> get _steps => [progressBar1State, progressBar2State];

  int get _currentStep {
    final int activeIndex = _steps.indexOf(OnboardingProgressbarType.active);
    if (activeIndex != -1) {
      return activeIndex + 1;
    }
    return _steps.where((step) => step == OnboardingProgressbarType.completed).length.clamp(1, _steps.length);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          t.translate('onboarding_step_indicator').replaceAll('{current}', '$_currentStep').replaceAll('{total}', '${_steps.length}'),
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.appMutedTextColor,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8.0),
        Row(
          children: [
            for (int i = 0; i < _steps.length; i++) ...[
              if (i > 0) const SizedBox(width: _barSpacing),
              Expanded(child: _buildSegment(theme, _steps[i])),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildSegment(ThemeData theme, OnboardingProgressbarType stepState) {
    final double fillFactor = switch (stepState) {
      OnboardingProgressbarType.completed => 1.0,
      OnboardingProgressbarType.active => 1.0,
      OnboardingProgressbarType.notCompleted => 0.0,
    };

    return ClipRRect(
      borderRadius: BorderRadius.circular(_barHeight / 2),
      child: Container(
        height: _barHeight,
        color: theme.colorScheme.onSurface.withValues(alpha: 0.12),
        alignment: Alignment.centerLeft,
        child: TweenAnimationBuilder<double>(
          // Nur der aktive Schritt füllt sich animiert, abgeschlossene Schritte sind sofort voll.
          tween: Tween<double>(begin: stepState == OnboardingProgressbarType.active ? 0.0 : fillFactor, end: fillFactor),
          duration: _fillDuration,
          curve: Curves.easeOutCubic,
          builder: (context, value, _) {
            return FractionallySizedBox(
              widthFactor: value,
              heightFactor: 1.0,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.appAccentColor,
                  borderRadius: BorderRadius.circular(_barHeight / 2),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
