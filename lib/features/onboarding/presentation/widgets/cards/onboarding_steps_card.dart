import 'package:flutter/material.dart';

import '../../../../../core/consts/onboarding_style_consts.dart';
import '../../../../../data/enums/onboarding_step_status.dart';
import '../../../../../l10n/app_localizations.dart';

/// Ein Schritt in der [OnboardingStepsCard].
typedef OnboardingStepItem = ({String title, String subtitle, OnboardingStepStatus status});

/// Karte mit den einzelnen Schritten beim Abschließen des Onboardings.
///
/// Die Schritte stehen untereinander und sind wie eine Zeitleiste verbunden.
/// Jeder Schritt zeigt seinen Status: ausstehend (Nummer und Text), läuft (Ladekreis und Text) oder erledigt (nur Haken).
class OnboardingStepsCard extends StatelessWidget {
  final List<OnboardingStepItem> steps;

  const OnboardingStepsCard({
    super.key,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: onboardingSurfaceColor,
        borderRadius: BorderRadius.circular(onboardingCardRadius),
        border: Border.all(color: onboardingBorderColor),
      ),
      child: Column(
        children: [
          for (int i = 0; i < steps.length; i++)
            _OnboardingStepRow(
              step: steps[i],
              stepNumber: i + 1,
              isLast: i == steps.length - 1,
            ),
        ],
      ),
    );
  }
}

class _OnboardingStepRow extends StatelessWidget {
  static const double _indicatorSize = 32.0;
  static const Duration _animationDuration = Duration(milliseconds: 300);

  final OnboardingStepItem step;
  final int stepNumber;
  final bool isLast;

  const _OnboardingStepRow({
    required this.step,
    required this.stepNumber,
    required this.isLast,
  });

  Color get _statusColor => switch (step.status) {
        OnboardingStepStatus.completed => Colors.green,
        OnboardingStepStatus.inProgress => Colors.cyanAccent,
        OnboardingStepStatus.pending => Colors.white38,
      };

  String get _statusTextKey => switch (step.status) {
        OnboardingStepStatus.inProgress => 'onboarding_status_in_progress',
        _ => 'onboarding_status_pending',
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final bool isPending = step.status == OnboardingStepStatus.pending;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Status-Kreis mit Verbindungslinie zum nächsten Schritt
          SizedBox(
            width: _indicatorSize,
            child: Column(
              children: [
                AnimatedContainer(
                  duration: _animationDuration,
                  width: _indicatorSize,
                  height: _indicatorSize,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isPending ? onboardingSurfaceColor : _statusColor.withAlpha(40),
                    border: Border.all(color: isPending ? onboardingBorderColor : _statusColor.withAlpha(120)),
                  ),
                  child: Center(
                    child: AnimatedSwitcher(
                      duration: _animationDuration,
                      transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                      child: _buildStatusIndicator(),
                    ),
                  ),
                ),
                if (isLast == false)
                  Expanded(
                    child: AnimatedContainer(
                      duration: _animationDuration,
                      width: 2.0,
                      margin: const EdgeInsets.symmetric(vertical: 4.0),
                      decoration: BoxDecoration(
                        color: step.status == OnboardingStepStatus.completed ? Colors.green.withAlpha(150) : onboardingBorderColor,
                        borderRadius: BorderRadius.circular(1.0),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(width: 12.0),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(top: 5.0, bottom: isLast ? 0.0 : 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    step.title,
                    style: TextStyle(
                      fontSize: 15.0,
                      fontWeight: FontWeight.w600,
                      color: isPending ? Colors.white54 : Colors.white,
                    ),
                  ),
                  if (step.subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2.0),
                    Text(
                      step.subtitle,
                      style: const TextStyle(color: Colors.white54, fontSize: 13.0),
                    ),
                  ],
                ],
              ),
            ),
          ),
          // Bei erledigten Schritten reicht der Haken, dort wird kein Status-Text angezeigt.
          if (step.status != OnboardingStepStatus.completed) ...[
            const SizedBox(width: 8.0),
            Padding(
              padding: const EdgeInsets.only(top: 5.0),
              child: Align(
                alignment: Alignment.topCenter,
                child: AnimatedContainer(
                  duration: _animationDuration,
                  padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                  decoration: BoxDecoration(
                    color: _statusColor.withAlpha(35),
                    borderRadius: BorderRadius.circular(20.0),
                  ),
                  child: Text(
                    t.translate(_statusTextKey),
                    style: TextStyle(
                      color: _statusColor,
                      fontSize: 12.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildStatusIndicator() => switch (step.status) {
        OnboardingStepStatus.completed => const Icon(
            Icons.check_rounded,
            key: ValueKey('completed'),
            color: Colors.green,
            size: 18.0,
          ),
        OnboardingStepStatus.inProgress => const SizedBox.square(
            key: ValueKey('in_progress'),
            dimension: 16.0,
            child: CircularProgressIndicator(
              strokeWidth: 2.0,
              color: Colors.cyanAccent,
            ),
          ),
        OnboardingStepStatus.pending => Text(
            '$stepNumber',
            key: const ValueKey('pending'),
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 13.0,
              fontWeight: FontWeight.w600,
            ),
          ),
      };
}
