import 'package:flutter/material.dart';

import '../../../../../data/enums/onboarding_step_status.dart';
import '../../../../../l10n/app_localizations.dart';

/// Ein Schritt in der [OnboardingStepsCard].
typedef OnboardingStepItem = ({String title, String subtitle, OnboardingStepStatus status});

/// Karte mit den einzelnen Schritten beim Abschließen des Onboardings.
///
/// Die Schritte stehen untereinander und sind wie eine Zeitleiste verbunden.
/// Jeder Schritt zeigt seinen Status: ausstehend, läuft oder erledigt.
class OnboardingStepsCard extends StatelessWidget {
  final List<OnboardingStepItem> steps;

  const OnboardingStepsCard({
    super.key,
    required this.steps,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            for (int i = 0; i < steps.length; i++)
              _OnboardingStepRow(
                step: steps[i],
                isLast: i == steps.length - 1,
              ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingStepRow extends StatelessWidget {
  static const double _iconSize = 24.0;
  static const Duration _animationDuration = Duration(milliseconds: 300);

  final OnboardingStepItem step;
  final bool isLast;

  const _OnboardingStepRow({
    required this.step,
    required this.isLast,
  });

  Color get _statusColor => switch (step.status) {
        OnboardingStepStatus.completed => Colors.green,
        OnboardingStepStatus.inProgress => Colors.cyanAccent,
        OnboardingStepStatus.pending => Colors.white38,
      };

  String get _statusTextKey => switch (step.status) {
        OnboardingStepStatus.completed => 'onboarding_status_completed',
        OnboardingStepStatus.inProgress => 'onboarding_status_in_progress',
        OnboardingStepStatus.pending => 'onboarding_status_pending',
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final bool isPending = step.status == OnboardingStepStatus.pending;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Status-Icon mit Verbindungslinie zum nächsten Schritt
          SizedBox(
            width: _iconSize,
            child: Column(
              children: [
                SizedBox.square(
                  dimension: _iconSize,
                  child: AnimatedSwitcher(
                    duration: _animationDuration,
                    transitionBuilder: (child, animation) => ScaleTransition(scale: animation, child: child),
                    child: _buildStatusIcon(),
                  ),
                ),
                if (isLast == false)
                  Expanded(
                    child: AnimatedContainer(
                      duration: _animationDuration,
                      width: 2.0,
                      margin: const EdgeInsets.symmetric(vertical: 4.0),
                      decoration: BoxDecoration(
                        color: step.status == OnboardingStepStatus.completed ? Colors.green.withAlpha(150) : Colors.white12,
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
              padding: EdgeInsets.only(top: 2.0, bottom: isLast ? 0.0 : 18.0),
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
          const SizedBox(width: 8.0),
          Align(
            alignment: Alignment.topCenter,
            child: AnimatedContainer(
              duration: _animationDuration,
              padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 3.0),
              decoration: BoxDecoration(
                color: _statusColor.withAlpha(40),
                borderRadius: BorderRadius.circular(8.0),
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
        ],
      ),
    );
  }

  Widget _buildStatusIcon() => switch (step.status) {
        OnboardingStepStatus.completed => const Icon(
            Icons.check_circle_rounded,
            key: ValueKey('completed'),
            color: Colors.green,
            size: _iconSize,
          ),
        OnboardingStepStatus.inProgress => const Padding(
            key: ValueKey('in_progress'),
            padding: EdgeInsets.all(3.0),
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: Colors.cyanAccent,
            ),
          ),
        OnboardingStepStatus.pending => const Icon(
            Icons.radio_button_unchecked_rounded,
            key: ValueKey('pending'),
            color: Colors.white38,
            size: _iconSize,
          ),
      };
}
