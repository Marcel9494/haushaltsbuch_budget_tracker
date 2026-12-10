import 'package:flutter/material.dart';

import '../../../../../core/styles/onboarding_style_consts.dart';
import '../../../../../data/enums/onboarding_progressbar_type.dart';
import '../../../../../l10n/app_localizations.dart';

/// Fortschrittsanzeige des Onboardings für den unteren Bereich der AppBar (`AppBar.bottom`).
///
/// Zeigt die Schritte als schmale Balken in den Farben aus [OnboardingProgressbarType]
/// und rechts daneben die Schrittangabe ("Schritt 1 von 2").
/// Der aktive Schritt füllt sich beim Öffnen der Seite animiert auf.
class OnboardingProgressBar extends StatelessWidget implements PreferredSizeWidget {
  static const double _height = 28.0;
  static const double _barHeight = 5.0;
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
  Size get preferredSize => const Size.fromHeight(_height);

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 0.0, 16.0, 12.0),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                for (int i = 0; i < _steps.length; i++) ...[
                  if (i > 0) const SizedBox(width: _barSpacing),
                  Expanded(child: _buildSegment(_steps[i])),
                ],
              ],
            ),
          ),
          const SizedBox(width: 12.0),
          Text(
            t.translate('onboarding_step_indicator').replaceAll('{current}', '$_currentStep').replaceAll('{total}', '${_steps.length}'),
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 12.0,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegment(OnboardingProgressbarType stepState) {
    final double fillFactor = stepState == OnboardingProgressbarType.notCompleted ? 0.0 : 1.0;

    return ClipRRect(
      borderRadius: BorderRadius.circular(_barHeight / 2),
      child: Container(
        height: _barHeight,
        color: onboardingBorderColor,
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
              child: ColoredBox(color: stepState.color),
            );
          },
        ),
      ),
    );
  }
}
